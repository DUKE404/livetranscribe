/// Deterministic PRNG (mulberry32).
///
/// `dart:math.Random` does not guarantee the same sequence across SDK versions,
/// and shared challenges rely on two phones generating identical rounds.
/// Changing anything here requires bumping [kGeneratorVersion].
library;

const int kGeneratorVersion = 1;
const int _m32 = 0xFFFFFFFF;

int _imul(int a, int b) {
  final ah = (a >>> 16) & 0xFFFF, al = a & 0xFFFF;
  return ((((ah * b) & 0xFFFF) << 16) + al * b) & _m32;
}

int mix32(int h) {
  h &= _m32;
  h ^= h >>> 16;
  h = _imul(h, 0x85EBCA6B);
  h ^= h >>> 13;
  h = _imul(h, 0xC2B2AE35);
  return (h ^ (h >>> 16)) & _m32;
}

class Rng {
  Rng(int seed) : _s = seed & _m32;

  /// Independent stream derived from several integers.
  factory Rng.of(List<int> parts) {
    var h = 0x9E3779B9;
    for (final p in parts) {
      h = mix32((h ^ mix32(p + 0x6D2B79F5)) + 0x9E3779B9);
    }
    return Rng(h);
  }

  int _s;

  int next32() {
    _s = (_s + 0x6D2B79F5) & _m32;
    var t = _s;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & _m32;
    return (t ^ (t >>> 14)) & _m32;
  }

  double unit() => next32() / 4294967296.0;

  /// Uniform integer in `[0, n)`.
  int below(int n) => (unit() * n).floor();

  /// Uniform integer in `[a, b]`.
  int range(int a, int b) => a + below(b - a + 1);

  double between(double a, double b) => a + (b - a) * unit();
  bool chance(double p) => unit() < p;
  T pick<T>(List<T> l) => l[below(l.length)];

  List<T> shuffled<T>(Iterable<T> src) {
    final l = List<T>.of(src);
    for (var i = l.length - 1; i > 0; i--) {
      final j = below(i + 1);
      final t = l[i];
      l[i] = l[j];
      l[j] = t;
    }
    return l;
  }

  List<T> sample<T>(Iterable<T> src, int n) => shuffled(src).take(n).toList();
}
