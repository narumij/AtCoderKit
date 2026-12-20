import Sugar

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。
// transposed() は Miscellaneous にある。

public extension Sequence where Element: Sequence {
  /// 転置。行と列を入れ替える。行の長さが違うときは最短の行に合わせる。Miscellaneous の transposed()。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].transposed()  // [[1, 4], [2, 5], [3, 6]]
  @available(*, deprecated, renamed: "transposed()")
  func 転置() -> [[Element.Element]] {
    transposed()
  }
}

/// 隣接リスト。頂点 0..<count と辺の組から、頂点ごとの隣接頂点を作る。
/// 入力が 1 始まりなら、渡す前に 1 を引く。無向グラフなら directed: false で両向きに張る。
///
///     adjacencyList(count: 3, edges: [(0, 1), (1, 2)], directed: false)  // [[1], [0, 2], [1]]
public func adjacencyList(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  var graph = Array(repeating: [Int](), count: count)
  for (u, v) in edges {
    graph[u].append(v)
    if !directed { graph[v].append(u) }
  }
  return graph
}

/// 隣接リスト。使い方は `adjacencyList(count:edges:directed:)` を参照。
@available(*, deprecated, renamed: "adjacencyList(count:edges:directed:)")
public func 隣接リスト(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  adjacencyList(count: count, edges: edges, directed: directed)
}

public extension Collection where Element: Collection {
  /// 二次元配列を時計回りに 90 度回転する。各行の長さは同じとする。
  /// 上下を反転してから転置すると、左下の要素が左上に移る。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].rotatedClockwise()  // [[4, 1], [5, 2], [6, 3]]
  func rotatedClockwise() -> [[Element.Element]] {
    guard !isEmpty else { return [] }
    return reversed().transposed()
  }

  /// 右90度回転。使い方は `rotatedClockwise()` を参照。
  @available(*, deprecated, renamed: "rotatedClockwise()")
  func 右90度回転() -> [[Element.Element]] {
    rotatedClockwise()
  }

  /// 二次元配列を反時計回りに 90 度回転する。各行の長さは同じとする。
  /// 転置してから上下を反転すると、右上の要素が左上に移る。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].rotatedCounterclockwise()  // [[3, 6], [2, 5], [1, 4]]
  func rotatedCounterclockwise() -> [[Element.Element]] {
    guard !isEmpty else { return [] }
    return transposed().reversed()
  }

  /// 左90度回転。使い方は `rotatedCounterclockwise()` を参照。
  @available(*, deprecated, renamed: "rotatedCounterclockwise()")
  func 左90度回転() -> [[Element.Element]] {
    rotatedCounterclockwise()
  }
}

/// Builds a zero-based adjacency list in input order. Undirected edges add both arcs.
public func adjacencyList<Weight>(
  count: Int, weightedEdges: some Sequence<(Int, Int, Weight)>, directed: Bool
) -> [[(to: Int, weight: Weight)]] {
  var graph = Array(repeating: [(to: Int, weight: Weight)](), count: count)
  for (u, v, weight) in weightedEdges {
    graph[u].append((v, weight))
    if !directed { graph[v].append((u, weight)) }
  }
  return graph
}

/// 頂点は0始まり。無向辺では逆向きにも同じ重みを付ける。多重辺も入力順に残す。
@available(*, deprecated, renamed: "adjacencyList(count:weightedEdges:directed:)")
public func 重み付き隣接リスト<W>(
  count: Int, weightedEdges: some Sequence<(Int, Int, W)>, directed: Bool
) -> [[(to: Int, weight: W)]] {
  adjacencyList(count: count, weightedEdges: weightedEdges, directed: directed)
}

public extension Collection where Element: Collection {
  /// Returns matching (row, column) offsets in row-major order, starting at zero.
  func coordinates(where matches: (Element.Element) throws -> Bool) rethrows -> [SIMD2<Int>] {
    var cells: [SIMD2<Int>] = []
    for (row, line) in enumerated() {
      for (column, cell) in line.enumerated() where try matches(cell) {
        cells.append([row, column])
      }
    }
    return cells
  }

  /// 条件を満たすマスの位置を上から行ごとに左から列挙する。行・列ともに0始まり。
  @available(*, deprecated, renamed: "coordinates(where:)")
  func 座標列挙(where matches: (Element.Element) throws -> Bool) rethrows -> [SIMD2<Int>] {
    try coordinates(where: matches)
  }
}
