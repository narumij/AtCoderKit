extension Collection {
  /// Returns all sequences of length k, allowing the same position to be chosen repeatedly.
  public func repeatedPermutations(ofCount k: Int) -> some Sequence<[Element]> {
    repeatElement(self, count: k).cartesianProduct()
  }
}
