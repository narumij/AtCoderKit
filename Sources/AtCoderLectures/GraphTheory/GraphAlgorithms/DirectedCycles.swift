extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 有向サイクルを始終点込みで一本返す。存在しなければ nil を返す。
  public func cycle() -> [Int]? {
    let rows = (0..<vertexCount).map { Array(neighbors(of: $0)) }
    var status = [Int](repeating: -1, count: rows.count)
    var next = [Int](repeating: 0, count: rows.count)
    for s in rows.indices where status[s] == -1 {
      var path = [s]
      status[s] = 0
      while let v = path.last {
        if next[v] == rows[v].count {
          path.removeLast()
          status[v] = -2
          continue
        }
        let u = rows[v][next[v]]
        next[v] += 1
        if status[u] == -1 {
          status[u] = path.count
          path.append(u)
        } else if status[u] >= 0 {
          return Array(path[status[u]...]) + [u]
        }
      }
    }
    return nil
  }
}
