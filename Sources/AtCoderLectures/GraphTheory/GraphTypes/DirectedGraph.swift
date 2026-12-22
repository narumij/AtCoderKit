// (astra) §3・5・9 有向グラフ
public struct DirectedGraph<Representation: GraphRepresentation> {
  private let incoming: [[Int]]
  private let outgoing: [[Int]]
  private let count: Int
  private init(_ rep: Representation, rows: [[Int]]) {
    representation = rep
    outgoing = rows
    var back = [[Int]](repeating: [], count: rows.count)
    for v in rows.indices { for u in rows[v] { back[u].append(v) } }
    incoming = back
    count = rows.reduce(0) { $0 + $1.count }
  }

  /// 入力で選んだ表現を保持する。
  public let representation: Representation

  /// 各辺を始点と終点の順に読み取り、多重辺とループを残す。
  public init(vertexCount: Int, edges: [(Int, Int)])
  where Representation == EdgeList {
    self.init(from: EdgeList(vertexCount: vertexCount, edges: edges))
  }

  /// 有向サイクルがないかを返す。
  public var isDAG: Bool { topologicalOrder() != nil }

  /// すべての頂点の出次数が 1 かを返す。
  public var isFunctional: Bool { outgoing.allSatisfy { $0.count == 1 } }

  /// 指定した頂点に入る辺の数を返す。
  public func inDegree(of vertex: Int) -> Int { incoming[vertex].count }

  /// 指定した頂点から出る辺の数を返す。
  public func outDegree(of vertex: Int) -> Int { outgoing[vertex].count }

  /// 入ってくる辺の始点を辺ごとに入力順で返す。
  public func predecessors(of vertex: Int) -> [Int] { incoming[vertex] }

  /// 出ていく辺の終点を辺ごとに入力順で返す。
  public func successors(of vertex: Int) -> [Int] { outgoing[vertex] }

  /// 各辺の始点が終点より前に来る頂点列を一つ返す。閉路があれば nil を返す。
  public func topologicalOrder() -> [Int]? { orderedVertices(self, lex: false) }
}

/// 有向辺をたどる探索と強連結成分の利用。
extension DirectedGraph {
  /// 孤立点を含む頂点数を返す。
  public var vertexCount: Int { representation.vertexCount }

  /// 有向辺の総数を返す。
  public var edgeCount: Int { count }

  /// 有向サイクルがなければ DAG として返す。
  public func asDAG() -> DAG? { DAG(self) }

  /// 各頂点の出次数が 1 なら遷移先配列のグラフとして返す。
  public func asFunctionalGraph() -> FunctionalGraph? { FunctionalGraph(from: AdjacencyList(outgoing)) }
}

// MARK: - 表現からの構築

extension DirectedGraph {
  /// 有向辺として読む。
  public init(from edges: EdgeList) where Representation == EdgeList {
    self.init(input: edges) { edges, _ in edges }
  }

  public init(input edges: EdgeList, make: (EdgeList, AdjacencyList) -> Representation) {
    let list = edges.adjacency(directed: true)
    representation = make(edges, list)
    outgoing = list.rows
    var back = [[Int]](repeating: [], count: edges.vertexCount)
    for (u, v) in edges.edges { back[v].append(u) }
    incoming = back
    count = edges.edgeCount
  }

  /// 有向辺として読む。
  public init(from list: AdjacencyList) where Representation == AdjacencyList {
    self.init(list, rows: list.rows)
  }

  /// 有向辺として読む。
  public init(from matrix: AdjacencyMatrix) where Representation == AdjacencyMatrix {
    self.init(matrix, rows: matrix.adjacency(directed: true).rows)
  }

  /// 有向辺として読む。
  public init(from next: SuccessorArray) where Representation == SuccessorArray {
    self.init(next, rows: (0..<next.vertexCount).map { [next.successor(of: $0)] })
  }
}

extension DirectedGraph: DirectedGraphProtocol, NeighborEnumeration {
  /// 出辺の終点を辺ごとに返す。
  public func neighbors(of vertex: Int) -> [Int] { successors(of: vertex) }
}

extension DirectedGraph {
  private init(reversing graph: Self, representation: Representation) {
    self.representation = representation
    outgoing = graph.incoming
    incoming = graph.outgoing
    count = graph.count
  }
}

extension DirectedGraph where Representation == EdgeList {
  public func reversed() -> Self {
    let reversed = EdgeList(vertexCount: vertexCount, edges: representation.edges.map { ($1, $0) })
    return Self(reversing: self, representation: reversed)
  }
}
extension DirectedGraph where Representation == AdjacencyList {
  public func reversed() -> Self { Self(reversing: self, representation: AdjacencyList(incoming)) }
}
extension DirectedGraph where Representation == AdjacencyMatrix {
  public func reversed() -> Self {
    let rows = representation.counts
    let transpose = rows.indices.map { u in rows.map { $0[u] } }
    return Self(reversing: self, representation: AdjacencyMatrix(counts: transpose))
  }
}
extension DirectedGraph where Representation == SuccessorArray {
  /// 反転後は出次数が1とは限らない。
  public func reversed() -> DirectedGraph<EdgeList> {
    DirectedGraph<EdgeList>(from: AdjacencyList(incoming).directedEdges())
  }
}
