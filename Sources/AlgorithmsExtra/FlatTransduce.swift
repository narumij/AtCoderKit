extension Collection {
  /// Lazily enumerates complete paths, retaining a final state and one output
  /// per input element on each path.
  ///
  /// Each candidate specifies its own next state and output. An empty candidate
  /// sequence prunes only that branch. Results follow depth-first traversal in
  /// candidate order, including duplicates. Empty input yields a single pair
  /// containing the initial state and an empty output array.
  ///
  ///     let paths = [1, 2].flatTransduce(0) { sum, x in
  ///       [(sum, false), (sum + x, true)]
  ///     }
  ///     // States: 0, 2, 1, 3. Outputs record which elements were taken.
  ///
  /// - Parameters:
  ///   - initial: The state before making any choices.
  ///   - step: Returns ordered (next state, output) pairs for one input.
  /// - Returns: A lazy sequence of completed paths.
  /// - Complexity: Extending a path of length d takes O(d + 1) time.
  ///   Active prefixes can occupy O(n²) space for depth n, excluding candidates.
  @inlinable
  public func flatTransduce<State, Output, Choices: Sequence>(
    _ initial: State, _ step: @escaping (State, Element) -> Choices
  ) -> some Sequence<(state: State, outputs: [Output])> where Choices.Element == (State, Output) {
    flatReduce((state: initial, outputs: [Output]())) { path, element in
      step(path.state, element).lazy.map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
  }
}
