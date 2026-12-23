extension Sequence {
  /// Transforms each element using an accumulator and returns both the
  /// final accumulator and the outputs in input order.
  ///
  /// The closure returns the next accumulator and an output, which may differ in type.
  /// Each element produces exactly one output. The initial accumulator does not
  /// produce an output. An empty sequence returns the initial accumulator and [].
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
  ///   - initial: The accumulator passed to the first call to `step`.
  ///   - step: A closure that receives the accumulator and the current element
  ///     and returns the next accumulator and output for that element.
  /// - Returns: The final accumulator and an array of all outputs.
  /// - Throws: The first error thrown by `step`. No later elements are processed.
  /// - Complexity: O(n) time for a constant-time step and O(n) output storage.
  @inlinable
  public func transduce<Accumulator, Output>(
    _ initial: Accumulator, _ step: @escaping (Accumulator, Element) throws -> (Accumulator, Output)
  ) rethrows -> (accumulator: Accumulator, outputs: [Output]) {
    #if false
    typealias Path = (accumulator: Accumulator, outputs: [Output])
    return try reduce(Path(initial, [])) { path, element in
      let (next, output) = try step(path.accumulator, element)
      return Path(next, path.outputs + [output])
    }
    #else
    var outputs = [Output]()
    let accumulator = try reduce(initial) { accumulator, element in
      let (next, output) = try step(accumulator, element)
      outputs.append(output)
      return next
    }
    return (accumulator, outputs)
    #endif
  }
}

extension LazySequenceProtocol {
  /// Emits one output per input, carrying an accumulator between steps.
  ///
  /// Each iterator starts with `initial`. Requesting an output consumes one
  /// input. The initial and final accumulators are not emitted. Use the eager
  /// overload if you need the final accumulator.
  ///
  ///     let digits = [17, 9, 9].lazy.transduce(0) { carry, sum in
  ///       let total = carry + sum
  ///       return (total / 10, total % 10)
  ///     }
  ///     // Array(digits) == [7, 0, 0]
  ///
  /// - Complexity: O(1) to create. Each output requires one step.
  @inlinable
  public func transduce<Accumulator, Output>(
    _ initial: Accumulator,
    _ step: @escaping (consuming Accumulator, Element) -> (Accumulator, Output)
  ) -> some Sequence<Output> & LazySequenceProtocol {
    typealias Path = (accumulator: Accumulator, output: Output?)
    return _reduce(initial: Path(initial, nil)) { (path: consuming Path, element: Element) in
      let (next, output) = step(path.accumulator, element)
      return Path(next, .some(output))
    }.lazy.map { $0.output! }
  }
}
