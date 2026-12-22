import AlgorithmsAdvance
import AlgorithmsExtra

// (astra) 表現を変えずに使える操作の候補。辺の向きが必要な場合は呼び出し側で指定する。

extension EdgeEnumeration {
  /// 各辺を無向辺として数えた次数を頂点ごとに返す。ループは二度数える。
  public func undirectedDegrees() -> [Int] {
    var d = Array(repeating: 0, count: vertexCount)
    for (a, b) in edges {
      d[a] += 1
      d[b] += 1
    }
    return d
  }

  /// 各辺を始点と終点の組として読み、頂点ごとの入次数を返す。
  public func inDegrees() -> [Int] {
    var d = Array(repeating: 0, count: vertexCount)
    for (_, b) in edges { d[b] += 1 }
    return d
  }

  /// 各辺を始点と終点の組として読み、頂点ごとの出次数を返す。
  public func outDegrees() -> [Int] {
    var d = Array(repeating: 0, count: vertexCount)
    for (a, _) in edges { d[a] += 1 }
    return d
  }

  /// 辺の向きを無視して孤立点を含む連結成分を返す。
  public func undirectedComponents() -> [[Int]] {
    UndirectedGraph(vertexCount: vertexCount, edges: Array(edges)).connectedComponents()
  }
}

extension NeighborEnumeration where Vertex: Hashable {
  /// 次の頂点が要求されるまで、直前の頂点の隣接先は列挙しない。
  @inlinable
  public func visits(from start: Vertex) -> some Sequence<BreadthFirstVisit<Vertex>> {
    AlgorithmsAdvance.breadthFirst(from: CollectionOfOne(start), neighbors: neighbors(of:))
  }

  /// ゴールまでの最小手数を返す。探索が尽きれば nil を返す。
  @inlinable
  public func distance(from start: Vertex, to goal: Vertex) -> Int? {
    visits(from: start).first { $0.vertex == goal }?.distance
  }

  /// 始点と終点を含む最短経路を一本返す。探索が尽きれば nil を返す。
  @inlinable
  public func shortestPath(from start: Vertex, to goal: Vertex) -> [Vertex]? {
    var parent = [Vertex: Vertex]()
    for visit in visits(from: start) {
      if let previous = visit.parent { parent[visit.vertex] = previous }
      if visit.vertex == goal {
        var path = [goal]
        while let previous = parent[path.last!] { path.append(previous) }
        return path.reversed()
      }
    }
    return nil
  }
}

extension NeighborEnumeration where Self: GraphRepresentation, Vertex == Int {
  /// 始点からの距離が 1 増える辺を、始点に近い順に渡す。合流する辺や多重辺も一本ずつ渡す。
  @discardableResult
  @inlinable
  public func bfs(from start: Int, onShortestEdge: (Int, Int) -> Void) -> BFSResult {
    breadthFirst(self, start, onShortestEdge: onShortestEdge).result
  }

  /// 全頂点への最小辺数と、各頂点までの経路を求める。
  @inlinable
  public func bfs(from start: Int) -> BFSResult { breadthFirst(self, start).result }
}

// (astra) 向きをまだ決めていない入力は、各行を出辺として読むこともできる。
extension AdjacencyList: OutgoingAdjacency {}
extension AdjacencyMatrix: OutgoingAdjacency {}

extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
  /// 各行を出辺として読み、トポロジカル順序を一つ返す。閉路があれば nil を返す。
  public func topologicalOrder() -> [Int]? { orderedVertices(self, lex: false) }
}

extension ParentLookup {
  /// 根まで親をたどる回数を返す。
  public func depth(of vertex: Int) -> Int {
    var v = vertex
    var d = 0
    while let p = parent(of: v) {
      v = p
      d += 1
    }
    return d
  }

  /// 指定回数だけ親をたどる。0 回なら自身、根を越えれば nil を返す。
  public func ancestor(of vertex: Int, steps: Int) -> Int? {
    precondition(steps >= 0)
    return (0..<steps).maybeReduce(vertex) { v, _ in parent(of: v) }
  }

  /// 二頂点に共通する最も深い祖先を返す。自身も祖先に含める。
  public func lowestCommonAncestor(_ u: Int, _ v: Int) -> Int {
    commonAncestorAndDistance(u, v).ancestor
  }

  internal func commonAncestorAndDistance(_ u: Int, _ v: Int) -> (ancestor: Int, distance: Int) {
    if u == v { return (u, 0) }
    let a = depth(of: u)
    let b = depth(of: v)
    var x = ancestor(of: u, steps: max(0, a - b))!
    var y = ancestor(of: v, steps: max(0, b - a))!
    var distance = abs(a - b)
    while x != y {
      x = parent(of: x)!
      y = parent(of: y)!
      distance += 2
    }
    return (x, distance)
  }

  /// 各頂点の子孫の数を返す。自身は数えない。
  public func descendantCounts() -> [Int] {
    var remaining = Array(repeating: 0, count: vertexCount)
    var result = remaining
    for v in remaining.indices { if let p = parent(of: v) { remaining[p] += 1 } }
    var q = remaining.indices.filter { remaining[$0] == 0 }
    while let v = q.popLast() {
      if let p = parent(of: v) {
        result[p] += result[v] + 1
        remaining[p] -= 1
        if remaining[p] == 0 { q.append(p) }
      }
    }
    return result
  }
}

extension SuccessorLookup {
  /// 指定歩数だけ進んだ先を返す。0 歩なら自身を返す。
  @inlinable
  public func successor(of vertex: Int, steps: Int) -> Int {
    precondition(steps >= 0)
    var v = vertex
    var visited = [Int: Int]()
    for i in 0..<steps {
      if let j = visited[v] {
        for _ in 0..<((steps - i) % (i - j)) { v = successor(of: v) }
        break
      }
      visited[v] = i
      v = successor(of: v)
    }
    return v
  }

  /// 始点からの列をサイクルに入る前と一周分に分ける。
  @inlinable
  public func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) {
    var route = [Int]()
    var index = [Int: Int]()
    var v = start
    while index[v] == nil {
      index[v] = route.count
      route.append(v)
      v = successor(of: v)
    }
    let i = index[v]!
    return (Array(route[..<i]), Array(route[i...]))
  }

}

extension WeightedEdgeEnumeration where Weight: AdditiveArithmetic {
  /// 各辺を無向辺として指定順に選び、全域木の重みを返す。非連結なら nil を返す。
  public func kruskal(by precedes: (Weight, Weight) -> Bool) -> Weight? {
    spanningTree(vertexCount, Array(edges), precedes)?.weight
  }
}

extension WeightedNeighborEnumeration where Weight: Comparable & AdditiveArithmetic {
  /// 非負の重みを持つ隣接辺をたどり、始点からの最短距離と経路を求める。
  public func dijkstra(from start: Int) -> DijkstraResult<Weight> { shortestDistances(self, start) }
}
