// GraphTypes の型を介さず、配列やクロージャを直接使う案も比較用に残す。
// 鉄則本の問題で書き味を比べるための仮案。頂点番号は 0 始まり。

// MARK: - A61・B61・A62・A63・B62

extension Array where Element == [Int] {
  /// 無向辺から隣接リストを作る。孤立した頂点の行も用意する。
  init(vertexCount: Int, undirectedEdges: [(Int, Int)]) { fatalError() }

  /// 無向グラフの全頂点がつながっているかを返す。
  var isConnected: Bool { fatalError() }

  /// 始点から辺をたどる回数が少ない順に探索する。
  func bfs(from start: Int) -> BFSResult { fatalError() }

  /// 深さ優先で見つけた経路を一本返す。到達できなければ nil を返す。
  func dfsPath(from start: Int, to goal: Int) -> [Int]? { fatalError() }
}

struct BFSResult {
  /// 始点から各頂点への最小辺数を返す。到達できない頂点は nil とする。
  var distances: [Int?] { fatalError() }

  /// 始点と終点を含む最短経路を一本返す。到達できなければ nil を返す。
  func path(to goal: Int) -> [Int]? { fatalError() }
}

// MARK: - A70・B63

/// 次の状態をその場で列挙し、ゴールまでの最小手数を返す。到達できなければ nil を返す。
func bfs<State: Hashable>(
  from start: State, to goal: State, neighbors: (State) -> [State]
) -> Int? { fatalError() }

// MARK: - A64・B64

struct DijkstraResult<Weight> {
  /// 始点から各頂点への最小コストを返す。到達できない頂点は nil とする。
  var distances: [Weight?] { fatalError() }

  /// 始点と終点を含む最小コストの経路を一本返す。到達できなければ nil を返す。
  func path(to goal: Int) -> [Int]? { fatalError() }
}

// MARK: - A65・B65

extension Array where Element == [Int] {
  /// 指定した頂点を根にして、各頂点の子孫の数を返す。自身は数えない。
  func descendantCounts(root: Int) -> [Int] { fatalError() }

  /// 指定した頂点を根にして、各頂点からその下の最も遠い葉までの辺数を返す。
  func subtreeHeights(root: Int) -> [Int] { fatalError() }
}

// MARK: - A67・B67

/// 指定順に辺を選んだ全域木の重みを返す。全頂点をつなげなければ nil を返す。
func kruskal<Weight: AdditiveArithmetic>(
  vertexCount: Int, edges: [(Int, Int, Weight)], by precedes: (Weight, Weight) -> Bool
) -> Weight? { fatalError() }

// MARK: - 入力の表現から直接使う案

extension WeightedEdgeEnumeration where Weight: AdditiveArithmetic {
  /// 各辺を無向辺として指定順に選び、全域木の重みを返す。非連結なら nil を返す。
  func kruskal(by precedes: (Weight, Weight) -> Bool) -> Weight? { fatalError() }
}

extension WeightedNeighborEnumeration where Weight: Comparable & AdditiveArithmetic {
  /// 非負の重みを持つ隣接辺をたどり、始点からの最短距離と経路を求める。
  func dijkstra(from start: Int) -> DijkstraResult<Weight> { fatalError() }
}
