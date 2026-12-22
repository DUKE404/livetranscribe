import 'dart:async';

import 'package:flutter/services.dart';

import 'native.dart';

enum Sfx { tap, good, bad, go, tick, beat, win, pad }

/// Sound and vibration. Every caller goes through here, so both switches in
/// Settings are honoured everywhere.
class Fx {
  Fx({this.sound = true, this.haptics = true});
  bool sound, haptics;

  Future<void> load() => Native.loadSounds(Sfx.values.map((s) => s.name).toList());

  /// [step] shifts the pitch by semitones.
  void play(Sfx s, {int step = 0}) {
    if (sound) unawaited(Native.play(s.name, _semitones[step.clamp(0, 12)]));
    if (haptics) {
      switch (s) {
        case Sfx.tap || Sfx.pad:
          unawaited(HapticFeedback.selectionClick());
        case Sfx.good || Sfx.go:
          unawaited(HapticFeedback.lightImpact());
        case Sfx.bad:
          unawaited(HapticFeedback.heavyImpact());
        case Sfx.win:
          unawaited(HapticFeedback.mediumImpact());
        case Sfx.tick || Sfx.beat:
          break;
      }
    }
  }

  static const _semitones = [
    1.0, 1.0595, 1.1225, 1.1892, 1.2599, 1.3348, 1.4142, 1.4983, 1.5874, 1.6818, 1.7818, 1.8877, 2.0, //
  ];
}
