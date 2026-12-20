import Collections

/// トポロジカル順を返す。lex が true なら辞書順最小を選び、閉路があれば nil を返す。
public func orderedVertices<G: OutgoingAdjacency & NeighborEnumeration<Int>>(_ graph: G, lex: Bool)
  -> [Int]?
{
  let n = graph.vertexCount
  var degree = [Int](repeating: 0, count: n)
  for v in 0..<n { for u in graph.neighbors(of: v) { degree[u] += 1 } }
  var queue = degree.indices.filter { degree[$0] == 0 }
  var heap = Heap<Int>()
  if lex {
    heap = Heap(queue)
    queue.removeAll()
  }
  var i = 0
  while i < queue.count || !heap.isEmpty {
    if lex { queue.append(heap.popMin()!) }
    let v = queue[i]
    i += 1
    for u in graph.neighbors(of: v) {
      degree[u] -= 1
      if degree[u] == 0 { if lex { heap.insert(u) } else { queue.append(u) } }
    }
  }
  return queue.count == n ? queue : nil
}
extension DAGProtocol where Self: NeighborEnumeration<Int> {
  /// 辞書順で最初のトポロジカル順序を返す。
  public func lexicographicallyFirstTopologicalOrder() -> [Int] { orderedVertices(self, lex: true)! }
}
