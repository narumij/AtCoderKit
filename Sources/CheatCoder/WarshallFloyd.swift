import Algorithms

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

private func allowingIntermediate<Distance: AdditiveArithmetic & Comparable>(
  _ k: Int, in dist: [[Distance]], infinity: Distance
) -> [[Distance]] {
  dist.map { row in
    let toK = row[k]
    guard toK != infinity else { return row }
    let via = dist[k].lazy.map { $0 == infinity ? infinity : toK + $0 }
    return zip(row, via).map(min)
  }
}

/// ワーシャルフロイド法。距離行列から全頂点間の最短距離を O(N³) で求める。
/// 正方行列の対角を 0、辺のない箇所を infinity とする。負閉路がないこと。
/// infinity はすべての有限距離より大きくし、有限距離どうしの和は型に収める。
///
///     let inf = Int.max
///     let d = [[0, 3, inf], [inf, 0, 2], [inf, inf, 0]]
///     warshallFloyd(d, infinity: inf)[0][2]  // 5
public func warshallFloyd<Distance: AdditiveArithmetic & Comparable>(
  _ dist: [[Distance]], infinity: Distance
) -> [[Distance]] {
  dist.indices.reduce(dist) { prev, k in
    allowingIntermediate(k, in: prev, infinity: infinity)
  }
}

/// ワーシャルフロイド法。使い方は `warshallFloyd(_:infinity:)` を参照。
@available(*, deprecated, renamed: "warshallFloyd(_:infinity:)")
public func ワーシャルフロイド法<Distance: AdditiveArithmetic & Comparable>(
  _ dist: [[Distance]], infinity: Distance
) -> [[Distance]] {
  warshallFloyd(dist, infinity: infinity)
}

/// 初期行列に続き、経由できる頂点を 0 から順に増やした距離行列を遅延列挙する。
/// 入力の条件は `warshallFloyd(_:infinity:)` と同じ。ABC208 D では初期行列を除く。
///
///     let stages = warshallFloydStages(d, infinity: inf)
///     let total = stages.lazy.dropFirst().joined().joined().filter { $0 != inf }.reduce(0, +)
public func warshallFloydStages<Distance: AdditiveArithmetic & Comparable>(
  _ dist: [[Distance]], infinity: Distance
) -> some Sequence<[[Distance]]> {
  dist.indices.lazy.reductions(dist) { prev, k in
    allowingIntermediate(k, in: prev, infinity: infinity)
  }
}

/// ワーシャルフロイド法の各段階。使い方は `warshallFloydStages(_:infinity:)` を参照。
@available(*, deprecated, renamed: "warshallFloydStages(_:infinity:)")
public func ワーシャルフロイド法の各段階<Distance: AdditiveArithmetic & Comparable>(
  _ dist: [[Distance]], infinity: Distance
) -> some Sequence<[[Distance]]> {
  warshallFloydStages(dist, infinity: infinity)
}
