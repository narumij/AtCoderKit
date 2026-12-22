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
  public func resultReductions<Success, Failure: Error>(
    _ initial: Success, _ step: (Success, Element) -> Result<Success, Failure>
  ) -> Result<[Success], Failure> {
    resultTransduce(initial) { state, element in
      step(state, element).map { ($0, $0) }
    }.map { [initial] + $0.outputs }
  }
}
