extension Sequence {
  /// Returns the initial state and each successive state, or nil if a step returns nil.
  ///
  /// The first state is always the initial value, so empty input succeeds
  /// with a single state. On failure, the partial history is discarded and
  /// no further elements are read.
  ///
  ///     let sums = [1, 2].maybeReductions(0) { $0 + $1 }  // Optional([0, 1, 3])
  ///
  /// - Complexity: O(n) time for constant-time steps and O(n) storage.
  @inlinable
  public func maybeReductions<Wrapped>(
    _ initial: Wrapped, _ step: (Wrapped, Element) throws -> Wrapped?
  ) rethrows -> [Wrapped]? {
    try maybeSelections { (prefix: [Wrapped], element) in
      try step(prefix.last ?? initial, element)
    }.map { [initial] + $0 }
  }
}
