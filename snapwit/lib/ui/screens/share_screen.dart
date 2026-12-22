import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_state.dart';
import '../../core/challenge_code.dart';
import '../../core/env.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/share_card.dart';

/// Code that recreates exactly the rounds that were just played, or null if
/// that is impossible because the difficulty adapted to the player.
String? codeFor(RunSummary s) {
  final p = s.plan;
  if (s.impossible || !p.fair) return null;
  return ChallengeCode.encode(Challenge(game: p.single, seed: p.seed, score: s.score));
}

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen(this.summary, {super.key});
  final RunSummary summary;
  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  bool tall = true, busy = false;
  final _card = GlobalKey();

  Future<Uint8List> _render() async {
    final box = _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await box.toImage(pixelRatio: 1080 / ShareCard.width);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _share(String text) async {
    setState(() => busy = true);
    final services = ref.read(servicesProvider);
    try {
      final bytes = await _render();
      final f = File(path.join((await getTemporaryDirectory()).path, 'snapwit.png'));
      await f.writeAsBytes(bytes, flush: true);
      final r = await SharePlus.instance.share(
        ShareParams(
          text: text,
          files: [XFile(f.path, mimeType: 'image/png')],
        ),
      );
      services.telemetry.log('result_shared', {
        'game': widget.summary.plan.single?.name ?? 'mix',
        'format': tall ? '9x16' : '1x1',
        'status': r.status.name,
      });
    } catch (_) {
      if (mounted) toast(context, context.l.shareFailed);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = widget.summary, code = codeFor(s);
    final p = s.plan;
    final name = p.mix ? l.modeMix : (p.single == null ? l.modeImpossible : l.game(p.single!));
    final headline = s.impossible ? l.shareImpossible(s.score) : l.shareText(s.score, name);
    final link = code == null ? Env.page('/') : Env.challengeLink(code);
    final text = '$headline\n$link${code == null ? '' : '\n${l.code}: $code'}';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  RoundIcon(
                    Icons.close_rounded,
                    plain: true,
                    label: l.close,
                    onTap: () => Navigator.pop(context),
                  ),
                  Expanded(child: Text(l.share, style: Type.title)),
                  for (final t in [true, false])
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Pressable(
                        label: t ? '9:16' : '1:1',
                        selected: tall == t,
                        onTap: () => setState(() => tall = t),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tall == t ? context.sw.accent : context.sw.raised,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            t ? '9:16' : '1:1',
                            style: Type.label.copyWith(color: tall == t ? Sw.onAccent : context.sw.ink),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: FittedBox(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: RepaintBoundary(
                        key: _card,
                        child: ShareCard(summary: s, code: code, tall: tall),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sw.page, 0, Sw.page, 18),
              child: Narrow(
                Column(
                  children: [
                    if (code != null &&
                        MediaQuery.sizeOf(context).height >= MediaQuery.textScalerOf(context).scale(640))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          l.shareHint,
                          textAlign: TextAlign.center,
                          style: Type.label.copyWith(color: context.sw.muted),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: SwButton(
                            l.share,
                            icon: Icons.ios_share_rounded,
                            busy: busy,
                            onTap: () => _share(text),
                          ),
                        ),
                        if (code != null) ...[
                          const SizedBox(width: 10),
                          Flexible(
                            child: SwButton(
                              l.copyCode,
                              tone: Tone.quiet,
                              onTap: () async {
                                await Clipboard.setData(ClipboardData(text: code));
                                if (context.mounted) toast(context, l.copied);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
