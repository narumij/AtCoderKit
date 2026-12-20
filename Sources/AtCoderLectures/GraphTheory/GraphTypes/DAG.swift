/// 有向非巡回グラフ。
public struct DAG {
  private let order: [Int]
  private let out, back: [[Int]]

  /// 既にトポロジカル順で番号を付けた隣接リストから作る。
  public init(topologicallyOrderedRows rows: [[Int]]) {
    var incoming = [[Int]](repeating: [], count: rows.count)
    for u in rows.indices {
      for v in rows[u] {
        precondition(u < v)
        incoming[v].append(u)
      }
    }
    out = rows
    back = incoming
    order = Array(rows.indices)
  }

  /// 始点と終点の組から作る。閉路があれば nil を返す。
  public init?(vertexCount: Int, edges: [(Int, Int)]) {
    self.init(DirectedGraph(vertexCount: vertexCount, edges: edges))
  }

  /// 閉路がないことを確認して作る。
  public init?<R>(_ graph: DirectedGraph<R>) {
    guard let order = graph.topologicalOrder() else { return nil }
    self.order = order
    out = (0..<graph.vertexCount).map(graph.successors(of:))
    back = (0..<graph.vertexCount).map(graph.predecessors(of:))
  }

  /// 入次数が 0 の頂点を返す。
  public var sources: [Int] { back.indices.filter { back[$0].isEmpty } }

  /// 出次数が 0 の頂点を返す。
  public var sinks: [Int] { out.indices.filter { out[$0].isEmpty } }

  /// 直前の頂点を辺ごとに返す。
  public func predecessors(of vertex: Int) -> [Int] { back[vertex] }

  /// 直後の頂点を辺ごとに返す。
  public func successors(of vertex: Int) -> [Int] { out[vertex] }

  /// 各辺の始点が終点より先に来る頂点列を一つ返す。
  public func topologicalOrder() -> [Int] { order }

}

// MARK: - 表現からの構築

extension DAG {
  /// 有向辺として読み、閉路があれば nil を返す。
  public init?(from edges: EdgeList) { self.init(DirectedGraph(from: edges)) }

  /// 有向辺として読み、閉路があれば nil を返す。
  public init?(from list: AdjacencyList) { self.init(DirectedGraph(from: list)) }

  /// 有向辺として読み、閉路があれば nil を返す。
  public init?(from matrix: AdjacencyMatrix) { self.init(DirectedGraph(from: matrix)) }
}

extension DAG: DAGProtocol, NeighborEnumeration {
  /// 孤立点を含む頂点数を返す。
  public var vertexCount: Int { out.count }

  /// 出辺の終点を辺ごとに返す。
  public func neighbors(of vertex: Int) -> [Int] { successors(of: vertex) }
}
