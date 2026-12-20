@testable import AtCoderLectures

// ビルドで呼び出し方と型制約を確認する。仮実装の間は実行しない。

// A67・B67。入力の辺を一度ずつ使い、比較の向きだけを変える。
private func spanningTrees(n: Int, input: [(Int, Int, Int)]) {
  let graph = WeightedEdgeList(vertexCount: n, edges: input)
  let minimum: Int? = graph.kruskal(by: <)
  let maximum: Int? = graph.kruskal(by: >)
  _ = (minimum, maximum)
}

// A64・B64。隣接先を列挙できれば、同じ呼び出しで距離と経路を取り出せる。
private func shortestPath(_ graph: some WeightedNeighborEnumeration<Int>) {
  let search = graph.dijkstra(from: 0)
  let distances: [Int?] = search.distances
  let path: [Int]? = search.path(to: graph.vertexCount - 1)
  _ = (distances, path)
}

private func inputs() {
  let list = WeightedAdjacencyList([[(1, 0)], [(2, 5)], []])
  let matrix = WeightedAdjacencyMatrix<Int>([[nil, 0, nil], [nil, nil, 5], [nil, nil, nil]])
  shortestPath(list)
  shortestPath(matrix)

  // 直接辺がない場合と、重み 0 の辺を区別する。
  assert(matrix.weight(from: 0, to: 2) == nil)
  assert(matrix.weight(from: 0, to: 1) == 0)
}
