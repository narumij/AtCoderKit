extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// すべての辺が異なる二組の間を結ぶように頂点を分けられるかを返す。
  public var isBipartite: Bool { twoColor().conflict == nil }

  /// 二部グラフなら二組の頂点を返す。分けられなければ nil を返す。
  public func bipartition() -> (left: [Int], right: [Int])? {
    let result = twoColor()
    guard result.conflict == nil else { return nil }
    return (
      result.color.indices.filter { result.color[$0] == 0 },
      result.color.indices.filter { result.color[$0] == 1 }
    )
  }

  /// 二部グラフにできない場合に奇サイクルを始終点込みで一本返す。それ以外は nil を返す。
  public func oddCycle() -> [Int]? {
    var parent = [Int](repeating: -1, count: vertexCount)
    guard let (v, u) = twoColor(onTreeEdge: { parent[$1] = $0 }).conflict else { return nil }
    // (astra) 無向辺の両端が同色なら BFS の深さは同じ。共通祖先まで同時に戻る。
    var a = [v], b = [u]
    while a.last! != b.last! {
      a.append(parent[a.last!])
      b.append(parent[b.last!])
    }
    a.reverse()
    a.append(contentsOf: b)
    return a
  }

  private func twoColor(onTreeEdge: (Int, Int) -> Void = { _, _ in })
    -> (color: [Int], conflict: (Int, Int)?)
  {
    var color = [Int](repeating: -1, count: vertexCount)
    for s in color.indices where color[s] == -1 {
      var q = [s]
      var i = 0
      color[s] = 0
      while i < q.count {
        let v = q[i]
        i += 1
        for u in neighbors(of: v) {
          if color[u] == -1 {
            color[u] = 1 - color[v]
            onTreeEdge(v, u)
            q.append(u)
          } else if color[u] == color[v] {
            return (color, (v, u))
          }
        }
      }
    }
    return (color, nil)
  }
}
