import '../games/catalog.dart';
import 'rng.dart';

/// What two players share: which rounds to generate and the score to beat.
class Challenge {
  const Challenge({required this.game, required this.seed, required this.score});

  /// `null` means the 60-second mix.
  final GameId? game;

  /// 20 bits.
  final int seed;

  /// Score to beat, 0-1000. 0 means "no score yet".
  final int score;

  static const seedMask = 0xFFFFF;
}

/// 40-bit payload in Crockford base32: 5 bits game, 20 bits seed,
/// 10 bits score, 5 bits checksum => 8 characters, shown as `ABCD-EFGH`.
///
/// The checksum is salted with the generator version, so a code created by an
/// app version that would generate different rounds is rejected instead of
/// silently producing an unfair comparison.
abstract final class ChallengeCode {
  static const _abc = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const _mixId = 31;

  static int _check(int game, int seed, int score) =>
      Rng.of([game, seed, score, kGeneratorVersion]).next32() & 31;

  static String encode(Challenge c) {
    final g = c.game?.index ?? _mixId;
    final s = c.seed & Challenge.seedMask;
    final p = c.score.clamp(0, 1000);
    final digits = <int>[
      g,
      (s >> 15) & 31, (s >> 10) & 31, (s >> 5) & 31, s & 31, //
      (p >> 5) & 31, p & 31,
      _check(g, s, p),
    ];
    final t = digits.map((d) => _abc[d]).join();
    return '${t.substring(0, 4)}-${t.substring(4)}';
  }

  static Challenge? decode(String raw) {
    final t = raw
        .toUpperCase()
        .replaceAll(RegExp(r'[\s\-]'), '')
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    if (t.length != 8) return null;
    final d = t.split('').map(_abc.indexOf).toList();
    if (d.contains(-1)) return null;
    final g = d[0];
    final s = d[1] << 15 | d[2] << 10 | d[3] << 5 | d[4];
    final p = d[5] << 5 | d[6];
    if (p > 1000 || _check(g, s, p) != d[7]) return null;
    if (g != _mixId && g >= GameId.values.length) return null;
    return Challenge(game: g == _mixId ? null : GameId.values[g], seed: s, score: p);
  }

  /// Finds a code in a deep link (`https://host/c/CODE`, `snapwit://c/CODE`).
  static Challenge? fromUri(Uri u) {
    final parts = [u.host, ...u.pathSegments];
    final i = parts.lastIndexOf('c');
    return i >= 0 && i + 1 < parts.length ? decode(parts[i + 1]) : null;
  }
}
