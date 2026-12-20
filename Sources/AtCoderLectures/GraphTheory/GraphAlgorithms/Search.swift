/// 始点からの最短距離と親、幅優先探索で頂点を発見した順序を返す。
/// 距離が1増えるすべての辺について onShortestEdge を呼ぶ。
@inlinable
public func breadthFirst<G: GraphRepresentation & NeighborEnumeration<Int>>(
  _ g: G, _ start: Int, onShortestEdge: (Int, Int) -> Void = { _, _ in }
)
  -> (result: BFSResult, order: [Int])
{
  var d = [Int?](repeating: nil, count: g.vertexCount)
  var parent = d
  var q = [start]
  var i = 0
  d[start] = 0
  while i < q.count {
    let v = q[i]
    i += 1
    let next = d[v]! + 1
    for u in g.neighbors(of: v) {
      if d[u] == nil {
        d[u] = next
        parent[u] = v
        q.append(u)
      }
      if d[u] == next { onShortestEdge(v, u) }
    }
  }
  return (BFSResult(distances: d, parents: parent), q)
}

/// 0始まりの隣接リストを深さ優先でたどり、最初に見つけた経路を両端込みで返す。到達できなければ nil。
public func depthFirstPath(_ rows: [[Int]], _ s: Int, _ t: Int) -> [Int]? {
  var path = [s]
  var seen: Set<Int> = [s]
  var index = [Int](repeating: 0, count: rows.count)
  while let v = path.last {
    if v == t { return path }
    if index[v] == rows[v].count {
      path.removeLast()
      continue
    }
    let u = rows[v][index[v]]
    index[v] += 1
    if seen.insert(u).inserted { path.append(u) }
  }
  return nil
}

/// 無向グラフの頂点を連結成分に分ける。隣接先はすべて vertices に含める。
@inlinable
public func components<V: Hashable, N: Sequence<V>>(_ vertices: some Sequence<V>, _ neighbors: (V) -> N)
  -> [[V]]
{
  var seen = Set<V>()
  var result = [[V]]()
  for s in vertices where seen.insert(s).inserted {
    var q = [s]
    var i = 0
    while i < q.count {
      for v in neighbors(q[i]) where seen.insert(v).inserted { q.append(v) }
      i += 1
    }
    result.append(q)
  }
  return result
}
