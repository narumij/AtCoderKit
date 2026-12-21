extension Collection {
  /// Returns the final state and ordered outputs of every complete path.
  ///
  /// Each step advances all paths of the same depth. An empty input yields
  /// one path with the initial state and no outputs. Empty choices prune a path.
  /// Use `lazy.flatTransduce` for depth-first evaluation or partial consumption.
  ///
  /// - Parameters:
  ///   - initial: The state before the first input.
  ///   - step: Produces a finite sequence of next-state and output pairs.
  /// - Complexity: Each extension copies the output prefix in linear time,
  ///   in addition to candidate generation. Stores up to two levels of paths.
  @inlinable
  public func flatTransduce<Accumulator, Output, Choices: Sequence>(
    _ initial: Accumulator, _ step: (Accumulator, Element) -> Choices
  ) -> [(state: Accumulator, outputs: [Output])] where Choices.Element == (Accumulator, Output) {
    flatReduce((state: initial, outputs: [Output]())) { path, element in
      step(path.state, element).map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
  }
}

extension LazyCollectionProtocol {
  /// Lazily enumerates complete paths, retaining a final state and one output
  /// per input element on each path.
  ///
  /// Each candidate specifies its own next state and output. An empty candidate
  /// sequence prunes only that branch. Results follow depth-first traversal in
  /// candidate order, including duplicates. Empty input yields a single pair
  /// containing the initial state and an empty output array.
  ///
  ///     let paths = [1, 2].lazy.flatTransduce(0) { sum, x in
  ///       [(sum, false), (sum + x, true)]
  ///     }
  ///     // States: 0, 2, 1, 3. Outputs record which elements were taken.
  ///
  /// - Parameters:
  ///   - initial: The state before making any choices.
  ///   - step: Returns ordered (next state, output) pairs for one input.
  /// - Returns: A lazy sequence of completed paths.
  /// - Complexity: O(1) amortized time per edge and O(n) time per returned
  ///   path of length n, excluding candidate generation and iteration.
  ///   The traversal uses O(n) storage excluding candidate iterators.
  @inlinable
  public func flatTransduce<Accumulator, Output, Choices: Sequence>(
    _ initial: Accumulator, _ step: @escaping (Accumulator, Element) -> Choices
  ) -> some Sequence<(state: Accumulator, outputs: [Output])> where Choices.Element == (Accumulator, Output) {
    #if true
    typealias Frame = (next: Index, choices: Choices.Iterator)
    let start = (started: false, stack: [Frame](), prefix: [Output]())
    return sequence(state: start) { search in
      if !search.started {
        search.started = true
        guard !isEmpty else { return (state: initial, outputs: []) }
        let first = step(initial, self[startIndex])
        search.stack.append((index(after: startIndex), first.makeIterator()))
      }
      // Each non-root frame owns one value in the shared output prefix.
      while let top = search.stack.indices.last {
        guard let (state, output) = search.stack[top].choices.next() else {
          search.stack.removeLast()
          if top > 0 { search.prefix.removeLast() }
          continue
        }
        let i = search.stack[top].next
        if i == endIndex { return (state: state, outputs: search.prefix + [output]) }
        search.prefix.append(output)
        let children = step(state, self[i])
        search.stack.append((index(after: i), children.makeIterator()))
      }
      return nil
    }
    #else
    self.flatReduce((state: initial, outputs: [Output]())) { path, element in
      step(path.state, element).lazy.map { next, output in
        (state: next, outputs: path.outputs + [output])
      }
    }
    #endif
  }
}
