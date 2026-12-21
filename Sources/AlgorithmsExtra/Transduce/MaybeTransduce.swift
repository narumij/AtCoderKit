extension Sequence {
  /// Transforms elements with an accumulator until the first nil.
  /// Returning nil instead of a pair stops traversal and discards the partial result.
  /// If Output is optional, returning (nextAccumulator, nil) records nil and continues.
  ///
  /// - Parameters:
  ///   - initial: The accumulator before processing the first element.
  ///   - step: Returns the next accumulator and one output on success.
  /// - Returns: On success, the final accumulator and outputs in input order.
  ///   Empty input succeeds with the initial accumulator and no outputs.
  /// - Throws: The first error thrown by `step`. No further input is read.
  /// - Complexity: O(n) time for constant-time steps and O(n) output storage.
  @inlinable
  public func maybeTransduce<Accumulator, Output>(
    _ initial: Accumulator, _ step: (Accumulator, Element) throws -> (Accumulator, Output)?
  ) rethrows -> (accumulator: Accumulator, outputs: [Output])? {
    #if REDUCE_COMPOSITION
    typealias Path = (accumulator: Accumulator, outputs: [Output])
    return try maybeReduce(Path(initial, [])) { path, element in
      try step(path.accumulator, element).map { next, output in
        Path(next, path.outputs + [output])
      }
    }
    #else
    var outputs = [Output]()
    let accumulator = try maybeReduce(initial) { accumulator, element in
      try step(accumulator, element).map { next, output in
        outputs.append(output)
        return next
      }
    }
    return accumulator.map { ($0, outputs) }
    #endif
  }
}
