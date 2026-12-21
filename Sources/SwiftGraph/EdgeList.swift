// 有向・無向グラフに対応する。無向辺は一辺につき一組だけ渡す。
// 辺を (始点, 終点) の組で並べる。頂点番号は 0 始まり。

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
