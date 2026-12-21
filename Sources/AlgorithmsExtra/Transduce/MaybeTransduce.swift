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
  public func maybeTransduce<Accumulator, Output>(
    _ initial: Accumulator, _ step: (Accumulator, Element) throws -> (Accumulator, Output)?
  ) rethrows -> (state: Accumulator, outputs: [Output])? {
    #if true
    var outputs = [Output]()
    let state = try maybeReduce(initial) { state, element in
      try step(state, element).map { next, output in
        outputs.append(output)
        return next
      }
    }
    return state.map { ($0, outputs) }
    #else
    try maybeReduce((state: initial, outputs: [Output]())) { path, element in
      try step(path.state, element).map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
    #endif
  }
}
