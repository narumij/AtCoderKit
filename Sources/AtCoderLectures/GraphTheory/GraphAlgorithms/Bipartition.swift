extension UndirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// すべての辺が異なる二組の間を結ぶように頂点を分けられるかを返す。
  public var isBipartite: Bool { bipartition() != nil }

  /// 二部グラフなら二組の頂点を返す。分けられなければ nil を返す。
  public func bipartition() -> (left: [Int], right: [Int])? {
    let result = twoColor()
    guard result.cycle == nil else { return nil }
    return (
      result.color.indices.filter { result.color[$0] == 0 },
      result.color.indices.filter { result.color[$0] == 1 }
    )
  }

  /// 二部グラフにできない場合に奇サイクルを始終点込みで一本返す。それ以外は nil を返す。
  public func oddCycle() -> [Int]? { twoColor().cycle }

  private func twoColor() -> (color: [Int], cycle: [Int]?) {
    var color = [Int](repeating: -1, count: vertexCount)
    var parent = [Int?](repeating: nil, count: vertexCount)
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
            parent[u] = v
            q.append(u)
          } else if color[u] == color[v] {
            let a = restored(v, parent)
            let b = restored(u, parent)
            var j = 0
            while j + 1 < min(a.count, b.count) && a[j + 1] == b[j + 1] { j += 1 }
            return (color, Array(a[j...]) + b[j...].reversed())
          }
        }
      }
    }
    return (color, nil)
  }
}
