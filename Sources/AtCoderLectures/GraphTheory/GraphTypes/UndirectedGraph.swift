import AlgorithmsExtra

// https://info.atcoder.jp/entry/algorithm_lectures/graph_terms
// §3–7 無向グラフ。頂点は 0..<vertexCount、辺リストでは入力配列の添字が辺番号。
public struct UndirectedGraph<Representation: GraphRepresentation> {
  private let pairs: [(Int, Int)]
  private let incident: [[Int]]
  private let rows: [[Int]]
  private let rebuild: (EdgeList) -> Self
  public func other(_ edge: Int, from u: Int) -> Int? {
    let (a, b) = pairs[edge]
    return u == a ? b : (u == b ? a : nil)
  }
  private init(_ rep: Representation, _ list: AdjacencyList, rebuild: @escaping (EdgeList) -> Self)
  {
    representation = rep
    rows = list.rows
    (pairs, incident) = list.undirectedIndex()
    self.rebuild = rebuild
  }

  /// 入力で選んだ表現を保持する。
  public let representation: Representation

  /// 孤立点、多重辺、ループを残して無向グラフを作る。
  public init(vertexCount: Int, edges: [(Int, Int)])
  where Representation == EdgeList {
    self.init(from: EdgeList(vertexCount: vertexCount, edges: edges))
  }

  // MARK: - 3. 頂点と辺

  /// 孤立点を含む頂点数を返す。
  public var vertexCount: Int { representation.vertexCount }

  /// 同じ端点を持つ辺も別々に数えた辺数を返す。
  public var edgeCount: Int { pairs.count }

  /// ループも多重辺もないかを返す。
  public var isSimple: Bool {
    var seen = Set<SIMD2<Int>>()
    return pairs.allSatisfy { u, v in u != v && seen.insert(SIMD2(min(u, v), max(u, v))).inserted }
  }

  /// 指定した辺の両端を入力順に返す。
  public func endpoints(of edge: Int) -> (Int, Int) { pairs[edge] }

  /// 頂点に接続する辺番号を入力順に返す。ループは一度だけ返す。
  public func incidentEdges(of vertex: Int) -> [Int] { incident[vertex] }

  /// 二頂点を結ぶ辺番号をすべて返す。
  public func edges(between u: Int, and v: Int) -> [Int] { incident[u].filter { other($0, from: u) == v } }

  /// 隣接先を入力順に返す。多重辺は辺ごとに、ループは二度数える。
  public func neighbors(of vertex: Int) -> [Int] { rows[vertex] }

  /// 指定した頂点の次数を返す。ループは二度数える。
  public func degree(of vertex: Int) -> Int { rows[vertex].count }

  /// 指定した頂点を配列順に 0 から振り直し、両端が残る辺を入力順に残す。
  public func inducedSubgraph(on distinctVertices: [Int]) -> Self {
    let ids = Dictionary(uniqueKeysWithValues: distinctVertices.enumerated().map { ($1, $0) })
    return rebuild(
      EdgeList(
        vertexCount: ids.count,
        edges: pairs.compactMap { u, v in
          guard let a = ids[u], let b = ids[v] else { return nil }
          return (a, b)
        }))
  }

  // MARK: - 4. ウォーク

  /// 始点から指定順に辺をたどれるなら、始点を含む頂点列を返す。
  public func walk(from start: Int, edges: [Int]) -> [Int]? {
    guard (0..<vertexCount).contains(start) else { return nil }
    let path = edges.compactTransduce(start) { v, e -> Int? in
      guard pairs.indices.contains(e), let next = other(e, from: v) else { return nil }
      v = next
      return next
    }
    return path.map { [start] + $0.outputs }
  }

  /// 同じ頂点を二度通らずに指定順に辺をたどれるかを返す。
  public func isPath(from start: Int, edges: [Int]) -> Bool {
    guard let p = walk(from: start, edges: edges) else { return false }
    return Set(p).count == p.count
  }

  /// 一辺以上を通り、辺と始終点以外の頂点を重複せずに始点へ戻るかを返す。
  public func isCycle(from start: Int, edges: [Int]) -> Bool {
    guard !edges.isEmpty, Set(edges).count == edges.count, let p = walk(from: start, edges: edges)
    else { return false }
    return p.last == start && Set(p.dropLast()).count == edges.count
  }

  // MARK: - 5. 連結性

  /// 一本だけ取り除くと連結成分が増える辺の番号を返す。
  public func bridges() -> [Int] { lowlink().bridges }

  /// 一つだけ取り除くと連結成分が増える頂点を返す。
  public func articulationPoints() -> [Int] { lowlink().cuts }

  // MARK: - 6. 無向グラフの種類

  /// 連結でサイクルがないかを返す。
  public var isTree: Bool { vertexCount > 0 && edgeCount == vertexCount - 1 && isConnected }

  /// どの連結成分にもサイクルがないかを返す。
  public var isForest: Bool { edgeCount == vertexCount - connectedComponents().count }

  // MARK: - 7. 頂点集合と辺集合

  /// 選んだ頂点を両端とする辺がループも含めて一本もないかを返す。
  public func isIndependentSet(_ vertices: Set<Int>) -> Bool {
    !pairs.contains { vertices.contains($0.0) && vertices.contains($0.1) }
  }

  /// 選んだ異なる二頂点がどの組でも隣接しているかを返す。
  public func isClique(_ vertices: Set<Int>) -> Bool {
    vertices.allSatisfy { v in vertices.subtracting([v]).isSubset(of: Set(rows[v])) }
  }

  /// すべての辺の少なくとも一端が選んだ頂点に含まれるかを返す。
  public func isVertexCover(_ vertices: Set<Int>) -> Bool {
    pairs.allSatisfy { vertices.contains($0.0) || vertices.contains($0.1) }
  }

  /// 選んだ辺がループを含まず、互いに端点を共有しないかを返す。
  public func isMatching(edges: Set<Int>) -> Bool {
    var used = Set<Int>()
    return edges.allSatisfy { e in
      pairs.indices.contains(e) && used.insert(pairs[e].0).inserted
        && used.insert(pairs[e].1).inserted
    }
  }
}

/// 隣接リストを取り出さずに使う探索と分類。
extension UndirectedGraph {
  /// 深さ優先でパスを一本探す。到達不能なら nil を返す。
  public func dfsPath(from start: Int, to goal: Int) -> [Int]? { depthFirstPath(rows, start, goal) }

  /// 二組に分けられれば左右別の番号で扱う二部グラフを返す。
  public func asBipartiteGraph() -> BipartiteGraph? { BipartiteGraph(self) }

  /// 木なら根を指定しない木として返す。
  public func asTree() -> Tree? { Tree(self) }

  /// 単純グラフで、異なる二頂点間の辺の有無を反転する。
  public func complement() -> UndirectedGraph {
    var e: [(Int, Int)] = []
    for u in rows.indices {
      let skip = Set(rows[u])
      for v in (u + 1)..<vertexCount where !skip.contains(v) { e.append((u, v)) }
    }
    return rebuild(EdgeList(vertexCount: vertexCount, edges: e))
  }
}

// MARK: - 表現からの構築

extension UndirectedGraph {
  /// 無向辺として読む。
  public init(from edges: EdgeList) where Representation == EdgeList {
    self.init(input: edges) { edges, _ in edges }
  }

  public init(input edges: EdgeList, make: @escaping (EdgeList, AdjacencyList) -> Representation) {
    let list = edges.adjacency(directed: false)
    representation = make(edges, list)
    pairs = edges.edges
    var ids = [[Int]](repeating: [], count: edges.vertexCount)
    for (i, (a, b)) in pairs.enumerated() {
      ids[a].append(i)
      if a != b { ids[b].append(i) }
    }
    incident = ids
    rows = list.rows
    rebuild = { Self(input: $0, make: make) }
  }

  /// 無向辺として読む。
  public init(from list: AdjacencyList) where Representation == AdjacencyList {
    self.init(list, list) { AdjacencyList.undirected($0) }
  }

  /// 無向辺として読む。
  public init(from matrix: AdjacencyMatrix) where Representation == AdjacencyMatrix {
    self.init(matrix, matrix.adjacency(directed: false)) {
      AdjacencyMatrix.undirected($0)
    }
  }
}

extension UndirectedGraph: UndirectedGraphProtocol, NeighborEnumeration {}
