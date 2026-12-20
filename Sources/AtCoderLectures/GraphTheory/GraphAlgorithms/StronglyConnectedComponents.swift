import AtCoder

extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
  /// 強連結成分を縮約後のトポロジカル順に返す。
  #if ATCODERKIT_SCC_TARJAN
  @inlinable
  #endif
  func stronglyConnectedComponents() -> [[Int]] {
    // 既定は ACL。比較時は -Xswiftc -DATCODERKIT_SCC_TARJAN または -DATCODERKIT_SCC_KOSARAJU を使う。
    #if ATCODERKIT_SCC_TARJAN && ATCODERKIT_SCC_KOSARAJU
      #error("Select only one SCC implementation")
    #elseif ATCODERKIT_SCC_TARJAN
      return tarjanComponents()
    #elseif ATCODERKIT_SCC_KOSARAJU
      return sccGroups(self)
    #else
      guard vertexCount > 0 else { return [] }
      var graph = SCCGraph(vertexCount)
      for v in 0..<vertexCount {
        for u in neighbors(of: v) { graph.add_edge(v, u) }
      }
      return graph.scc()
    #endif
  }
}

#if ATCODERKIT_SCC_KOSARAJU
  private func sccGroups<G: OutgoingAdjacency & NeighborEnumeration<Int>>(_ graph: G) -> [[Int]] {
    let order = directedTraversal(graph, stopAtCycle: false).finished
    var back = [[Int]](repeating: [], count: graph.vertexCount)
    for v in back.indices { for u in graph.neighbors(of: v) { back[u].append(v) } }
    return components(order.reversed()) { back[$0] }
  }

  private func directedTraversal<G: OutgoingAdjacency & NeighborEnumeration<Int>>(
    _ graph: G, stopAtCycle: Bool
  ) -> (finished: [Int], cycle: [Int]?) {
    let rows = (0..<graph.vertexCount).map { Array(graph.neighbors(of: $0)) }
    var status = [Int](repeating: -1, count: rows.count)
    var next = [Int](repeating: 0, count: rows.count)
    var finished = [Int]()
    for s in rows.indices where status[s] == -1 {
      var path = [s]
      status[s] = 0
      while let v = path.last {
        if next[v] == rows[v].count {
          path.removeLast()
          status[v] = -2
          finished.append(v)
          continue
        }
        let u = rows[v][next[v]]
        next[v] += 1
        if status[u] == -1 {
          status[u] = path.count
          path.append(u)
        } else if stopAtCycle && status[u] >= 0 {
          return (finished, Array(path[status[u]...]) + [u])
        }
      }
    }
    return (finished, nil)
  }

#endif
