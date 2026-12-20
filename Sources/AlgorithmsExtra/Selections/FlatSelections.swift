extension Collection {
  /// Lazily generates selections by choosing one value for each input element.
  ///
  /// The closure receives the values chosen so far and the current input
  /// element. Return an empty sequence to prune that branch. Candidates are
  /// visited depth first in the order provided, including duplicates.
  ///
  /// For example, choose a positive integer up to each limit, keeping the
  /// running sum at most three:
  ///
  ///     let rows = [2, 3].flatSelections { prefix, limit in
  ///       (1...limit).filter { prefix.reduce(0, +) + $0 <= 3 }
  ///     }
  ///     // [[1, 1], [1, 2], [2, 1]]
  ///
  /// - Parameter choices: Returns the candidates for the current input element
  ///   given the values already selected.
  /// - Returns: A sequence of complete selections. An empty collection yields
  ///   one empty array without calling `choices`.
  /// - Complexity: Extending a prefix of length d takes O(d + 1) time.
  ///   For n input elements, active prefixes occupy O(n²) space in the
  ///   worst case, excluding candidate storage.
  @inlinable
  public func flatSelections<Choices: Sequence>(
    _ choices: @escaping ([Choices.Element], Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    flatReduce([Choices.Element]()) { prefix, element in
      choices(prefix, element).lazy.map { prefix + [$0] }
    }
  }
}
