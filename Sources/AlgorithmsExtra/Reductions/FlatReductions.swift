extension Collection {
  /// Returns one state history for each branch that consumes the entire input.
  ///
  /// Each history starts with `initial` and adds one state per element.
  /// Empty input yields `[[initial]]`. An empty candidate sequence prunes only
  /// that branch. Histories preserve candidate order and duplicates.
  ///
  ///     let paths = [1, 2].flatReductions(0) { s, x in [s, s + x] }
  ///     // [[0, 0, 0], [0, 0, 2], [0, 1, 1], [0, 1, 3]]
  ///
  /// Taking each history's last state gives the results of `flatReduce(_:_:)`.
  /// Use `lazy.flatReductions` to enumerate histories depth first.
  ///
  /// - Parameters:
  ///   - initial: The first state of every history.
  ///   - step: Returns the successors of the last state for the current element.
  /// - Complexity: Each extension takes time linear in the prefix length,
  ///   excluding candidate generation. Stores up to two levels of histories.
  @inlinable
  public func flatReductions<Result, Choices: Sequence>(
    _ initial: Result, _ step: (Result, Element) -> Choices
  ) -> [[Result]] where Choices.Element == Result {
    flatTransduce(initial) { state, element in
      step(state, element).lazy.map { ($0, $0) }
    }.map { [initial] + $0.outputs }
  }
}

extension LazySequenceProtocol {
  /// Lazily yields complete state histories in depth-first candidate order.
  ///
  /// Each history includes the initial state. Empty input yields one history
  /// containing only that state. Pruned branches yield no history.
  ///
  /// Each iterator reads the input once and reuses cached elements across branches.
  ///
  /// - Parameters:
  ///   - initial: The first state of every history.
  ///   - step: Returns the successors of the last state for the current element.
  /// - Complexity: O(1) amortized time per edge and O(n) time per completed
  ///   history for n inputs, excluding candidate generation and iteration.
  ///   Traversal uses O(n) space plus storage retained by candidate iterators.
  @inlinable
  public func flatReductions<Result, Choices: Sequence>(
    _ initial: Result, _ step: @escaping (Result, Element) -> Choices
  ) -> some Sequence<[Result]> where Choices.Element == Result {
    flatTransduce(initial) { state, element in
      step(state, element).lazy.map { ($0, $0) }
    }.lazy.map { [initial] + $0.outputs }
  }
}
