/// 重み付き無向グラフ。辺リストでは入力順に辺番号を付ける。
public struct WeightedGraph<Representation: WeightedGraphRepresentation>
where Representation.Weight: Comparable & AdditiveArithmetic {
  public typealias Weight = Representation.Weight

  /// 入力で選んだ表現を保持する。
  public let representation: Representation
  private let adjacency: WeightedAdjacencyList<Weight>
  private let pairs: [(Int, Int, Weight)]

  /// 両方向の移動に同じ重みを使うグラフを作る。
  public init<W>(vertexCount: Int, undirectedEdges: [(Int, Int, W)])
  where Representation == WeightedEdgeList<W> {
    self.init(from: WeightedEdgeList(vertexCount: vertexCount, edges: undirectedEdges))
  }

  /// 辺の重みがすべて非負のとき、始点からの最短距離を求める。
  public func dijkstra(from start: Int) -> DijkstraResult<Weight> { adjacency.dijkstra(from: start) }
}

/// 重み付き無向グラフで使う操作。
extension WeightedGraph {
  /// 隣接先と重みを辺ごとに返す。
  public func neighbors(of vertex: Int) -> [(vertex: Int, weight: Weight)] {
    adjacency.rows[vertex].map { ($0.0, $0.1) }
  }

  /// 最小全域木の重みと辺番号を返す。非連結なら nil を返す。
  public func minimumSpanningTree() -> (weight: Weight, edges: [Int])? {
    spanningTree(representation.vertexCount, pairs, <)
  }

  /// 最大全域木の重みと辺番号を返す。非連結なら nil を返す。
  public func maximumSpanningTree() -> (weight: Weight, edges: [Int])? {
    spanningTree(representation.vertexCount, pairs, >)
  }

  /// 非負の辺で全頂点対の最短距離を求める。到達不能なら nil とする。
  public func floydWarshall() -> [[Weight?]] { allDistances(adjacency.rows) }
}

// MARK: - 表現からの構築

extension WeightedGraph {
  /// 無向辺として読む。
  public init<W>(from edges: WeightedEdgeList<W>) where Representation == WeightedEdgeList<W> {
    representation = edges
    adjacency = edges.adjacency(directed: false)
    pairs = edges.edges
  }

  /// 入力順の辺番号を維持し、隣接リストからの再採番を避ける。
  public init<W>(input edges: WeightedEdgeList<W>) where Representation == WeightedAdjacencyList<W> {
    let list = edges.adjacency(directed: false)
    representation = list
    adjacency = list
    pairs = edges.edges
  }

  /// 無向辺として読む。
  public init<W>(from list: WeightedAdjacencyList<W>) where Representation == WeightedAdjacencyList<W> {
    representation = list
    adjacency = list
    pairs = list.undirectedEdges
  }

  /// 無向辺として読む。
  public init<W>(from matrix: WeightedAdjacencyMatrix<W>)
  where Representation == WeightedAdjacencyMatrix<W> {
    representation = matrix
    adjacency = matrix.adjacency(directed: false)
    pairs = adjacency.undirectedEdges
  }
}
