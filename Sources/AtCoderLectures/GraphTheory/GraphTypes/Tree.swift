/// 根を指定しない無向木。
public struct Tree {
  private let rows: [[Int]]

  /// 辺の組から作る。木でなければ nil を返す。
  public init?(vertexCount: Int, edges: [(Int, Int)]) {
    self.init(UndirectedGraph(vertexCount: vertexCount, edges: edges))
  }

  /// 連結でサイクルがないことを確認して作る。
  public init?<R>(_ graph: UndirectedGraph<R>) {
    guard graph.isTree else { return nil }
    rows = (0..<graph.vertexCount).map(graph.neighbors(of:))
  }

  /// 次数が 1 の頂点を返す。頂点が一つならその頂点を返す。
  public var leaves: [Int] { rows.indices.filter { rows[$0].count <= 1 } }

  /// 隣接する頂点を返す。
  public func neighbors(of vertex: Int) -> [Int] { rows[vertex] }

  /// 指定した頂点を根にする。
  public func rooted(at vertex: Int) -> RootedTree { RootedTree(root: vertex, adjacency: rows) }

}

// MARK: - 表現からの構築

extension Tree {
  /// 無向木でなければ nil を返す。
  public init?(from edges: EdgeList) { self.init(UndirectedGraph(from: edges)) }

  /// 無向木でなければ nil を返す。
  public init?(from list: AdjacencyList) { self.init(UndirectedGraph(from: list)) }

  /// 無向木でなければ nil を返す。
  public init?(from matrix: AdjacencyMatrix) { self.init(UndirectedGraph(from: matrix)) }

  /// 無向木でなければ nil を返す。
  public init?(from parents: ParentArray) {
    self.init(
      vertexCount: parents.vertexCount,
      edges: parents.parents.enumerated().compactMap { v, p in p.map { ($0, v) } })
  }
}

extension Tree: TreeProtocol, NeighborEnumeration {
  /// 木の頂点数を返す。
  public var vertexCount: Int { rows.count }
}
