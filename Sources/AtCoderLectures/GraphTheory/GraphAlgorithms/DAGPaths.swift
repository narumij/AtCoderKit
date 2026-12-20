extension DAGProtocol where Self: NeighborEnumeration<Int> {
  /// 辺数が最大のパスを頂点列で一本返す。空なら空配列を返す。
  public func longestPath() -> [Int] {
    let order = topologicalOrder()
    var d = [Int](repeating: 0, count: vertexCount)
    var parent = [Int?](repeating: nil, count: vertexCount)
    for v in order {
      for u in neighbors(of: v) where d[u] < d[v] + 1 {
        d[u] = d[v] + 1
        parent[u] = v
      }
    }
    guard let last = order.max(by: { d[$0] < d[$1] }) else { return [] }
    return restored(last, parent)
  }

  /// 始点からの最大辺数を頂点ごとに返す。到達不能なら nil とする。
  public func longestDistances(from start: Int) -> [Int?] {
    var d = [Int?](repeating: nil, count: vertexCount)
    d[start] = 0
    for v in topologicalOrder() {
      guard let x = d[v] else { continue }
      for u in neighbors(of: v) { d[u] = max(d[u] ?? 0, x + 1) }
    }
    return d
  }
}
