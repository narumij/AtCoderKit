// (astra) 重みなしの有向・無向グラフに対応する。無向辺は両方向に登録する。
// (astra) g[v] は頂点 v から一歩で進める頂点の列。頂点番号は 0 始まり。

import AtCoder

// MARK: - 有向グラフから ACL の SCCGraph へ

extension Array where Element == [Int] {
  /// 各行を出辺として登録する。空の行も頂点に含める。時間 O(V + E)。
  public func sccGraph() -> SCCGraph {
    var graph = SCCGraph(count)
    for v in indices {
      for u in self[v] { graph.add_edge(v, u) }
    }
    return graph
  }

  /// 有向グラフを強連結成分に分け、縮約後のトポロジカル順に返す。時間 O(V + E)。
  public func stronglyConnectedComponents() -> [[Int]] {
    sccGraph().scc()
  }
}

// MARK: - 無向グラフから ACL の DSU へ

extension Array where Element == [Int] {
  /// 各辺の両端を併合する。有向辺を渡すと向きを無視した連結性が得られる。時間 O(V + E α(V))。
  public func dsu() -> DSU {
    var sets = DSU(count)
    for v in indices {
      for u in self[v] { _ = sets.merge(v, u) }
    }
    return sets
  }
}
