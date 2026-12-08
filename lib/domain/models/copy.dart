/// Sentinel for `copyWith` parameters that may be explicitly set to null.
const Object unset = _Unset();

class _Unset {
  const _Unset();
}

/// Returns [current] when [value] is [unset], otherwise [value] cast to T.
T pick<T>(Object? value, T current) =>
    identical(value, unset) ? current : value as T;
