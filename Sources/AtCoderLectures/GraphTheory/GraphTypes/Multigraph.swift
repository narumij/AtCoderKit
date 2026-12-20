/// 無向多重グラフ。辺番号は入力順で、ループも一本の辺とする。
public struct Multigraph {
  private let graph: UndirectedGraph<EdgeList>

  /// 同じ二頂点を結ぶ辺を区別して作る。
  public init(vertexCount: Int, edges: [(Int, Int)]) {
    self.init(from: EdgeList(vertexCount: vertexCount, edges: edges))
  }

  /// 二頂点を結ぶ辺数を返す。同じ頂点ならループの本数を返す。
  public func multiplicity(between u: Int, and v: Int) -> Int { edges(between: u, and: v).count }

  /// 二頂点を結ぶ辺番号をすべて返す。
  public func edges(between u: Int, and v: Int) -> [Int] { graph.edges(between: u, and: v) }

  /// ループを二度数えた次数を返す。
  public func degree(of vertex: Int) -> Int { graph.degree(of: vertex) }

  /// 一本取り除くと連結成分が増える辺の番号を返す。
  public func bridges() -> [Int] { graph.bridges() }

  /// 始点から全辺を一度ずつ通る辺番号列を返す。存在しなければ nil を返す。
  public func eulerTrail(from start: Int) -> [Int]? {
    let odds = (0..<vertexCount).filter { graph.degree(of: $0) % 2 == 1 }
    guard (0..<vertexCount).contains(start),
      odds.isEmpty || (odds.count == 2 && odds.contains(start))
    else { return nil }
    var used = Array(repeating: false, count: graph.edgeCount)
    var next = Array(repeating: 0, count: vertexCount)
    var stack = [(start, -1)]
    var trail = [Int]()
    while let (v, edge) = stack.last {
      let ids = graph.incidentEdges(of: v)
      if next[v] == ids.count {
        stack.removeLast()
        if edge >= 0 { trail.append(edge) }
        continue
      }
      let e = ids[next[v]]
      next[v] += 1
      if !used[e] {
        used[e] = true
        stack.append((graph.other(e, from: v)!, e))
      }
    }
    return trail.count == graph.edgeCount ? Array(trail.reversed()) : nil
  }

  /// ループを除き、同じ端点の辺を一本にまとめる。
  public func simplified() -> UndirectedGraph<EdgeList> {
    var seen = Set<SIMD2<Int>>()
    return UndirectedGraph(
      vertexCount: vertexCount,
      edges: graph.representation.edges.filter { u, v in
        u != v && seen.insert(SIMD2(min(u, v), max(u, v))).inserted
      })
  }
}

// MARK: - 表現からの構築

extension Multigraph {
  /// 無向辺として読む。
  public init(from edges: EdgeList) { graph = UndirectedGraph(from: edges) }

  /// 無向辺として読む。
  public init(from list: AdjacencyList) {
    self.init(vertexCount: list.vertexCount, edges: list.undirectedIndex().edges)
  }

  /// 無向辺として読む。
  public init(from matrix: AdjacencyMatrix) { self.init(from: matrix.adjacency(directed: false)) }
}

extension Multigraph: UndirectedGraphProtocol {
  /// 孤立点を含む頂点数を返す。
  public var vertexCount: Int { graph.vertexCount }
}
