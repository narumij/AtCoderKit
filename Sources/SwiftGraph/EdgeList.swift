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
