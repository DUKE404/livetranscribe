import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapwit/app_state.dart';
import 'package:snapwit/data/store.dart';
import 'package:snapwit/services/fx.dart';
import 'package:snapwit/services/remote_params.dart';
import 'package:snapwit/services/telemetry.dart';
import 'package:snapwit/ui/app.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Loads the real fonts, so layout tests and rendered media match the device.
Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final l = FontLoader(f['family'] as String);
    for (final a in (f['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      l.addFont(rootBundle.load(a['asset'] as String));
    }
    await l.load();
  }
}

Future<Services> makeServices({List<Run> runs = const [], Map<String, Object?> kv = const {}, Fx? fx}) async {
  sqfliteFfiInit();
  final store = await Store.open(inMemoryDatabasePath, factory: databaseFactoryFfiNoIsolate);
  for (final e in kv.entries) {
    await store.set(e.key, e.value);
  }
  for (final r in runs) {
    await store.addRun(r);
  }
  return Services(
    store: store,
    fx: fx ?? Fx(sound: false, haptics: false),
    telemetry: Telemetry(),
    params: const RemoteParams(),
  );
}

Widget appWith(Services s, {Widget? home, GlobalKey<NavigatorState>? nav}) => ProviderScope(
  overrides: [servicesProvider.overrideWithValue(s)],
  child: SnapwitApp(home: home, navigatorKey: nav),
);

void setScreen(WidgetTester t, Size logical, {double dpr = 1, double text = 1}) {
  t.view.devicePixelRatio = dpr;
  t.view.physicalSize = logical * dpr;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(() {
    t.view.reset();
    t.platformDispatcher.clearAllTestValues();
  });
}

/// Advances fake time in small steps, as a real device would.
Future<void> run(WidgetTester t, Duration d, {int stepMs = 16}) async {
  for (var ms = 0; ms < d.inMilliseconds; ms += stepMs) {
    await t.pump(Duration(milliseconds: stepMs));
  }
}

final bool isLinux = Platform.isLinux;

/// Answers the few plugin calls screens make on their own.
void mockPlugins() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/package_info'),
    (_) async => {
      'appName': 'Snapwit',
      'packageName': 'app.snapwit.game',
      'version': '1.0.0',
      'buildNumber': '1',
    },
  );
  for (final c in ['com.llfbandit.app_links/messages', 'com.llfbandit.app_links/events']) {
    m.setMockMethodCallHandler(MethodChannel(c), (_) async => null);
  }
}
