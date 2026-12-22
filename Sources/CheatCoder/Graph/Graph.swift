/// 隣接リスト。頂点 0..<count と辺の組から、頂点ごとの隣接頂点を作る。
/// 入力が 1 始まりなら、渡す前に 1 を引く。無向グラフなら directed: false で両向きに張る。
///
///     adjacencyList(count: 3, edges: [(0, 1), (1, 2)], directed: false)  // [[1], [0, 2], [1]]
public func adjacencyList(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  var graph = Array(repeating: [Int](), count: count)
  for (u, v) in edges {
    graph[u].append(v)
    if !directed { graph[v].append(u) }
  }
  return graph
}

/// 隣接リスト。使い方は `adjacencyList(count:edges:directed:)` を参照。
@available(*, deprecated, renamed: "adjacencyList(count:edges:directed:)")
public func 隣接リスト(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  adjacencyList(count: count, edges: edges, directed: directed)
}

/// Builds a zero-based adjacency list in input order. Undirected edges add both arcs.
public func adjacencyList<Weight>(
  count: Int, weightedEdges: some Sequence<(Int, Int, Weight)>, directed: Bool
) -> [[(to: Int, weight: Weight)]] {
  var graph = Array(repeating: [(to: Int, weight: Weight)](), count: count)
  for (u, v, weight) in weightedEdges {
    graph[u].append((v, weight))
    if !directed { graph[v].append((u, weight)) }
  }
  return graph
}

/// 頂点は0始まり。無向辺では逆向きにも同じ重みを付ける。多重辺も入力順に残す。
@available(*, deprecated, renamed: "adjacencyList(count:weightedEdges:directed:)")
public func 重み付き隣接リスト<W>(
  count: Int, weightedEdges: some Sequence<(Int, Int, W)>, directed: Bool
) -> [[(to: Int, weight: W)]] {
  adjacencyList(count: count, weightedEdges: weightedEdges, directed: directed)
}
