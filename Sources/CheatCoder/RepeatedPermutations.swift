import AtCoderKit

extension Collection {
  /// Returns all sequences of length k, allowing the same position to be chosen repeatedly.
  func repeatedPermutations(ofCount k: Int) -> some Sequence<[Element]> {
    repeatElement(self, count: k).cartesianProduct()
  }

  /// 同じ位置を何度でも選べる長さ k の列を列挙する。
  @available(*, deprecated, renamed: "repeatedPermutations(ofCount:)")
  func 重複順列(ofCount k: Int) -> some Sequence<[Element]> {
    repeatedPermutations(ofCount: k)
  }
}
