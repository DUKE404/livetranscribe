import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../core/challenge_code.dart';
import '../../games/catalog.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import 'duel_setup.dart';
import 'game_screen.dart';

class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});
  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  final _text = TextEditingController();
  bool _bad = false;
  GameId? game;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open(Challenge c) {
    ref.read(servicesProvider).telemetry.log('challenge_opened', {'game': c.game?.name ?? 'mix'});
    unawaited(push<void>(context, GameScreen(RunPlan.challenge(c))));
  }

  void _submit() {
    // Accept a bare code as well as a pasted link or message.
    final m = RegExp(r'([0-9A-Za-z]{4})-([0-9A-Za-z]{4})').firstMatch(_text.text);
    final c = ChallengeCode.decode(m?.group(0) ?? _text.text);
    if (c == null) {
      setState(() => _bad = true);
      return;
    }
    FocusScope.of(context).unfocus();
    _open(c);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = context.sw;
    return SwPage(
      title: l.challengeFriend,
      footer: SizedBox(
        width: double.infinity,
        child: SwButton(
          l.playAndSend,
          icon: Icons.play_arrow_rounded,
          onTap: () => _open(Challenge(game: game, seed: RunPlan.newSeed(), score: 0)),
        ),
      ),
      children: [
        Text(l.challengeHow, style: Type.body.copyWith(fontSize: 16.5)),
        SectionTitle(l.haveCode),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [LengthLimitingTextInputFormatter(200)],
                onChanged: (_) => _bad ? setState(() => _bad = false) : null,
                onSubmitted: (_) => _submit(),
                style: Type.title.copyWith(color: s.ink),
                decoration: InputDecoration(
                  hintText: 'ABCD-EFGH',
                  hintStyle: Type.title.copyWith(color: s.muted.withValues(alpha: .6)),
                  errorText: _bad ? l.badCode : null,
                  errorMaxLines: 3,
                  filled: true,
                  fillColor: s.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: s.accent, width: 3),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SwButton(l.go, onTap: _submit),
          ],
        ),
        SectionTitle(l.newChallenge),
        Text(l.newChallengeHow, style: Type.body.copyWith(color: s.muted)),
        const SizedBox(height: 14),
        for (final g in [null, ...GameId.values])
          PickRow(
            game: g,
            title: g == null ? l.modeMix : l.game(g),
            selected: game == g,
            onTap: () => setState(() => game = g),
          ),
      ],
    );
  }
}
