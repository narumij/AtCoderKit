/// 根を指定しない無向木。
struct Tree {
  private let rows: [[Int]]

  /// 辺の組から作る。木でなければ nil を返す。
  init?(vertexCount: Int, edges: [(Int, Int)]) {
    self.init(UndirectedGraph(vertexCount: vertexCount, edges: edges))
  }

  /// 連結でサイクルがないことを確認して作る。
  init?<R>(_ graph: UndirectedGraph<R>) {
    guard graph.isTree else { return nil }
    rows = (0..<graph.vertexCount).map(graph.neighbors(of:))
  }

  /// 次数が 1 の頂点を返す。頂点が一つならその頂点を返す。
  var leaves: [Int] { rows.indices.filter { rows[$0].count <= 1 } }

  /// 隣接する頂点を返す。
  func neighbors(of vertex: Int) -> [Int] { rows[vertex] }

  /// 指定した頂点を根にする。
  func rooted(at vertex: Int) -> RootedTree { RootedTree(root: vertex, adjacency: rows) }

}

// MARK: - 表現からの構築

extension Tree {
  /// 無向木でなければ nil を返す。
  init?(from edges: EdgeList) { self.init(UndirectedGraph(from: edges)) }

  /// 無向木でなければ nil を返す。
  init?(from list: AdjacencyList) { self.init(UndirectedGraph(from: list)) }

  /// 無向木でなければ nil を返す。
  init?(from matrix: AdjacencyMatrix) { self.init(UndirectedGraph(from: matrix)) }

  /// 無向木でなければ nil を返す。
  init?(from parents: ParentArray) {
    self.init(
      vertexCount: parents.vertexCount,
      edges: parents.parents.enumerated().compactMap { v, p in p.map { ($0, v) } })
  }
}

extension Tree: TreeProtocol, NeighborEnumeration {
  /// 木の頂点数を返す。
  var vertexCount: Int { rows.count }
}
