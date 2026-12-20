/// 重み付き有向グラフ。
struct WeightedDirectedGraph<Weight: Comparable & AdditiveArithmetic> {
  /// 始点、終点、重みの組から作る。
  init(vertexCount: Int, edges: [(Int, Int, Weight)]) { fatalError() }

  /// 出ていく辺の終点と重みを返す。
  func successors(of vertex: Int) -> [(vertex: Int, weight: Weight)] { fatalError() }

  /// 重みを保ってすべての辺の向きを反転する。
  func reversed() -> Self { fatalError() }

  /// 辺がすべて非負のとき、始点からの最短距離と経路を求める。
  func dijkstra(from start: Int) -> DijkstraResult<Weight> { fatalError() }

  /// 到達可能な負閉路があれば全体を nil、到達不能な頂点は各距離を nil とする。
  func bellmanFord(from start: Int) -> [Weight?]? { fatalError() }

  /// 負閉路があれば全体を nil、到達不能な頂点対は各距離を nil とする。
  func floydWarshall() -> [[Weight?]]? { fatalError() }
}

// MARK: - 表現からの構築

extension WeightedDirectedGraph {
  /// 有向辺として読む。
  init(from edges: WeightedEdgeList<Weight>) { fatalError() }

  /// 有向辺として読む。
  init(from list: WeightedAdjacencyList<Weight>) { fatalError() }

  /// 有向辺として読む。
  init(from matrix: WeightedAdjacencyMatrix<Weight>) { fatalError() }
}
