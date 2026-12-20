/// 重み付き無向グラフ。辺リストでは入力順に辺番号を付ける。
struct WeightedGraph<Representation: WeightedGraphRepresentation>
where Representation.Weight: Comparable & AdditiveArithmetic {
  typealias Weight = Representation.Weight

  /// 入力で選んだ表現を保持する。
  let representation: Representation

  /// 両方向の移動に同じ重みを使うグラフを作る。
  init<W>(vertexCount: Int, undirectedEdges: [(Int, Int, W)])
  where Representation == WeightedEdgeList<W> {
    fatalError()
  }

  /// 辺の重みがすべて非負のとき、始点からの最短距離を求める。
  func dijkstra(from start: Int) -> DijkstraResult<Weight> { fatalError() }
}

/// 重み付き無向グラフで使う操作。
extension WeightedGraph {
  /// 隣接先と重みを辺ごとに返す。
  func neighbors(of vertex: Int) -> [(vertex: Int, weight: Weight)] { fatalError() }

  /// 最小全域木の重みと辺番号を返す。非連結なら nil を返す。
  func minimumSpanningTree() -> (weight: Weight, edges: [Int])? { fatalError() }

  /// 最大全域木の重みと辺番号を返す。非連結なら nil を返す。
  func maximumSpanningTree() -> (weight: Weight, edges: [Int])? { fatalError() }

  /// 非負の辺で全頂点対の最短距離を求める。到達不能なら nil とする。
  func floydWarshall() -> [[Weight?]] { fatalError() }
}

// MARK: - 表現からの構築

extension WeightedGraph {
  /// 無向辺として読む。
  init<W>(from edges: WeightedEdgeList<W>) where Representation == WeightedEdgeList<W> {
    representation = edges
  }

  /// 無向辺として読む。
  init<W>(from list: WeightedAdjacencyList<W>) where Representation == WeightedAdjacencyList<W> {
    representation = list
  }

  /// 無向辺として読む。
  init<W>(from matrix: WeightedAdjacencyMatrix<W>) where Representation == WeightedAdjacencyMatrix<W> {
    representation = matrix
  }
}
