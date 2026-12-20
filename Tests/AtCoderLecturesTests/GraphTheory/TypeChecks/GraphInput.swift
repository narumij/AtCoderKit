@testable import AtCoderLectures

// それぞれ独立した問題の呼び出し例。stdin は既定で頂点番号を 1 始まりから 0 始まりに変換する。
// 型検査では始点と終点を内部の頂点番号で受け取る。

// 鉄則 A63・B62。距離と経路を同じ探索結果から取り出す。
private func unweighted(_ n: Int, _ m: Int, start: Int, goal: Int) {
  let graph = UndirectedGraph<AdjacencyList>.stdin(n, m)
  let search = graph.bfs(from: start)
  let distances: [Int?] = search.distances
  let path: [Int]? = search.path(to: goal)
  _ = (distances, path)
}

// 鉄則 A64・B64。非負の重みを持つ辺を読み、最短距離と経路を求める。
private func weighted(_ n: Int, _ m: Int, start: Int, goal: Int) {
  let graph = WeightedGraph<WeightedAdjacencyList<Int>>.stdin(n, m)
  let search = graph.dijkstra(from: start)
  let distances: [Int?] = search.distances
  let path: [Int]? = search.path(to: goal)
  _ = (distances, path)
}

// 鉄則 A67・B67。グラフの操作と、辺リストを直接使う案を並べる。
private func spanningTrees(_ n: Int, _ m: Int) {
  let graph = WeightedGraph<WeightedEdgeList<Int>>.stdin(n, m)
  let minimum = graph.minimumSpanningTree()
  let maximum = graph.maximumSpanningTree()
  let weight: Int? = graph.representation.kruskal(by: <)
  _ = (minimum, maximum, weight)
}

// 有向グラフの循環をまとめ、縮約後の順序を求める。
private func dependencies(_ n: Int, _ m: Int) -> [Int] {
  let graph = DirectedGraph<AdjacencyList>.stdin(n, m)
  return graph.condensation().graph.topologicalOrder()
}

// 同じ二頂点を結ぶ辺の本数を、入力の向きに従って調べる。
private func multiplicity(_ n: Int, _ m: Int, u: Int, v: Int) -> Int {
  let graph = DirectedGraph<AdjacencyMatrix>.stdin(n, m)
  return graph.representation.multiplicity(from: u, to: v)
}

// 重みの型を変えても、距離表まで型が伝わる。
private func oneWay(_ n: Int, _ m: Int, start: Int) -> [Double?] {
  let graph = WeightedDirectedGraph<WeightedAdjacencyList<Double>>.stdin(n, m)
  return graph.dijkstra(from: start).distances
}
