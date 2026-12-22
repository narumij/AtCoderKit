extension EdgeList {
  public func adjacency(directed: Bool) -> AdjacencyList {
    var rows = [[Int]](repeating: [], count: vertexCount)
    for (a, b) in edges {
      rows[a].append(b)
      if !directed { rows[b].append(a) }
    }
    return AdjacencyList(rows)
  }
  public func matrix(directed: Bool) -> AdjacencyMatrix {
    var rows = Array(repeating: Array(repeating: 0, count: vertexCount), count: vertexCount)
    for (a, b) in edges {
      rows[a][b] += 1
      if !directed && a != b { rows[b][a] += 1 }
    }
    return AdjacencyMatrix(counts: rows)
  }
}

extension AdjacencyList {
  public func directedEdges() -> EdgeList {
    EdgeList(vertexCount: vertexCount, edges: rows.indices.flatMap { v in rows[v].map { (v, $0) } })
  }
  // (astra) 両端から見た同一の辺に共通の番号を振り、行内の順序を保つ。
  func undirectedIndex() -> (edges: [(Int, Int)], incident: [[Int]]) {
    var edges: [(Int, Int)] = []
    var incident = [[Int]](repeating: [], count: vertexCount)
    var pending = [[Int: [Int]]](repeating: [:], count: vertexCount)
    for u in rows.indices {
      var loop = false
      var used: [Int: Int] = [:]
      for v in rows[u] {
        if v < u {
          let i = used[v, default: 0]
          incident[u].append(pending[u][v]![i])
          used[v] = i + 1
        } else {
          if u == v {
            loop.toggle()
            if !loop { continue }
          } else {
            pending[v][u, default: []].append(edges.count)
          }
          incident[u].append(edges.count)
          edges.append((u, v))
        }
      }
      precondition(
        !loop && pending[u].allSatisfy { used[$0.key] == $0.value.count }, "Asymmetric adjacency")
    }
    return (edges, incident)
  }
}
extension AdjacencyMatrix {
  public func adjacency(directed: Bool) -> AdjacencyList {
    AdjacencyList(
      counts.indices.map { v in
        counts[v].enumerated().flatMap { u, n in
          repeatElement(u, count: !directed && v == u ? 2 * n : n)
        }
      })
  }
}

/// 辺の入力順を維持したまま、指定の表現でグラフを組み立てる。
public protocol EdgePairInput: GraphRepresentation {
  static func undirected(_ edges: EdgeList) -> UndirectedGraph<Self>
  static func directed(_ edges: EdgeList) -> DirectedGraph<Self>
}
extension EdgeList: EdgePairInput {
  public static func undirected(_ edges: EdgeList) -> UndirectedGraph<Self> { .init(from: edges) }
  public static func directed(_ edges: EdgeList) -> DirectedGraph<Self> { .init(from: edges) }
}
extension AdjacencyList: EdgePairInput {
  public static func undirected(_ edges: EdgeList) -> UndirectedGraph<Self> {
    .init(input: edges) { _, list in list }
  }
  public static func directed(_ edges: EdgeList) -> DirectedGraph<Self> {
    .init(input: edges) { _, list in list }
  }
}
extension AdjacencyMatrix: EdgePairInput {
  public static func undirected(_ edges: EdgeList) -> UndirectedGraph<Self> {
    .init(input: edges) { edges, _ in edges.matrix(directed: false) }
  }
  public static func directed(_ edges: EdgeList) -> DirectedGraph<Self> {
    .init(input: edges) { edges, _ in edges.matrix(directed: true) }
  }
}
