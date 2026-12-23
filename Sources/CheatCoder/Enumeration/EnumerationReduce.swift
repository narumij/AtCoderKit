import AlgorithmsAdvance
import AtCoderKit

public extension Sequence {
  /// 空集合を含む各部分集合を集計する。結果の添字は選んだ位置のビットマスク。
  @available(*, deprecated, renamed: "reduceSubsets(_:_:)")
  func 部分集合集計<R>(_ initial: R, _ combine: (R, Element) -> R) -> [R] {
    reduceSubsets(initial, combine)
  }
}

public extension Collection {
  /// k 個選ぶ組合せごとに集計する。添字の辞書順で、同じ値も別の位置として扱う。
  @available(*, deprecated, renamed: "reduceCombinations(ofCount:_:_:)")
  func 組合せ集計<R>(ofCount k: Int, _ initial: R, _ combine: @escaping (R, Element) -> R)
    -> some Sequence<R>
  {
    reduceCombinations(ofCount: k, initial, combine)
  }
}
