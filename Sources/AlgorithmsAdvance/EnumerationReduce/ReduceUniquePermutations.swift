extension Collection where Element: Hashable {
  /// Lazily folds each distinct permutation in the order of `uniquePermutations(ofCount:)`.
  ///
  /// Values are ordered by first occurrence. Equal elements share one
  /// choice with a limited number of uses. Distinct permutations can still
  /// produce equal results.
  ///
  ///     let numbers = [1, 1, 2].reduceUniquePermutations(ofCount: 2, 0) { $0 * 10 + $1 }
  ///     Array(numbers) // [11, 12, 21]
  ///
  /// - Parameters:
  ///   - k: The number of elements to select, or `nil` to use all elements.
  ///     If supplied, it must be nonnegative.
  ///   - initial: The result for the empty permutation.
  ///   - combine: Extends a partial result shared by all permutations with
  ///     the same prefix. Do not mutate previously returned results.
  /// - Returns: One result per distinct permutation. Selecting zero elements
  ///   yields only `initial`. Selecting more than available yields no results.
  /// - Complexity: For n elements with d distinct values, setup takes O(n)
  ///   expected time. Each expanded prefix scans at most d choices. Iteration
  ///   stores O(d + k + 1) entries and calls `combine` once per nonempty
  ///   prefix visited.
  @inlinable
  public func reduceUniquePermutations<Result>(
    ofCount k: Int? = nil,
    _ initial: Result,
    _ combine: @escaping (Result, Element) -> Result
  ) -> some Sequence<Result> {
    precondition((k ?? 0) >= 0)
    var slots: [Element: Int] = [:]
    var values: [Element] = []
    var counts: [Int] = []
    var n = 0
    if k != 0 {
      for element in self {
        if let i = slots[element] {
          counts[i] += 1
        } else {
          slots[element] = values.count
          values.append(element)
          counts.append(1)
        }
        n += 1
      }
    }
    let length = k ?? n
    let root = (next: 0, value: initial)
    let start = (remaining: counts, stack: length <= n ? [root] : [])
    return sequence(state: start) { state -> Result? in
      while let depth = state.stack.indices.last {
        if length == 0 { return .some(state.stack.removeLast().value) }
        let i = state.stack[depth].next
        if i == values.count {
          state.stack.removeLast()
          if depth > 0 {
            state.remaining[state.stack[depth - 1].next - 1] += 1
          }
          continue
        }
        state.stack[depth].next += 1
        guard state.remaining[i] > 0 else { continue }
        let value = combine(state.stack[depth].value, values[i])
        if depth + 1 == length { return .some(value) }
        state.remaining[i] -= 1
        state.stack.append((0, value))
      }
      return nil
    }
  }
}
