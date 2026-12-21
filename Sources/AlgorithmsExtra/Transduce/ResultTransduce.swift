extension Sequence {
  /// Transforms elements with an accumulator, returning the first failure
  /// unchanged. On failure, neither the accumulator nor the partial outputs are
  /// returned. No later elements are read.
  ///
  /// - Parameters:
  ///   - initial: The accumulator before processing the first element.
  ///   - step: Returns the next accumulator and one output on success.
  /// - Returns: On success, the final accumulator and outputs in input order.
  ///   Empty input succeeds with the initial accumulator and no outputs.
  /// - Complexity: O(n) time for constant-time steps and O(n) output storage.
  @inlinable
  public func resultTransduce<Accumulator, Output, Failure: Error>(
    _ initial: Accumulator, _ step: (Accumulator, Element) -> Result<(Accumulator, Output), Failure>
  ) -> Result<(accumulator: Accumulator, outputs: [Output]), Failure> {
    #if REDUCE_COMPOSITION
    typealias Path = (accumulator: Accumulator, outputs: [Output])
    return resultReduce(Path(initial, [])) { path, element in
      step(path.accumulator, element).map { next, output in
        Path(next, path.outputs + [output])
      }
    }
    #else
    var outputs = [Output]()
    let accumulator = resultReduce(initial) { accumulator, element in
      step(accumulator, element).map { next, output in
        outputs.append(output)
        return next
      }
    }
    return accumulator.map { ($0, outputs) }
    #endif
  }
}
