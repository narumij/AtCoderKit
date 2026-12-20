extension Collection {

  /// Lazily folds each selection of `k` positions in lexicographic index order.
  ///
  /// Selections sharing a prefix reuse its partial result. Do not mutate
  /// previously returned accumulators. Equal values at different positions
  /// are separate choices.
  ///
  ///     Array([1, 2, 4].combinationReductions(ofCount: 2, 0, +)) // [3, 5, 6]
  ///
  /// - Parameters:
  ///   - k: A nonnegative number of elements to select.
  ///   - initial: The result for the empty selection.
  ///   - combine: Extends a partial result with one selected element.
  /// - Returns: One result for each combination, just `initial` for zero
  ///   elements, or no results when `k` exceeds the collection's count.
  /// - Complexity: Reads `count` once for positive `k`. Iteration stores
  ///   O(k + 1) partial results and calls `combine` once per nonempty
  ///   selection prefix visited.
  @inlinable
  public func combinationReductions<Result>(
    ofCount k: Int,
    _ initial: Result,
    _ combine: @escaping (Result, Element) -> Result
  ) -> some Sequence<Result> {
    precondition(k >= 0)
    #if true
    let n = k == 0 ? 0 : count
    let root = (next: startIndex, remaining: n, value: initial)
    return sequence(state: [root]) { stack -> Result? in
      while let node = stack.popLast() {
        let needed = k - stack.count
        if needed == 0 { return node.value }
        if node.remaining < needed { continue }

        let next = index(after: node.next)
        let remaining = node.remaining - 1
        // 戻ってきたらこの要素を飛ばす。先に、この要素を選んだ続きを調べる。
        stack.append((next, remaining, node.value))
        stack.append((next, remaining, combine(node.value, self[node.next])))
      }
      return nil
    }
    #else
    return (0..<k).flatReduce((next: startIndex, value: initial)) { state, depth in
      indices[state.next...].dropLast(k - depth - 1).lazy.map { i in
        (next: index(after: i), value: combine(state.value, self[i]))
      }
    }.lazy.map(\.value)
    #endif
  }
}
