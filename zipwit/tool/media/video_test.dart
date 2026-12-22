// Renders promo clips from real gameplay: the app's own GameScreen, played by
// a Pilot. Use tool/make_videos.sh, which also adds sound.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zipwit/app_state.dart';
import 'package:zipwit/games/catalog.dart';
import 'package:zipwit/games/engine.dart';
import 'package:zipwit/games/round_view.dart';
import 'package:zipwit/services/fx.dart';
import 'package:zipwit/ui/run_plan.dart';
import 'package:zipwit/ui/screens/game_screen.dart';
import 'package:zipwit/ui/screens/share_screen.dart';
import 'package:zipwit/ui/theme.dart';
import 'package:zipwit/ui/widgets/ghost.dart';
import 'package:zipwit/ui/widgets/share_card.dart';

import '../../test/support/harness.dart';

const _out = String.fromEnvironment('OUT', defaultValue: 'marketing/out');
const _only = String.fromEnvironment('ONLY'); // comma-separated ids; empty = all
const _shard = String.fromEnvironment('SHARD', defaultValue: '0/1');
const _fps = 30;

/// Remembers when each sound was played, for the mixing step.
class _RecordingFx extends Fx {
  _RecordingFx(this.now) : super(sound: false, haptics: false);
  final double Function() now;
  final events = <List<Object>>[];
  bool on = true;
  @override
  void play(Sfx s, {int step = 0}) {
    if (on) events.add([now(), s.name, step]);
  }
}

void main() {
  setUpAll(loadFonts);
  setUp(mockPlugins);

  final all = (jsonDecode(File('marketing/scripts.json').readAsStringSync()) as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final ids = _only.split(',').where((s) => s.isNotEmpty).toSet();
  final part = _shard.split('/').map(int.parse).toList();
  final todo = [
    for (var i = 0; i < all.length; i++)
      if (ids.isEmpty ? i % part[1] == part[0] : ids.contains(all[i]['id'])) all[i],
  ];

  for (final v in todo) {
    testWidgets(v['id'] as String, (t) async {
      setScreen(t, const Size(360, 640), dpr: 3);
      var frame = 0;
      final fx = _RecordingFx(() => frame / _fps);
      final dark = int.parse((v['id'] as String).substring(0, 2)).isOdd;
      final s = await makeServices(
        fx: fx,
        kv: {
          'settings': Settings(
            theme: dark ? ThemeMode.dark : ThemeMode.light,
            locale: const Locale('en'),
          ).toJson(),
        },
      );

      final seed = v['seed'] as int;
      final game = v['game'] == null ? null : GameId.values.byName(v['game'] as String);
      final plan = switch (v['kind']) {
        'impossible' => RunPlan(mode: Mode.impossible, games: const [], seed: seed, fair: true),
        'mix' => RunPlan(mode: Mode.challenge, games: mixGames(seed), seed: seed, fair: true),
        _ => RunPlan(mode: Mode.quick, games: [game!], seed: seed, fair: true),
      };
      final color = game == null ? Skin.sun.color : kGames[game]!.skill.color;
      final touches = ValueNotifier<Offset?>(null);
      RunSummary? done;
      final key = GlobalKey();

      Widget stage(Widget child) => RepaintBoundary(key: key, child: child);
      await t.pumpWidget(
        stage(
          appWith(
            s,
            home: GhostLayer(
              touches: touches,
              child: _Stage(
                hook: v['hook'] as String,
                color: color,
                child: GameScreen(
                  plan,
                  skipIntro: true,
                  pilot: Pilot(
                    accuracy: (v['accuracy'] as num).toDouble(),
                    thinkMs: v['think'] as int,
                    seed: seed,
                    show: (o) => touches.value = o,
                  ),
                  onSummary: (r) => done = r,
                ),
              ),
            ),
          ),
        ),
      );

      late Process ff;
      final base = '$_out/${v['id']}';
      await t.runAsync(() async {
        Directory(_out).createSync(recursive: true);
        ff = await Process.start('ffmpeg', [
          '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '1080x1920', //
          '-r', '$_fps', '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
          '-pix_fmt', 'yuv420p', '$base.silent.mp4',
        ]);
        unawaited(ff.stdout.drain<void>());
        ff.stderr.transform(utf8.decoder).listen(stderr.write);
      });
      const step = Duration(microseconds: 1000000 ~/ _fps);
      Future<void> shoot() async {
        await t.runAsync(() async {
          final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(
            pixelRatio: 3,
          );
          final d = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
          img.dispose();
          ff.stdin.add(d!.buffer.asUint8List());
          await ff.stdin.flush();
        });
        frame++;
        await t.pump(step);
      }

      while (done == null && frame < (v['seconds'] as int) * _fps) {
        await shoot();
      }
      if (v['kind'] == 'impossible') {
        expect(done, isNotNull, reason: 'the losing round must be on camera: change seed or accuracy');
      }
      // Play the rest off camera, so the score on the end card is the real one
      // and the code replays exactly these rounds.
      fx.on = false;
      for (var i = 0; done == null && i < 200 * _fps; i++) {
        await t.pump(step);
      }
      expect(done, isNotNull);
      fx
        ..on = true
        ..play(Sfx.win);
      await t.pumpWidget(
        stage(
          appWith(
            s,
            home: _EndCard(ShareCard(summary: done!, code: codeFor(done!), tall: true)),
          ),
        ),
      );
      for (var i = 0; i < 3 * _fps; i++) {
        await shoot();
      }
      await t.runAsync(() async {
        await ff.stdin.close();
        expect(await ff.exitCode, 0);
        File('$base.json').writeAsStringSync(
          jsonEncode({
            'seconds': frame / _fps,
            'events': fx.events,
            'score': done!.score,
            'code': codeFor(done!),
          }),
        );
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }
}

/// Hook on top, game in the middle, free space where TikTok and Shorts put
/// their own buttons and captions.
class _Stage extends StatelessWidget {
  const _Stage({required this.hook, required this.color, required this.child});
  final String hook;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Sw.of(context).bg,
    child: Column(
      children: [
        Container(
          width: double.infinity,
          height: 138,
          color: color,
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 12),
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 320,
              child: Text(
                hook,
                style: Type.display.copyWith(
                  color: Sw.onAccent,
                  fontSize: 31,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: const Size(360, 432), padding: EdgeInsets.zero),
            child: child,
          ),
        ),
        const SizedBox(height: 70),
      ],
    ),
  );
}

class _EndCard extends StatelessWidget {
  const _EndCard(this.card);
  final Widget card;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (_, v, c) => Transform.translate(offset: Offset(0, 640 * (1 - v)), child: c),
    child: Material(child: card),
  );
}
