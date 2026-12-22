import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'app_state.dart';
import 'data/store.dart';
import 'services/fx.dart';
import 'services/remote_params.dart';
import 'services/telemetry.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Archivo'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));

  // Only the local database stands between launch and the first frame.
  final store = await Store.open(path.join(await getDatabasesPath(), 'snapwit.db'));
  final session = store.get('session', 0) + 1;
  unawaited(store.set('session', session));

  final telemetry = Telemetry();
  final services = Services(store: store, fx: Fx(), telemetry: telemetry, params: const RemoteParams());
  final container = ProviderContainer(overrides: [servicesProvider.overrideWithValue(services)]);

  runApp(UncontrolledProviderScope(container: container, child: const SnapwitApp()));

  unawaited(services.fx.load());
  unawaited(services.billing.init());
  await telemetry.init();
  final params = await telemetry.fetchParams();
  services.params = params;
  services.ads.policy.params = params;
}
