extension Sequence {
  /// Transforms each element using a running state and returns both the
  /// final state and the outputs in input order.
  ///
  /// The closure returns the next state and an output, which may differ in type.
  /// Each element produces exactly one output. The initial state does not
  /// produce an output. An empty sequence returns the initial state and [].
  ///
  /// For example, propagate carries through decimal column sums, starting
  /// with the least significant column:
  ///
  ///     let (carry, digits) = [17, 9, 9].transduce(0) { carry, sum in
  ///       let total = sum + carry
  ///       return (total / 10, total % 10)
  ///     }
  ///     // carry == 1, digits == [7, 0, 0]
  ///
  /// - Parameters:
  ///   - initial: The state passed to the first call to `step`.
  ///   - step: A closure that receives the state and the current element
  ///     and returns the next state and output for that element.
  /// - Returns: The final state and an array of all outputs.
  /// - Throws: The first error thrown by `step`. No later elements are processed.
  /// - Complexity: O(n) time for a constant-time step and O(n) output storage.
  @inlinable
  public func transduce<Accumulator, Output>(
    _ initial: Accumulator, _ step: (Accumulator, Element) throws -> (Accumulator, Output)
  ) rethrows -> (state: Accumulator, outputs: [Output]) {
    #if true
    var outputs = [Output]()
    let state = try reduce(initial) { state, element in
      let (next, output) = try step(state, element)
      outputs.append(output)
      return next
    }
    return (state, outputs)
    #else
    try reduce((state: initial, outputs: [Output]())) { path, element in
      let (next, output) = try step(path.state, element)
      return (state: next, outputs: path.outputs + [output])
    }
    #endif
  }
}
