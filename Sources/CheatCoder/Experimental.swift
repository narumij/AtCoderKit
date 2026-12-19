// 実装が Tests/ExperimentalTests にあるもの。CheatTests からは参照できないので、補完で見つけるための目印だけ置く。
// 呼ぶと停止する。使うときは置き場所のファイルを提出コードに写す。

/// 二項係数 mod p。階乗と逆元の表を作り、nCk を O(1) で返す（鉄則 A30・B30・C13）。
/// 置き場所: Tests/ExperimentalTests/Binomial.swift
///
///     let binom = Binomial<mint>(upTo: n)
///     binom(n, k)
@available(*, deprecated, message: "Binomial(upTo:)")
func 二項係数() -> Never {
  fatalError("Tests/ExperimentalTests/Binomial.swift")
}

/// ダイクストラ法。頂点 0..<count の最短距離。visit で辺をたどり relax に渡す（鉄則 A64・B64）。
/// 置き場所: Tests/ExperimentalTests/Dijkstra.swift
///
///     dijkstra(count: n, from: 0, initial: 0, infinity: .max) { u, d, relax in
///       for (v, w) in graph[u] { relax(v, d + w) }
///     }
@available(*, deprecated, message: "dijkstra(count:from:initial:infinity:_:)")
func ダイクストラ法() -> Never {
  fatalError("Tests/ExperimentalTests/Dijkstra.swift")
}

/// クラスカル法。重みの昇順に辺を渡すと最小全域木の辺を accept に返す（鉄則 A67・B67）。
/// 置き場所: Tests/ExperimentalTests/Kruskal.swift
///
///     kruskal(count: n, edges: edges.sorted { $0.w < $1.w }, endpoints: { ($0.u, $0.v) }) { total += $0.w }
@available(*, deprecated, message: "kruskal(count:edges:endpoints:accept:)")
func クラスカル法() -> Never {
  fatalError("Tests/ExperimentalTests/Kruskal.swift")
}
