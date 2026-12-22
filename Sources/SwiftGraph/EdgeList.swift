// (astra) 有向・無向グラフに対応する。無向辺は一辺につき一組だけ渡す。
// (astra) 辺を (始点, 終点) の組で並べる。頂点番号は 0 始まり。

// MARK: - 重みなしグラフの隣接リスト変換

extension Array where Element == (Int, Int) {
  /// 孤立点を含む頂点数を指定して、入力順に隣接リストを作る。時間 O(V + E)。
  public func adjacencyList(vertexCount: Int, directed: Bool) -> [[Int]] {
    var graph = [[Int]](repeating: [], count: vertexCount)
    for (u, v) in self {
      graph[u].append(v)
      if !directed { graph[v].append(u) }
    }
    return graph
  }
}

// MARK: - 重み付きグラフの隣接リスト変換

extension Array {
  /// (始点, 終点, 重み) の列から重み付き隣接リストを作る。時間 O(V + E)。
  public func adjacencyList<Weight>(vertexCount: Int, directed: Bool) -> [[(Int, Weight)]]
  where Element == (Int, Int, Weight) {
    var graph = [[(Int, Weight)]](repeating: [], count: vertexCount)
    for (u, v, weight) in self {
      graph[u].append((v, weight))
      if !directed { graph[v].append((u, weight)) }
    }
    return graph
  }
}

// MARK: - 無向グラフの橋と関節点

extension Array where Element == (Int, Int) {
  /// 橋の入力番号、関節点の頂点番号、各頂点を単独で除いた後のグラフ全体の連結成分数を返す。
  /// 自己ループと多重辺を許す。番号は昇順。時間 O(V + E)。
  public func lowlink(vertexCount n: Int) -> (
    bridges: [Int], articulationPoints: [Int], componentsAfterRemoval: [Int]
  ) {
    let graph = enumerated().map { ($1.0, $1.1, $0) }.adjacencyList(vertexCount: n, directed: false)
    var order = [Int](repeating: -1, count: n)
    var low = [Int](repeating: 0, count: n)
    var parentEdge = [Int](repeating: -1, count: n)
    var bridge = [Bool](repeating: false, count: count)
    var delta = [Int](repeating: 0, count: n)
    var components = 0
    var time = 0
    for root in graph.indices where order[root] == -1 {
      components += 1
      // (astra) 根を除くと元の成分が消え、DFS 木の子ごとに一成分が残る。
      delta[root] = -1
      order[root] = time
      low[root] = time
      time += 1
      var stack = [(root, 0)]
      while let (v, i) = stack.popLast() {
        if i == graph[v].count {
          guard let (p, _) = stack.last else { continue }
          low[p] = Swift.min(low[p], low[v])
          if low[v] > order[p] { bridge[parentEdge[v]] = true }
          if low[v] >= order[p] { delta[p] += 1 }
          continue
        }
        stack.append((v, i + 1))
        let (u, edge) = graph[v][i]
        if edge == parentEdge[v] { continue }
        if order[u] != -1 {
          low[v] = Swift.min(low[v], order[u])
          continue
        }
        parentEdge[u] = edge
        order[u] = time
        low[u] = time
        time += 1
        stack.append((u, 0))
      }
    }
    return (indices.filter { bridge[$0] }, graph.indices.filter { delta[$0] > 0 },
            delta.map { components + $0 })
  }
}

// MARK: - 負辺を含む有向グラフの単一始点最短距離

extension Array {
  /// Bellman–Ford 法で有限の最短距離を返す。到達不能と下限のない頂点は nil、後者だけ unbounded が true。
  /// 無向辺は両方向に登録する。途中の和は Weight に収める。時間 O(V + VE)。
  public func bellmanFord<Weight: AdditiveArithmetic & Comparable>(
    vertexCount n: Int, from start: Int
  ) -> (distances: [Weight?], unbounded: [Bool]) where Element == (Int, Int, Weight) {
    var distance = [Weight?](repeating: nil, count: n)
    var unbounded = [Bool](repeating: false, count: n)
    distance[start] = .zero
    for _ in 1..<n {
      var changed = false
      for (u, v, weight) in self {
        guard let d = distance[u] else { continue }
        let next = d + weight
        if let old = distance[v], old <= next { continue }
        distance[v] = next
        changed = true
      }
      if !changed { return (distance, unbounded) }
    }

    // (astra) さらに短縮できる辺の先からは、距離を加算せずに負閉路の影響だけを伝える。
    for (u, v, weight) in self {
      if let d = distance[u], let old = distance[v], d + weight < old {
        unbounded[v] = true
      }
    }
    for _ in 1..<n {
      var changed = false
      for (u, v, _) in self where unbounded[u] && !unbounded[v] {
        unbounded[v] = true
        changed = true
      }
      if !changed { break }
    }
    for v in distance.indices where unbounded[v] { distance[v] = nil }
    return (distance, unbounded)
  }
}
