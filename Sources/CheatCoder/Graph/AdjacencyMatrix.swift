import SwiftGraph

public extension Array {
  /// 負閉路のないグラフの全点対最短距離
  @available(*, deprecated, renamed: "allPairsDistances(infinity:)")
  func ワーシャルフロイド法<Weight: AdditiveArithmetic & Comparable>(infinity: Weight) -> [[Weight]]
  where Element == [Weight] {
    allPairsDistances(infinity: infinity)
  }

  /// 初期行列を含めて遅延列挙
  @available(*, deprecated, renamed: "allPairsDistanceStages(infinity:)")
  func ワーシャルフロイド法の各段階<Weight: AdditiveArithmetic & Comparable>(infinity: Weight) -> some Sequence<[[Weight]]>
  where Element == [Weight] {
    allPairsDistanceStages(infinity: infinity)
  }
}
