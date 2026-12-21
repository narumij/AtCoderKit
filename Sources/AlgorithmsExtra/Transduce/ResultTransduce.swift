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
  public func resultTransduce<Accumulator, Output, Failure: Error>(
    _ initial: Accumulator, _ step: (Accumulator, Element) -> Result<(Accumulator, Output), Failure>
  ) -> Result<(state: Accumulator, outputs: [Output]), Failure> {
    #if true
    var outputs = [Output]()
    let state = resultReduce(initial) { state, element in
      step(state, element).map { next, output in
        outputs.append(output)
        return next
      }
    }
    return state.map { ($0, outputs) }
    #else
    resultReduce((state: initial, outputs: [Output]())) { path, element in
      step(path.state, element).map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
    #endif
  }
}
