extension Collection {
  /// Returns every visited state in depth-first preorder, starting with `initial`.
  ///
  /// Includes the last state of pruned branches. Empty input returns the root.
  /// Use `lazy._flatReductions` to stop before the traversal finishes.
  ///
  /// - Parameters:
  ///   - initial: The root of the search.
  ///   - step: Produces the children of a state for the next input.
  /// - Complexity: Linear time and result storage in the number of visited nodes,
  ///   excluding child generation. The traversal stack grows with depth.
  @inlinable
  public func _flatReductions<State, Next: Sequence>(
    _ initial: State, _ step: (State, Element) -> Next
  ) -> [State] where Next.Element == State {
    #if true
    var states = [initial]
    guard startIndex != endIndex else { return states }

    typealias Frame = (next: Index, choices: Next.Iterator)
    var stack: [Frame] = [(index(after: startIndex), step(initial, self[startIndex]).makeIterator())]
    while let top = stack.indices.last {
      guard let state = stack[top].choices.next() else {
        stack.removeLast()
        continue
      }
      states.append(state)
      let i = stack[top].next
      if i != endIndex {
        stack.append((index(after: i), step(state, self[i]).makeIterator()))
      }
    }
    return states
    #else
    // Preorder includes the current state even when the branch ends early.
    func visit(_ state: State, _ i: Index) -> [State] {
      guard i != endIndex else { return [state] }
      let next = index(after: i)
      return [state] + step(state, self[i]).flatMap { visit($0, next) }
    }
    return visit(initial, startIndex)
    #endif
  }

  /// Returns all states in preorder using the first element as the root.
  /// Empty input returns an empty array.
  ///
  /// - Complexity: Linear time and result storage in the number of visited nodes,
  ///   excluding child generation.
  @inlinable
  public func _flatReductions<Next: Sequence>(
    _ step: (Element, Element) -> Next
  ) -> [Element] where Next.Element == Element {
    guard let initial = first else { return [] }
    return dropFirst()._flatReductions(initial, step)
  }
}

extension PartialRangeFrom where Bound == Int {
  /// Returns all states of a finite tree in preorder, including the root.
  /// The first depth label is the lower bound. Return no children to end a
  /// branch. Use `lazy._flatReductions` when the tree may be infinite.
  ///
  /// - Complexity: Linear time and result storage in the number of visited nodes,
  ///   excluding child generation.
  @inlinable
  public func _flatReductions<State, Next: Sequence>(
    _ initial: State, _ step: (State, Int) -> Next
  ) -> [State] where Next.Element == State {
    (lowerBound..<Int.max)._flatReductions(initial, step)
  }
}

extension LazyCollectionProtocol {
  /// Lazily visits every state of a branching reduction in depth-first order.
  ///
  /// The sequence starts with `initial`. Each time you request another result,
  /// iteration explores the children of the previous state in the order
  /// returned by `step`. If a branch has no children, iteration resumes at
  /// the nearest ancestor with an unexplored choice.
  ///
  ///     let sums = [1, 2].lazy._flatReductions(0) { sum, x in [sum, sum + x] }
  ///     print(Array(sums))  // [0, 0, 0, 2, 1, 1, 3]
  ///
  /// Equal values reached along different paths appear separately. When
  /// every step returns exactly one choice, the result order matches
  /// `reductions(_:_:)`. Use `flatReduce(_:_:)` to visit only final states.
  ///
  /// - Parameters:
  ///   - initial: The first result, before consuming any input.
  ///   - step: Returns the possible next states for a state and an element.
  ///     An empty sequence ends the branch without discarding its last state.
  /// - Returns: A sequence of initial, intermediate, and final states.
  ///   An empty collection yields only `initial`.
  /// - Complexity: O(1) to create the sequence. Each iterator stores O(d)
  ///   indices and candidate iterators at depth d, plus the state and any
  ///   storage retained by the candidates. Work depends on the branches
  ///   visited and the cost of generating their candidates.
  @inlinable
  public func _flatReductions<State, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next
  ) -> some Sequence<State> where Next.Element == State {
    typealias Node = (next: Index, value: State)
    let start = (
      started: false,
      pending: Node(next: startIndex, value: initial),
      stack: [(next: Index, choices: Next.Iterator)]()
    )
    return sequence(state: start) { search -> State? in
      if !search.started {
        search.started = true
        return .some(initial)
      }

      let i = search.pending.next
      if i != endIndex {
        let choices = step(search.pending.value, self[i])
        search.stack.append((index(after: i), choices.makeIterator()))
      }
      while let top = search.stack.indices.last {
        guard let value = search.stack[top].choices.next() else {
          search.stack.removeLast()
          continue
        }
        search.pending = (search.stack[top].next, value)
        return .some(value)
      }
      return nil
    }
  }

  /// Lazily visits the states of a branching reduction starting with the
  /// first element of the collection.
  ///
  /// The first element is yielded unchanged. Each remaining element supplies
  /// one level of choices, visited in depth-first order.
  ///
  ///     let values = [1, 2, 3].lazy._flatReductions { x, y in [x + y, x - y] }
  ///     print(Array(values))  // [1, 3, 6, 0, -1, 2, -4]
  ///
  /// - Parameter step: Returns the next states for a state and an element.
  /// - Returns: An empty sequence for an empty collection. Otherwise, the
  ///   result is equivalent to calling `_flatReductions(_:_:)` on the remaining
  ///   elements with the first element as the initial state.
  /// - Complexity: O(1) to create the sequence. Iteration stores O(d) indices
  ///   and candidate iterators at depth d, plus any state they retain.
  @inlinable
  public func _flatReductions<Next: Sequence>(
    _ step: @escaping (Element, Element) -> Next
  ) -> some Sequence<Element> where Next.Element == Element {
    prefix(1).lazy.flatMap { initial in
      dropFirst().lazy._flatReductions(initial, step)
    }
  }
}

extension LazySequenceProtocol where Elements == PartialRangeFrom<Int> {
  /// Lazily visits a tree in depth-first order without specifying a depth limit.
  ///
  /// The root is yielded first. To expand a node, `step` receives its state
  /// and the range's lower bound plus its depth. Return an empty sequence
  /// to end that branch. Siblings are visited in the order returned by `step`.
  ///
  ///     let nodes = (0...).lazy._flatReductions(1) { n, _ in
  ///       n < 3 ? [2 * n, 2 * n + 1] : []
  ///     }
  ///     print(Array(nodes))  // [1, 2, 4, 5, 3]
  ///
  /// A branch that never ends can prevent later siblings from being visited.
  /// The traversal uses `lowerBound..<Int.max`, so a node at `Int.max`
  /// is yielded but never expanded.
  ///
  /// - Parameters:
  ///   - initial: The root state.
  ///   - step: Returns the child states for a node and its depth label.
  /// - Returns: A lazy sequence of states in preorder, preserving duplicates.
  /// - Complexity: O(1) to create. At depth d, iteration stores O(d) pending
  ///   iterators plus the storage they retain.
  @inlinable
  public func _flatReductions<State, Next: Sequence>(
    _ initial: State,
    _ step: @escaping (State, Int) -> Next
  ) -> some Sequence<State> where Next.Element == State {
    (elements.lowerBound..<Int.max).lazy._flatReductions(initial, step)
  }
}
