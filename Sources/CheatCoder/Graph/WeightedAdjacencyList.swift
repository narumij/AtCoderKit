import SwiftGraph

public extension Array {
  /// 非負の重みでの最短距離と経路復元
  @available(*, deprecated, renamed: "shortestPaths(from:)")
  func ダイクストラ法<Weight: AdditiveArithmetic & Comparable>(from start: Int) -> WeightedShortestPaths<Weight>
  where Element == [(Int, Weight)] {
    shortestPaths(from: start)
  }

  /// 非負の重みでの距離のみ。未到達は nil
  @available(*, deprecated, renamed: "distances(from:)")
  func 最短距離<Weight: AdditiveArithmetic & Comparable>(from start: Int) -> [Weight?]
  where Element == [(Int, Weight)] {
    distances(from: start)
  }
}
