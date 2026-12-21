// 有向・無向グラフに対応する。無向辺は一辺につき一組だけ渡す。
// 辺を (始点, 終点) の組で並べる。頂点番号は 0 始まり。

import AtCoder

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

// MARK: - 無向グラフの連結性と閉路

extension Array where Element == (Int, Int) {
  /// 全辺を併合した ACL の DSU を返す。孤立点も含める。時間 O(V + E α(V))。
  public func dsu(vertexCount: Int) -> DSU {
    var sets = DSU(vertexCount)
    for (u, v) in self { _ = sets.merge(u, v) }
    return sets
  }

  /// 連結成分ごとに頂点をまとめる。時間 O((V + E) α(V))。
  public func connectedComponents(vertexCount: Int) -> [[Int]] {
    var sets = dsu(vertexCount: vertexCount)
    return sets.groups()
  }

  /// 自己ループと平行な二辺も閉路として扱う。時間 O(V + E α(V))。
  public func hasUndirectedCycle(vertexCount: Int) -> Bool {
    var sets = DSU(vertexCount)
    for (u, v) in self {
      if sets.same(u, v) { return true }
      _ = sets.merge(u, v)
    }
    return false
  }
}

// MARK: - 重み付き無向グラフの最小全域木

extension Array {
  /// クラスカル法で総重みと採用した辺の元の添字を返す。非連結なら nil。
  /// 頂点が 0 個または 1 個なら総重みは 0。時間 O(V + E log(E + 1))。
  public func minimumSpanningTree<Weight: Comparable & AdditiveArithmetic>(
    vertexCount: Int
  ) -> (weight: Weight, edges: [Int])? where Element == (Int, Int, Weight) {
    precondition(vertexCount >= 0)
    if vertexCount <= 1 { return (.zero, []) }
    var sets = DSU(vertexCount)
    var total = Weight.zero
    var edges = [Int]()
    for i in indices.sorted(by: { self[$0].2 < self[$1].2 }) {
      let (u, v, weight) = self[i]
      if sets.same(u, v) { continue }
      _ = sets.merge(u, v)
      total += weight
      edges.append(i)
      if edges.count == vertexCount - 1 { return (total, edges) }
    }
    return nil
  }
}

// MARK: - 有向グラフから ACL の SCCGraph へ

extension Array where Element == (Int, Int) {
  /// (始点, 終点) を入力順に登録する。孤立点を含む頂点数を指定する。時間 O(V + E)。
  public func sccGraph(vertexCount: Int) -> SCCGraph {
    var graph = SCCGraph(vertexCount)
    for (u, v) in self { graph.add_edge(u, v) }
    return graph
  }
}

// MARK: - 容量付き有向グラフから ACL の MFGraph・MCFGraph へ

extension Array {
  /// (始点, 終点, 容量) を登録する。容量は非負。配列の添字が ACL の辺番号になる。時間 O(V + E)。
  public func mfGraph<Capacity>(vertexCount: Int) -> MFGraph<Capacity>
  where Element == (Int, Int, Capacity), Capacity: ___numeric_limit & Comparable {
    var graph = MFGraph<Capacity>(count: vertexCount)
    for (u, v, capacity) in self { _ = graph.add_edge(u, v, capacity) }
    return graph
  }

  /// (始点, 終点, 容量, 単位費用) を登録する。容量と費用は非負の整数。時間 O(V + E)。
  public func mcfGraph<Capacity, Cost>(vertexCount: Int) -> MCFGraph<Capacity, Cost>
  where Element == (Int, Int, Capacity, Cost),
    Capacity: ___numeric_limit & BinaryInteger, Cost: ___numeric_limit & SignedInteger
  {
    var graph = MCFGraph<Capacity, Cost>(count: vertexCount)
    for (u, v, capacity, cost) in self { _ = graph.add_edge(u, v, capacity, cost) }
    return graph
  }
}

// MARK: - 二部グラフから最大マッチング用の MFGraph へ

extension Array where Element == (Int, Int) {
  /// 左右それぞれ 0 始まりの (左の頂点, 右の頂点) を容量 1 の辺に変換する。
  /// 右の頂点には leftCount を足す。始点は左右の頂点数の和、終点はその次。
  /// 最大流を求めた後、元の辺 i が選ばれたかを get_edge(i).flow で調べられる。
  /// 時間 O(V + E)。
  public func mfGraph(leftCount: Int, rightCount: Int) -> MFGraph<Int> {
    let source = leftCount + rightCount
    let sink = source + 1
    var graph = MFGraph<Int>(count: sink + 1)
    for (left, right) in self {
      precondition((0..<leftCount).contains(left) && (0..<rightCount).contains(right))
      _ = graph.add_edge(left, leftCount + right, 1)
    }
    for left in 0..<leftCount { _ = graph.add_edge(source, left, 1) }
    for right in 0..<rightCount { _ = graph.add_edge(leftCount + right, sink, 1) }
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
      // 根を除くと元の成分が消え、DFS 木の子ごとに一成分が残る。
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

    // さらに短縮できる辺の先からは、距離を加算せずに負閉路の影響だけを伝える。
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
