extension Sequence where Element: Hashable {
  /// i < j かつ要素が等しい組の個数を一度の走査で数える。結果は Int に収まること。
  func equalPairCount() -> Int {
    var counts: [Element: Int] = [:]
    var result = 0
    for x in self {
      result += counts[x, default: 0]
      counts[x, default: 0] += 1
    }
    return result
  }
}
