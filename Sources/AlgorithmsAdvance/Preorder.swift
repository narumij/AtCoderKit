extension LazyCollectionProtocol {
  /// Lazily visits the root and its descendants in depth-first preorder.
  ///
  /// The sequence starts with `initial`. Each time you request another result,
  /// iteration explores the children of the previous state in the order
  /// returned by `step`. If a branch has no children, iteration resumes at
  /// the nearest ancestor with an unexplored choice.
  ///
  ///     let sums = [1, 2].lazy.preorder(0) { sum, x in [sum, sum + x] }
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
  public func preorder<Node, Children: Sequence>(
    _ initial: Node,
    _ step: @escaping (Node, Element) -> Children
  ) -> some Sequence<Node> where Children.Element == Node {
    typealias Visit = (value: Node, index: Index)
    typealias Frame = (index: Index, children: Children.Iterator)
    return sequence(state: (previous: Visit?.none, stack: [Frame]())) { traversal -> Node? in
      guard let parent = traversal.previous else {
        traversal.previous = (initial, startIndex)
        return .some(initial)
      }

      // Expand only when the caller asks for another visit.
      if parent.index != endIndex {
        let children = step(parent.value, self[parent.index])
        traversal.stack.append((index(after: parent.index), children.makeIterator()))
      }

      while let top = traversal.stack.indices.last {
        if let child = traversal.stack[top].children.next() {
          traversal.previous = (child, traversal.stack[top].index)
          return .some(child)
        }
        traversal.stack.removeLast()
      }
      return nil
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
  ///     let nodes = (0...).lazy.preorder(1) { n, _ in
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
  public func preorder<Node, Children: Sequence>(
    _ initial: Node,
    _ step: @escaping (Node, Int) -> Children
  ) -> some Sequence<Node> where Children.Element == Node {
    (elements.lowerBound..<Int.max).lazy.preorder(initial, step)
  }
}
