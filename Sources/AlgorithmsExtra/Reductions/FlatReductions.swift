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
  public func flatReductions<State, Next: Sequence>(
    _ initial: State, _ step: (State, Element) -> Next
  ) -> [[State]] where Next.Element == State {
    flatReduce([initial]) { states, element in
      step(states[states.count - 1], element).map { states + [$0] }
    }
  }
}

extension LazyCollectionProtocol {
  /// Lazily yields complete state histories in depth-first candidate order.
  ///
  /// Each history includes the initial state. Empty input yields one history
  /// containing only that state. Pruned branches yield no history.
  ///
  /// - Parameters:
  ///   - initial: The first state of every history.
  ///   - step: Returns the successors of the last state for the current element.
  /// - Complexity: O(1) amortized time per edge and O(n) time per completed
  ///   history for n inputs, excluding candidate generation and iteration.
  ///   Traversal uses O(n) space plus storage retained by candidate iterators.
  @inlinable
  public func flatReductions<State, Next: Sequence>(
    _ initial: State, _ step: @escaping (State, Element) -> Next
  ) -> some Sequence<[State]> where Next.Element == State {
    #if true
    flatSelections { (prefix: [State], element) in
      step(prefix.last ?? initial, element)
    }.lazy.map { [initial] + $0 }
    #else
    flatReduce([initial]) { states, element in
      step(states[states.count - 1], element).lazy.map { states + [$0] }
    }
    #endif
  }
}
