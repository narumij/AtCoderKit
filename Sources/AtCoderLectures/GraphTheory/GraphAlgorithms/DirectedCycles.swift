extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 有向サイクルを始終点込みで一本返す。存在しなければ nil を返す。
  public func cycle() -> [Int]? {
    var status = [Int](repeating: -1, count: vertexCount)
    for s in status.indices where status[s] == -1 {
      var path = [s]
      var stack = [neighbors(of: s).makeIterator()]
      status[s] = 0
      while let i = stack.indices.last {
        guard let u = stack[i].next() else {
          stack.removeLast()
          status[path.removeLast()] = -2
          continue
        }
        if status[u] == -1 {
          status[u] = path.count
          path.append(u)
          stack.append(neighbors(of: u).makeIterator())
        } else if status[u] >= 0 {
          return Array(path[status[u]...]) + [u]
        }
      }
    }
    return nil
  }
}
