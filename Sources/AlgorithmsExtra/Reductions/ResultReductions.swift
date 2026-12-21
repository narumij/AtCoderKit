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
    resultSelections { (prefix: [State], element) in
      step(prefix.last ?? initial, element)
    }.map { [initial] + $0 }
  }
}
