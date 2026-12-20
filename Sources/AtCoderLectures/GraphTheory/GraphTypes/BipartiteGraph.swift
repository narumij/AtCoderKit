import AtCoder

/// 二部グラフ。左右の頂点番号はそれぞれ 0 から始める。
public struct BipartiteGraph {
  private let lhs, rhs: [Int]
  private let fromLeft, fromRight: [[Int]]
  private init(lhs: [Int], rhs: [Int], edges: [(Int, Int)]) {
    self.lhs = lhs
    self.rhs = rhs
    var a = [[Int]](repeating: [], count: lhs.count)
    var b = [[Int]](repeating: [], count: rhs.count)
    for (u, v) in edges {
      a[u].append(v)
      b[v].append(u)
    }
    fromLeft = a
    fromRight = b
  }
  private func solve() -> (matching: [(Int, Int)], cover: ([Int], [Int])) {
    let offset = lhs.count
    let s = offset + rhs.count
    let t = s + 1
    var network = MFGraph<Int>(count: t + 1)
    for u in lhs.indices {
      _ = network.add_edge(s, u, 1)
      for v in fromLeft[u] { _ = network.add_edge(u, offset + v, 1) }
    }
    for v in rhs.indices { _ = network.add_edge(offset + v, t, 1) }
    _ = network.flow(s, t)
    let reach = network.min_cut(s)
    let matching = network.edges().filter { $0.from < offset && $0.to < t && $0.flow == 1 }.map {
      ($0.from, $0.to - offset)
    }
    return (
      matching, (lhs.indices.filter { !reach[$0] }, rhs.indices.filter { reach[offset + $0] })
    )
  }

  /// 左右の頂点数と、左から右への組で作る。
  public init(left: Int, right: Int, edges: [(Int, Int)]) {
    self.init(lhs: Array(0..<left), rhs: Array(0..<right), edges: edges)
  }

  /// 各成分を二色に塗り分ける。奇サイクルがあれば nil を返す。
  public init?<R>(_ graph: UndirectedGraph<R>) {
    guard let (l, r) = graph.bipartition() else { return nil }
    let ids = Dictionary(uniqueKeysWithValues: r.enumerated().map { ($1, $0) })
    self.init(
      lhs: l, rhs: r,
      edges: l.enumerated().flatMap { i, u in graph.neighbors(of: u).map { (i, ids[$0]!) } })
  }

  /// 左の番号に対応する元の頂点番号を返す。直接構築した場合は左の番号を使う。
  public var leftVertices: [Int] { lhs }

  /// 右の番号に対応する元の頂点番号を返す。直接構築した場合は右の番号を使う。
  public var rightVertices: [Int] { rhs }

  /// 左の頂点に隣接する右の頂点を返す。
  public func neighbors(ofLeft vertex: Int) -> [Int] { fromLeft[vertex] }

  /// 右の頂点に隣接する左の頂点を返す。
  public func neighbors(ofRight vertex: Int) -> [Int] { fromRight[vertex] }

  // MARK: - マッチングと被覆

  /// 端点を共有しない組を最大個数選ぶ。
  public func maximumMatching() -> [(left: Int, right: Int)] { solve().matching }

  /// すべての辺を覆う最小個数の頂点を左右に分けて返す。
  public func minimumVertexCover() -> (left: [Int], right: [Int]) { solve().cover }

  /// 互いに隣接しない最大個数の頂点を左右に分けて返す。
  public func maximumIndependentSet() -> (left: [Int], right: [Int]) {
    let (l, r) = minimumVertexCover()
    let a = Set(l)
    let b = Set(r)
    return (lhs.indices.filter { !a.contains($0) }, rhs.indices.filter { !b.contains($0) })
  }
}

// MARK: - 表現からの構築

extension BipartiteGraph {
  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  public init?(from edges: EdgeList) { self.init(UndirectedGraph(from: edges)) }

  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  public init?(from list: AdjacencyList) { self.init(UndirectedGraph(from: list)) }

  /// 無向辺として読み、二色に塗り分けられなければ nil を返す。
  public init?(from matrix: AdjacencyMatrix) { self.init(UndirectedGraph(from: matrix)) }
}
