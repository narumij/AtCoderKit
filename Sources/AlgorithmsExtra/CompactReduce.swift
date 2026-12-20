extension Sequence {
  /// Folds the sequence from left to right, stopping at the first nil.
  /// Unlike compactMap, a failed step ends the entire operation.
  /// An empty sequence returns the initial state.
  ///
  /// - Complexity: O(n) time for constant-time steps.
  @inlinable
  public func compactReduce<State>(
    _ initial: State, _ step: (State, Element) throws -> State?
  ) rethrows -> State? {
    var state = initial
    for element in self {
      guard let next = try step(state, element) else { return nil }
      state = next
    }
    return state
  }
}
