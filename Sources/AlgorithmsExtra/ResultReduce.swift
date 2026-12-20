extension Sequence {
  /// Folds the sequence until a step fails, returning that failure unchanged.
  /// An empty sequence succeeds with the initial state.
  ///
  /// - Complexity: O(n) time for constant-time steps.
  @inlinable
  public func resultReduce<State, Failure: Error>(
    _ initial: State, _ step: (State, Element) -> Result<State, Failure>
  ) -> Result<State, Failure> {
    var state = initial
    for element in self {
      switch step(state, element) {
      case .success(let next): state = next
      case .failure(let error): return .failure(error)
      }
    }
    return .success(state)
  }
}
