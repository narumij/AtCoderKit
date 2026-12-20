extension Sequence {
  /// Transforms elements with a running state until the first nil.
  /// Returning nil instead of a pair stops traversal and discards the partial result.
  /// If Output is optional, returning (nextState, nil) records nil and continues.
  ///
  /// - Parameters:
  ///   - initial: The state before processing the first element.
  ///   - step: Returns the next state and one output on success.
  /// - Returns: On success, the final state and outputs in input order.
  ///   Empty input succeeds with the initial state and no outputs.
  /// - Throws: The first error thrown by `step`. No further input is read.
  /// - Complexity: O(n) time for constant-time steps and O(n) output storage.
  @inlinable
  public func maybeTransduce<State, Output>(
    _ initial: State, _ step: (State, Element) throws -> (State, Output)?
  ) rethrows -> (state: State, outputs: [Output])? {
    var state = initial
    let outputs = try maybeCollect { element -> Output? in
      guard let (next, output) = try step(state, element) else { return nil }
      state = next
      return .some(output)
    }
    return outputs.map { (state, $0) }
  }
}
