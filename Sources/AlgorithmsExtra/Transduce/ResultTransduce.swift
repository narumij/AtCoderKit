extension Sequence {
  /// Transforms elements with a running state, returning the first failure
  /// unchanged. On failure, neither the state nor the partial outputs are
  /// returned. No later elements are read.
  ///
  /// - Parameters:
  ///   - initial: The state before processing the first element.
  ///   - step: Returns the next state and one output on success.
  /// - Returns: On success, the final state and outputs in input order.
  ///   Empty input succeeds with the initial state and no outputs.
  /// - Complexity: O(n) time for constant-time steps and O(n) output storage.
  @inlinable
  public func resultTransduce<State, Output, Failure: Error>(
    _ initial: State, _ step: (State, Element) -> Result<(State, Output), Failure>
  ) -> Result<(state: State, outputs: [Output]), Failure> {
    var state = initial
    return resultCollect { element in
      step(state, element).map { next, output in
        state = next
        return output
      }
    }.map { (state, $0) }
  }
}
