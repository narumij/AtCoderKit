import Algorithms

extension Sequence where Element: Collection {

  /// 各列から一つずつ選んだときの累積結果を直積順に返す。
  /// 各段で途中結果を配列に保持する。演算は以前の結果を変更しないこと。
  func productReductions<Result>(
    _ initial: Result,
    _ combine: (Result, Element.Element) throws -> Result
  ) rethrows -> [Result] {
    var results = [initial]
    for axis in self {
      if axis.isEmpty { return [] }
      results = try product(results, axis).map { try combine($0, $1) }
    }
    return results
  }
}
