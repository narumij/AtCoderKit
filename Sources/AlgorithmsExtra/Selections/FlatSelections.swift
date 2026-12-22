extension Collection {
  /// Returns every complete selection, choosing one value for each input.
  ///
  /// Each step sees the chosen prefix and the current input. Returning no
  /// candidates prunes that prefix. Empty input produces one empty selection.
  /// Results preserve candidate order and duplicates. Use `lazy.flatSelections`
  /// to visit one path at a time instead of evaluating a whole level.
  ///
  /// - Parameter choices: Produces the finite candidates for a prefix.
  /// - Complexity: Each extension copies its prefix in linear time, in addition
  ///   to candidate generation. Stores up to two levels of prefixes.
  @inlinable
  public func flatSelections<Choices: Sequence>(
    _ choices: ([Choices.Element], Element) -> Choices
  ) -> [[Choices.Element]] {
    flatReduce([Choices.Element]()) { prefix, element in
      choices(prefix, element).map { prefix + [$0] }
    }
  }
}

extension LazySequenceProtocol {
  /// Lazily generates selections by choosing one value for each input element.
  ///
  /// The closure receives the values chosen so far and the current input
  /// element. Return an empty sequence to prune that branch. Candidates are
  /// visited depth first in the order provided, including duplicates.
  ///
  /// For example, choose a positive integer up to each limit, keeping the
  /// running sum at most three:
  ///
  ///     let rows = [2, 3].lazy.flatSelections { prefix, limit in
  ///       (1...limit).filter { prefix.reduce(0, +) + $0 <= 3 }
  ///     }
  ///     // [[1, 1], [1, 2], [2, 1]]
  ///
  /// Each iterator reads the input once and reuses cached elements across branches.
  ///
  /// - Parameter choices: Returns the candidates for the current input element
  ///   given the values already selected.
  /// - Returns: A sequence of complete selections. Empty input yields
  ///   one empty array without calling `choices`.
  /// - Complexity: O(1) amortized time per edge and O(n) time per returned
  ///   path of length n, excluding candidate generation and iteration.
  ///   The traversal uses O(n) storage excluding candidate iterators.
  ///   Retaining prefixes can cause quadratic copying and storage.
  @inlinable
  public func flatSelections<Choices: Sequence>(
    _ choices: @escaping ([Choices.Element], Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    #if false
    self.flatReduce([Choices.Element]()) { prefix, element in
      choices(prefix, element).lazy.map { prefix + [$0] }
    }
    #else
    typealias Frame = (element: Element, choices: Choices.Iterator?)
    let start = (started: false, input: Iterator?.none, frames: [Frame](), prefix: [Choices.Element]())
    return sequence(state: start) { search in
      if !search.started {
        search.started = true
        search.input = self.makeIterator()
        guard let element = search.input?.next() else { return [] }
        let first = choices([], element)
        search.frames.append((element, first.makeIterator()))
      }
      while !search.frames.isEmpty {
        let depth = search.prefix.count
        guard let output = search.frames[depth].choices?.next() else {
          search.frames[depth].choices = nil
          guard depth > 0 else { return nil }
          search.prefix.removeLast()
          continue
        }
        let next = depth + 1
        if next == search.frames.count {
          guard let element = search.input?.next() else {
            search.input = nil
            return search.prefix + [output]
          }
          search.frames.append((element, nil))
        }
        search.prefix.append(output)
        let children = choices(search.prefix, search.frames[next].element)
        search.frames[next].choices = children.makeIterator()
      }
      return nil
    }
    #endif
  }
}
