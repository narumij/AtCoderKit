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
    try maybeTransduce(initial) { state, element in
      try step(state, element).map { ($0, $0) }
    }.map { [initial] + $0.outputs }
  }

  /// Returns the state history starting with the first element.
  ///
  /// Empty input yields one empty history. A single element forms a history
  /// without calling `step`. A nil step discards the history and stops reading the input.
  ///
  /// - Complexity: O(n) time for constant-time steps and O(n) storage.
  @inlinable
  public func maybeReductions(_ step: (Element, Element) throws -> Element?) rethrows -> [Element]? {
    var iterator = makeIterator()
    guard let initial = iterator.next() else { return [] }
    return try IteratorSequence(iterator).maybeReductions(initial, step)
  }
}
