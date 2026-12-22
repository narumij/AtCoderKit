extension UndirectedGraph {
  /// 一度の深さ優先探索で、橋の辺番号と関節点の頂点番号をそれぞれ昇順で返す。
  public func lowlink() -> (bridges: [Int], cuts: [Int]) {
    // (astra) 親「頂点」でなく親辺だけを飛ばす。並行するもう一本は戻り辺になる。
    var order = Array(repeating: -1, count: vertexCount)
    var low = order
    var parentEdge = order
    var next = Array(repeating: 0, count: vertexCount)
    var children = next
    var time = 0
    var cut = Array(repeating: false, count: vertexCount)
    var bridge = Array(repeating: false, count: edgeCount)
    for root in order.indices where order[root] == -1 {
      var stack = [root]
      order[root] = time
      low[root] = time
      time += 1
      while let v = stack.last {
        let edges = incidentEdges(of: v)
        if next[v] == edges.count {
          stack.removeLast()
          let e = parentEdge[v]
          if e == -1 {
            cut[v] = children[v] > 1
            continue
          }
          let p = other(e, from: v)!
          low[p] = min(low[p], low[v])
          if low[v] > order[p] { bridge[e] = true }
          if parentEdge[p] != -1 && low[v] >= order[p] { cut[p] = true }
          continue
        }
        let e = edges[next[v]]
        next[v] += 1
        if e == parentEdge[v] { continue }
        let u = other(e, from: v)!
        if order[u] >= 0 {
          low[v] = min(low[v], order[u])
          continue
        }
        children[v] += 1
        parentEdge[u] = e
        order[u] = time
        low[u] = time
        time += 1
        stack.append(u)
      }
    }
    return (bridge.indices.filter { bridge[$0] }, cut.indices.filter { cut[$0] })
  }
}
