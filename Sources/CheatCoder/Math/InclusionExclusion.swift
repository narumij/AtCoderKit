import Algorithms

public extension Collection {
  /// 包除原理で和集合の大きさを求める。各組の共通部分の大きさを渡す。
  /// combinations で空集合を除き、奇数個なら加算、偶数個なら減算する。
  ///
  ///     [2, 3].inclusionExclusion { 6 / $0.reduce(1, *) }  // 1...6 の 2 または 3 の倍数は 4 個
  func inclusionExclusion(_ intersectionSize: ([Element]) -> Int) -> Int {
    combinations(ofCount: 1...).reduce(0) { total, subset in
      let size = intersectionSize(subset)
      return subset.count.isMultiple(of: 2) ? total - size : total + size
    }
  }

  /// 包除原理。使い方は `inclusionExclusion(_:)` を参照。
  @available(*, deprecated, renamed: "inclusionExclusion(_:)")
  func 包除原理(_ intersectionSize: ([Element]) -> Int) -> Int {
    inclusionExclusion(intersectionSize)
  }
}
