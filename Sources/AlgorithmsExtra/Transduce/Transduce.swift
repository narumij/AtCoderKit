extension Sequence {
  /// Transforms each element using a running state and returns both the
  /// final state and the outputs in input order.
  ///
  /// The closure can update the state and return a value of a different type.
  /// Each element produces exactly one output. The initial state does not
  /// produce an output. An empty sequence returns the initial state and [].
  ///
  /// For example, propagate carries through decimal column sums, starting
  /// with the least significant column:
  ///
  ///     let (carry, digits) = [17, 9, 9].transduce(0) { carry, sum in
  ///       let total = sum + carry
  ///       carry = total / 10
  ///       return total % 10
  ///     }
  ///     // carry == 1, digits == [7, 0, 0]
  ///
  /// - Parameters:
  ///   - initial: The state passed to the first call to `step`.
  ///   - step: A closure that receives the state and the current element
  ///     and returns the output for that element.
  /// - Returns: The final state and an array of all outputs.
  /// - Throws: The first error thrown by `step`. No later elements are processed.
  /// - Complexity: O(n) time for a constant-time step and O(n) output storage.
  @inlinable
  public func transduce<State, Output>(
    _ initial: State, _ step: (inout State, Element) throws -> Output
  ) rethrows -> (state: State, outputs: [Output]) {
    var state = initial
    let outputs = try map { try step(&state, $0) }
    return (state, outputs)
  }
}
