/// 異なる二頂点の各組に一方向だけ辺があるトーナメント。
public struct Tournament {
  private let out: [Set<Int>]

  /// 勝者から敗者への辺を指定する。過不足や重複があれば nil を返す。
  public init?(vertexCount: Int, edges: [(Int, Int)]) {
    guard vertexCount >= 0, edges.count == vertexCount * (vertexCount - 1) / 2 else { return nil }
    var rows = Array(repeating: Set<Int>(), count: vertexCount)
    for (u, v) in edges {
      guard rows.indices.contains(u), rows.indices.contains(v), u != v, !rows[v].contains(u),
        rows[u].insert(v).inserted
      else { return nil }
    }
    out = rows
  }

  /// 頂点 u から v への辺があるかを返す。
  public func beats(_ u: Int, _ v: Int) -> Bool { out[u].contains(v) }

  /// 指定した頂点の勝数を返す。
  public func wins(of vertex: Int) -> Int { out[vertex].count }

  /// すべての頂点を一度ずつ通る有向パスを一本返す。
  public func hamiltonianPath() -> [Int] {
    var path = [Int]()
    for v in out.indices {
      let i = path.firstIndex { beats(v, $0) } ?? path.endIndex
      path.insert(v, at: i)
    }
    return path
  }
}

// MARK: - 表現からの構築

extension Tournament {
  /// ループがある場合や、異なる二頂点の間の辺がちょうど一本でない場合は nil を返す。
  public init?(from edges: EdgeList) { self.init(vertexCount: edges.vertexCount, edges: edges.edges) }

  /// ループがある場合や、異なる二頂点の間の辺がちょうど一本でない場合は nil を返す。
  public init?(from matrix: AdjacencyMatrix) {
    self.init(from: matrix.adjacency(directed: true).directedEdges())
  }
}
