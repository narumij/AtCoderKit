/// 根を指定しない無向木。
struct Tree {
  /// 辺の組から作る。木でなければ nil を返す。
  init?(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 連結でサイクルがないことを確認して作る。
  init?(_ graph: UndirectedGraph) { fatalError() }

  /// 次数が 1 の頂点を返す。頂点が一つならその頂点を返す。
  var leaves: [Int] { fatalError() }

  /// 隣接する頂点を返す。
  func neighbors(of vertex: Int) -> [Int] { fatalError() }

  /// 指定した頂点を根にする。
  func rooted(at vertex: Int) -> RootedTree { fatalError() }

  /// 二頂点を結ぶ唯一のパスを頂点列で返す。
  func path(from start: Int, to goal: Int) -> [Int] { fatalError() }

  /// 最も長いパスを頂点列で一本返す。
  func diameter() -> [Int] { fatalError() }

  /// 他の頂点までの最大距離が最小になる頂点を返す。
  func centers() -> [Int] { fatalError() }

  /// 取り除いた後の各成分の大きさが元の頂点数の半分以下になる頂点を返す。
  func centroids() -> [Int] { fatalError() }
}

// MARK: - 表現からの構築

extension Tree {
  /// 無向木でなければ nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// 無向木でなければ nil を返す。
  init?(from list: AdjacencyList) { fatalError() }

  /// 無向木でなければ nil を返す。
  init?(from matrix: AdjacencyMatrix) { fatalError() }

  /// 無向木でなければ nil を返す。
  init?(from parents: ParentArray) { fatalError() }
}
