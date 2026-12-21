extension Sequence {
  /// Returns all states on success or the first failure unchanged.
  ///
  /// The first state is always the initial value, so empty input succeeds
  /// with a single state. On failure, the partial history is discarded and
  /// no further elements are read.
  ///
  ///     let sums = [1, 2].resultReductions(0) { Result<Int, Never>.success($0 + $1) }
  ///
  /// - Complexity: O(n) time for constant-time steps and O(n) storage.
  @inlinable
  public func resultReductions<State, Failure: Error>(
    _ initial: State, _ step: (State, Element) -> Result<State, Failure>
  ) -> Result<[State], Failure> {
    #if true
    var states = [initial]
    for x in self {
      switch step(states[states.count - 1], x) {
      case .success(let next): states.append(next)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(states)
    #else
    resultReduce([initial]) { states, element in
      step(states[states.count - 1], element).map { states + [$0] }
    }
    #endif
  }
}
