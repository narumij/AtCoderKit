extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
  /// 強連結成分を縮約後のトポロジカル順に返す。
  ///
  /// 非再帰の Tarjan 法で各頂点の隣接先を一度だけ列挙する。
  @inlinable
  public func stronglyConnectedComponents() -> [[Int]] {
    var groups = [[Int]]()
    forEachSCC { group in
      groups.append(group.count == 1 ? [group[group.startIndex]] : Array(group.reversed()))
    }
    return groups.reversed()
  }

  /// 各頂点の強連結成分番号を返す。異なる成分への辺は小さい番号から大きい番号へ向かう。
  @inlinable
  public func stronglyConnectedComponentIDs() -> [Int] {
    var ids = [Int](repeating: 0, count: vertexCount)
    var index = 0
    forEachSCC { group in
      for v in group { ids[v] = index }
      index += 1
    }
    for v in ids.indices { ids[v] = index - 1 - ids[v] }
    return ids
  }

  /// 行き止まりの成分から順に、探索スタック上の頂点列を渡す。
  @inlinable
  public func forEachSCC(_ visit: (ArraySlice<Int>) -> Void) {
    let n = vertexCount
    // (astra) 未訪問は -1、探索中は発見順、成分が確定した頂点は n とする。
    var order = [Int](repeating: -1, count: n)
    var low = [Int](repeating: 0, count: n)
    var next = 0
    var active = [Int]()
    var frames = [(vertex: Int, edges: Neighbors.Iterator)]()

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
          var start = active.endIndex
          repeat {
            start -= 1
            order[active[start]] = n
          } while active[start] != v
          visit(active[start...])
          active.removeLast(active.count - start)
        }
        guard let parent = frames.last?.vertex else { break }
        low[parent] = min(low[parent], low[v])
      }
    }
  }
}
