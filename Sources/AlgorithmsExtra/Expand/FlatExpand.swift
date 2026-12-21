import Algorithms

extension Collection {
  /// Returns all visited nodes in depth-first preorder, starting with the root.
  ///
  /// Each input element supplies one level. Branches without children end early.
  /// Use `lazy.flatExpand(preorder:_:)` to stop before visiting the entire tree.
  ///
  /// - Complexity: Copied subtree arrays can take quadratic time on a chain.
  ///   Recursion depth grows with the height of the tree.
  @inlinable
  public func flatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: (Node, Element) -> Children
  ) -> [Node] where Children.Element == Node {
    func visit(_ node: Node, _ i: Index) -> [Node] {
      let here = CollectionOfOne(node)
      guard i != endIndex else { return Array(here) }
      let rest = step(node, self[i])
        .flatMap { visit($0, self.index(after: i)) }
      return Array(chain(here, rest))
    }
    return visit(initial, startIndex)
  }
}

extension PartialRangeFrom where Bound == Int {
  /// Returns all nodes in depth-first preorder. The expansion must terminate.
  ///
  /// - Complexity: Copied subtree arrays can take quadratic time on a chain.
  ///   Recursion depth grows with the height of the tree.
  @inlinable
  public func flatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: (Node, Int) -> Children
  ) -> [Node] where Children.Element == Node {
    (lowerBound..<Int.max).flatExpand(preorder: initial, step)
  }
}

extension LazyCollectionProtocol {
  /// Lazily visits the root and its descendants in depth-first preorder.
  ///
  /// The sequence starts with `initial`. Each time you request another result,
  /// iteration explores the children of the previous state in the order
  /// returned by `step`. If a branch has no children, iteration resumes at
  /// the nearest ancestor with an unexplored choice.
  ///
  ///     let sums = [1, 2].lazy.flatExpand(preorder: 0) { sum, x in [sum, sum + x] }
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
  /// - Complexity: O(1) to create. At depth d, a value passes through O(d)
  ///   nested iterators. Deep branches can exhaust the call stack.
  @inlinable
  public func flatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: @escaping (Node, Element) -> Children
  ) -> some Sequence<Node> where Children.Element == Node {
    func visit(_ node: Node, _ i: Index) -> AnySequence<Node> {
      let here = CollectionOfOne(node)
      guard i != endIndex else { return AnySequence(here) }
      let rest = here.lazy
        .flatMap { step($0, self[i]) }
        .flatMap { visit($0, self.index(after: i)) }
      return AnySequence(chain(here, rest))
    }
    return visit(initial, startIndex)
  }
}

extension LazySequenceProtocol where Elements == PartialRangeFrom<Int> {
  /// Lazily visits a tree in depth-first order without specifying a depth limit.
  ///
  /// The root is yielded first. To expand a node, `step` receives its state
  /// and the range's lower bound plus its depth. Return an empty sequence
  /// to end that branch. Siblings are visited in the order returned by `step`.
  ///
  ///     let nodes = (0...).lazy.flatExpand(preorder: 1) { n, _ in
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
  /// - Complexity: O(1) to create. At depth d, a value passes through O(d)
  ///   nested iterators. Deep branches can exhaust the call stack.
  @inlinable
  public func flatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: @escaping (Node, Int) -> Children
  ) -> some Sequence<Node> where Children.Element == Node {
    (elements.lowerBound..<Int.max).lazy.flatExpand(preorder: initial, step)
  }
}
