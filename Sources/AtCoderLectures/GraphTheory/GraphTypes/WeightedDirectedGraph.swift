/// 重み付き有向グラフ。
public struct WeightedDirectedGraph<Representation: WeightedGraphRepresentation>
where Representation.Weight: Comparable & AdditiveArithmetic {
  public typealias Weight = Representation.Weight

  /// 入力で選んだ表現を保持する。
  public let representation: Representation
  private let adjacency: WeightedAdjacencyList<Weight>
  private let reverse: (Representation) -> Self

  /// 始点、終点、重みの組から作る。
  public init<W>(vertexCount: Int, edges: [(Int, Int, W)])
  where Representation == WeightedEdgeList<W> {
    self.init(from: WeightedEdgeList(vertexCount: vertexCount, edges: edges))
  }

  /// 出ていく辺の終点と重みを返す。
  public func successors(of vertex: Int) -> [(vertex: Int, weight: Weight)] {
    adjacency.rows[vertex].map { ($0.0, $0.1) }
  }

  /// 重みを保ってすべての辺の向きを反転する。
  public func reversed() -> Self { reverse(representation) }

  /// 辺がすべて非負のとき、始点からの最短距離と経路を求める。
  public func dijkstra(from start: Int) -> DijkstraResult<Weight> { adjacency.dijkstra(from: start) }

  /// 到達可能な負閉路があれば全体を nil、到達不能な頂点は各距離を nil とする。
  public func bellmanFord(from start: Int) -> [Weight?]? {
    var d = [Weight?](repeating: nil, count: representation.vertexCount)
    d[start] = .zero
    for _ in d.indices {
      var changed = false
      for u in d.indices {
        guard let a = d[u] else { continue }
        for (v, w) in adjacency.rows[u] where d[v] == nil || a + w < d[v]! {
          d[v] = a + w
          changed = true
        }
      }
      if !changed { return d }
    }
    return nil
  }

  /// 負閉路があれば全体を nil、到達不能な頂点対は各距離を nil とする。
  public func floydWarshall() -> [[Weight?]]? {
    let d = allDistances(adjacency.rows)
    return d.indices.contains { d[$0][$0]! < .zero } ? nil : d
  }
}

// MARK: - 表現からの構築

extension WeightedDirectedGraph {
  /// 有向辺として読む。
  public init<W>(from edges: WeightedEdgeList<W>) where Representation == WeightedEdgeList<W> {
    representation = edges
    adjacency = edges.adjacency(directed: true)
    reverse = { e in Self(vertexCount: e.vertexCount, edges: e.edges.map { ($1, $0, $2) }) }
  }

  /// 有向辺として読む。
  public init<W>(from list: WeightedAdjacencyList<W>) where Representation == WeightedAdjacencyList<W> {
    representation = list
    adjacency = list
    reverse = { Self(from: $0.transpose()) }
  }

  /// 有向辺として読む。
  public init<W>(from matrix: WeightedAdjacencyMatrix<W>)
  where Representation == WeightedAdjacencyMatrix<W> {
    representation = matrix
    adjacency = matrix.adjacency(directed: true)
    reverse = { m in
      var rows = m.weights
      for u in rows.indices { for v in rows.indices { rows[u][v] = m.weights[v][u] } }
      return Self(from: WeightedAdjacencyMatrix(rows))
    }
  }
}
