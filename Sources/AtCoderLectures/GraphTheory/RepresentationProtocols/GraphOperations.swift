// 表現を変えずに使える操作の候補。辺の向きが必要な場合は呼び出し側で指定する。

extension EdgeEnumeration {
  /// 各辺を無向辺として数えた次数を頂点ごとに返す。ループは二度数える。
  func undirectedDegrees() -> [Int] { fatalError() }

  /// 各辺を始点と終点の組として読み、頂点ごとの入次数を返す。
  func inDegrees() -> [Int] { fatalError() }

  /// 各辺を始点と終点の組として読み、頂点ごとの出次数を返す。
  func outDegrees() -> [Int] { fatalError() }

  /// 辺の向きを無視して孤立点を含む連結成分を返す。
  func undirectedComponents() -> [[Int]] { fatalError() }
}

extension NeighborEnumeration where Vertex: Hashable {
  /// ゴールまでの最小手数を返す。探索が尽きれば nil を返す。
  func distance(from start: Vertex, to goal: Vertex) -> Int? { fatalError() }

  /// 始点と終点を含む最短経路を一本返す。探索が尽きれば nil を返す。
  func shortestPath(from start: Vertex, to goal: Vertex) -> [Vertex]? { fatalError() }
}

extension NeighborEnumeration where Self: GraphRepresentation, Vertex == Int {
  /// 全頂点への最小辺数と、各頂点までの経路を求める。
  func bfs(from start: Int) -> BFSResult { fatalError() }
}

// 向きをまだ決めていない入力は、各行を出辺として読むこともできる。
extension AdjacencyList: OutgoingAdjacency {}
extension AdjacencyMatrix: OutgoingAdjacency {}

extension OutgoingAdjacency where Self: NeighborEnumeration<Int> {
  /// 各行を出辺として読み、強連結成分ごとに頂点をまとめる。
  func stronglyConnectedComponents() -> [[Int]] { fatalError() }

  /// 各行を出辺として読み、トポロジカル順序を一つ返す。閉路があれば nil を返す。
  func topologicalOrder() -> [Int]? { fatalError() }
}

extension ParentLookup {
  /// 根まで親をたどる回数を返す。
  func depth(of vertex: Int) -> Int { fatalError() }

  /// 指定回数だけ親をたどる。0 回なら自身、根を越えれば nil を返す。
  func ancestor(of vertex: Int, steps: Int) -> Int? { fatalError() }

  /// 二頂点に共通する最も深い祖先を返す。自身も祖先に含める。
  func lowestCommonAncestor(_ u: Int, _ v: Int) -> Int { fatalError() }

  /// 各頂点の子孫の数を返す。自身は数えない。
  func descendantCounts() -> [Int] { fatalError() }
}

extension SuccessorLookup {
  /// 指定歩数だけ進んだ先を返す。0 歩なら自身を返す。
  func successor(of vertex: Int, steps: Int) -> Int { fatalError() }

  /// 始点からの列をサイクルに入る前と一周分に分ける。
  func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) { fatalError() }

  /// 各サイクルを辺の向きに沿った頂点列で一度ずつ返す。
  func cycles() -> [[Int]] { fatalError() }
}

extension WeightedEdgeEnumeration where Weight: AdditiveArithmetic {
  /// 各辺を無向辺として指定順に選び、全域木の重みを返す。非連結なら nil を返す。
  func kruskal(by precedes: (Weight, Weight) -> Bool) -> Weight? { fatalError() }
}

extension WeightedNeighborEnumeration where Weight: Comparable & AdditiveArithmetic {
  /// 非負の重みを持つ隣接辺をたどり、始点からの最短距離と経路を求める。
  func dijkstra(from start: Int) -> DijkstraResult<Weight> { fatalError() }
}
