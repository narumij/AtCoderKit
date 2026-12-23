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
  @_disfavoredOverload
  @inlinable
  public func flatReductions<Result, Choices: Sequence>(
    _ initial: Result, _ step: @escaping (Result, Element) -> Choices
  ) -> [[Result]] where Choices.Element == Result {
    flatTransduce(initial) { state, element in
      step(state, element).lazy.map { ($0, $0) }
    }.map { [initial] + $0.outputs }
  }

  /// Returns complete branch histories starting with the first element.
  ///
  /// Empty input yields one empty history. A single element forms a history
  /// without calling `step`. A step with no candidates prunes only that branch.
  ///
  /// - Complexity: Each branch extension takes time linear in the history length,
  ///   excluding candidate generation.
  @_disfavoredOverload
  @inlinable
  public func flatReductions<Choices: Sequence>(
    _ step: @escaping (Element, Element) -> Choices
  ) -> [[Element]] where Choices.Element == Element {
    guard let initial = first else { return [[]] }
    return dropFirst().flatReductions(initial, step)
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
  ) -> some Sequence<[Result]> & LazySequenceProtocol where Choices.Element == Result {
    flatTransduce(initial) { state, element in
      step(state, element).lazy.map { ($0, $0) }
    }.lazy.map { [initial] + $0.outputs }
  }

  /// Lazily yields complete histories starting with the first element.
  ///
  /// Empty input yields one empty history. The first element seeds every
  /// branch without calling `step`. Subsequent elements are read on demand.
  ///
  /// - Complexity: O(1) to create. Traversal has the same cost as
  ///   `flatReductions(_:_:)` on the remaining elements.
  @inlinable
  public func flatReductions<Choices: Sequence>(
    _ step: @escaping (Element, Element) -> Choices
  ) -> some Sequence<[Element]> & LazySequenceProtocol where Choices.Element == Element {
    CollectionOfOne(()).lazy.flatMap { _ -> AnySequence<[Element]> in
      var iterator = self.makeIterator()
      guard let initial = iterator.next() else { return AnySequence([[]]) }
      return AnySequence(IteratorSequence(iterator).lazy.flatReductions(initial, step))
    }
  }
}
