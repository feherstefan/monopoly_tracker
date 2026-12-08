import 'dart:math';

/// The engine's only source of chance. Tests script it; the app seeds it.
abstract interface class RandomSource {
  /// Uniform integer in `[0, max)`.
  int nextInt(int max);
}

class DartRandomSource implements RandomSource {
  DartRandomSource([Random? random]) : _random = random ?? Random.secure();
  final Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);
}

/// Replays fixed values, for tests. Each value must be `< max` of its call.
class ScriptedRandom implements RandomSource {
  ScriptedRandom(Iterable<int> values) : _values = values.toList();
  final List<int> _values;
  int _i = 0;

  @override
  int nextInt(int max) {
    if (_i >= _values.length) {
      throw StateError('ScriptedRandom exhausted after $_i draws');
    }
    final v = _values[_i++];
    if (v < 0 || v >= max) {
      throw StateError('Scripted value $v out of range [0, $max)');
    }
    return v;
  }
}
