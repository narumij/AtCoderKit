extension Sequence {
  /// Returns the initial state and each successive state, or nil if a step returns nil.
  ///
  /// The first state is always the initial value, so empty input succeeds
  /// with a single state. On failure, the partial history is discarded and
  /// no further elements are read.
  ///
  ///     let sums = [1, 2].compactReductions(0) { $0 + $1 }  // Optional([0, 1, 3])
  ///
  /// - Complexity: O(n) time for constant-time steps and O(n) storage.
  @inlinable
  public func compactReductions<State>(
    _ initial: State, _ step: (State, Element) throws -> State?
  ) rethrows -> [State]? {
    var states = [initial]
    for x in self {
      guard let next = try step(states[states.count - 1], x) else { return nil }
      states.append(next)
    }
    return states
  }
}
