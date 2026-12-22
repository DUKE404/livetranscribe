import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../core/env.dart';
import 'remote_params.dart';

/// Analytics, crash reports and Remote Config behind one door.
///
/// Without `google-services.json` Firebase cannot start; the app then runs
/// with the built-in parameters and sends nothing.
class Telemetry {
  bool _ready = false;
  bool _allowed = false, _adStorage = false;
  bool get available => _ready;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      debugPrint('Firebase not configured, telemetry off: $e');
      return;
    }
    final flutterOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      flutterOnError?.call(d);
      if (_allowed) unawaited(FirebaseCrashlytics.instance.recordFlutterFatalError(d));
    };
    PlatformDispatcher.instance.onError = (e, s) {
      if (_allowed) unawaited(FirebaseCrashlytics.instance.recordError(e, s, fatal: true));
      return false;
    };
    if (_allowed) await setAllowed(true, adStorage: _adStorage);
  }

  /// Collection is off in the manifest until this is called with `true`.
  Future<void> setAllowed(bool allowed, {bool adStorage = false}) async {
    _allowed = allowed;
    _adStorage = adStorage;
    if (!_ready) return; // applied at the end of init
    await _guard(() async {
      final a = FirebaseAnalytics.instance;
      await a.setConsent(
        analyticsStorageConsentGranted: allowed,
        adStorageConsentGranted: allowed && adStorage,
        adUserDataConsentGranted: allowed && adStorage,
        adPersonalizationSignalsConsentGranted: allowed && adStorage,
      );
      await a.setAnalyticsCollectionEnabled(allowed);
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(allowed);
    });
  }

  void log(String name, [Map<String, Object> params = const {}]) {
    if (!Env.production) debugPrint('[event] $name $params');
    if (!_ready || !_allowed) return;
    unawaited(_guard(() => FirebaseAnalytics.instance.logEvent(name: name, parameters: params)));
  }

  void setProperty(String name, String value) {
    if (!_ready || !_allowed) return;
    unawaited(_guard(() => FirebaseAnalytics.instance.setUserProperty(name: name, value: value)));
  }

  /// Uses the values fetched last time immediately and refreshes for the next start.
  Future<RemoteParams> fetchParams() async {
    if (!_ready) return const RemoteParams();
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Env.production ? const Duration(hours: 12) : Duration.zero,
        ),
      );
      await rc.setDefaults(RemoteParams.defaults);
      await rc.activate();
      unawaited(_guard(rc.fetch));
      return RemoteParams({
        for (final e in RemoteParams.defaults.entries)
          e.key: e.value is bool ? rc.getBool(e.key) : rc.getInt(e.key),
      });
    } catch (_) {
      return const RemoteParams();
    }
  }

  static Future<void> _guard(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('telemetry: $e');
    }
  }
}
