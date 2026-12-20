/// 重み付き無向グラフ。辺番号は入力順。
struct WeightedGraph<Weight: Comparable & AdditiveArithmetic> {
  /// 両方向の移動に同じ重みを使うグラフを作る。
  init(vertexCount: Int, undirectedEdges: [(Int, Int, Weight)]) { fatalError() }

  /// 辺の重みがすべて非負のとき、始点からの最短距離を求める。
  func dijkstra(from start: Int) -> DijkstraResult<Weight> { fatalError() }
}

/// 重み付き無向グラフで使う操作。
extension WeightedGraph {
  /// 隣接先と重みを辺ごとに返す。
  func neighbors(of vertex: Int) -> [(vertex: Int, weight: Weight)] { fatalError() }

  /// 最小全域木の重みと入力辺番号を返す。非連結なら nil を返す。
  func minimumSpanningTree() -> (weight: Weight, edges: [Int])? { fatalError() }

  /// 最大全域木の重みと入力辺番号を返す。非連結なら nil を返す。
  func maximumSpanningTree() -> (weight: Weight, edges: [Int])? { fatalError() }

  /// 非負の辺で全頂点対の最短距離を求める。到達不能なら nil とする。
  func floydWarshall() -> [[Weight?]] { fatalError() }
}

// MARK: - 表現からの構築

extension WeightedGraph {
  /// 無向辺として読む。
  init(from edges: WeightedEdgeList<Weight>) { fatalError() }

  /// 無向辺として読む。
  init(from list: WeightedAdjacencyList<Weight>) { fatalError() }

  /// 無向辺として読む。
  init(from matrix: WeightedAdjacencyMatrix<Weight>) { fatalError() }
}
