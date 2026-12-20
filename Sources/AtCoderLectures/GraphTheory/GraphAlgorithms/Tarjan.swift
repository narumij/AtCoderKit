#if ATCODERKIT_SCC_TARJAN
  extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
    /// 反復 DFS で強連結成分を求める。隣接先は各頂点で一度だけ列挙する。
    @inlinable
    func tarjanComponents() -> [[Int]] {
      let n = vertexCount
      // 未訪問は -1、探索中は発見順、成分が確定した頂点は n とする。
      var order = [Int](repeating: -1, count: n)
      var low = [Int](repeating: 0, count: n)
      var next = 0
      var active = [Int]()
      var frames = [(vertex: Int, edges: Neighbors.Iterator)]()
      var groups = [[Int]]()

      for root in 0..<n where order[root] == -1 {
        var entering: Int? = root
        while true {
          if let v = entering {
            order[v] = next
            low[v] = next
            next += 1
            active.append(v)
            frames.append((v, neighbors(of: v).makeIterator()))
            entering = nil
          }
          let i = frames.count - 1
          let v = frames[i].vertex
          if let u = frames[i].edges.next() {
            if order[u] == -1 {
              entering = u
            } else {
              low[v] = min(low[v], order[u])
            }
            continue
          }

          frames.removeLast()
          if low[v] == order[v] {
            var group = [Int]()
            repeat {
              let u = active.removeLast()
              order[u] = n
              group.append(u)
            } while group.last != v
            groups.append(group)
          }
          guard let parent = frames.last?.vertex else { break }
          low[parent] = min(low[parent], low[v])
        }
      }
      // 成分は行き止まりから確定する。
      return groups.reversed()
    }
  }
#endif
