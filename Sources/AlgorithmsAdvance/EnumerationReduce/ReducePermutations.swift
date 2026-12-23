extension Collection {
  /// Lazily folds each permutation of distinct positions in lexicographic index order.
  ///
  /// Permutations sharing a prefix reuse its partial result. Equal elements
  /// at different positions are separate choices. The last position varies
  /// fastest.
  ///
  ///     let numbers = [1, 2, 3].reducePermutations(ofCount: 2, 0) { $0 * 10 + $1 }
  ///     Array(numbers) // [12, 13, 21, 23, 31, 32]
  ///
  /// - Parameters:
  ///   - k: The number of positions to select, or `nil` to use all positions.
  ///     If supplied, it must be nonnegative.
  ///   - initial: The result for the empty permutation.
  ///   - combine: Extends a partial result without modifying earlier results.
  /// - Returns: One result per permutation. Selecting zero positions yields
  ///   only `initial`. Selecting more positions than available yields no results.
  /// - Complexity: For n elements, setup takes O(n) time. Each expanded
  ///   prefix scans at most n positions. Iteration calls `combine` once per
  ///   nonempty prefix visited and stores O(n) indices and partial results.
  @inlinable
  public func reducePermutations<Result>(
    ofCount k: Int? = nil,
    _ initial: Result,
    _ combine: @escaping (Result, Element) -> Result
  ) -> some Sequence<Result> {
    precondition((k ?? 0) >= 0)
    let positions = k == 0 ? [] : Array(indices)
    let length = k ?? positions.count
    let used = Array(repeating: false, count: positions.count)
    let root = (next: 0, value: initial)
    let start = (used: used, stack: length <= positions.count ? [root] : [])
    return sequence(state: start) { state -> Result? in
      while let depth = state.stack.indices.last {
        if depth == length {
          return .some(state.stack.removeLast().value)
        }
        let i = state.stack[depth].next
        if i == positions.count {
          state.stack.removeLast()
          if depth > 0 {
            state.used[state.stack[depth - 1].next - 1] = false
          }
          continue
        }
        state.stack[depth].next += 1
        if state.used[i] { continue }
        let value = combine(state.stack[depth].value, self[positions[i]])
        if depth + 1 == length { return .some(value) }
        state.used[i] = true
        state.stack.append((0, value))
      }
      return nil
    }
  }
}
