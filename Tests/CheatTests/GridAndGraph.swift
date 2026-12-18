import AtCoderKit

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。
// transposed() は Miscellaneous にある。

extension Sequence where Element: Sequence {
  /// 転置。行と列を入れ替える。行の長さが違うときは最短の行に合わせる。Miscellaneous の transposed()。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].transposed()  // [[1, 4], [2, 5], [3, 6]]
  @available(*, deprecated, renamed: "transposed()")
  func 転置() -> [[Element.Element]] {
    transposed()
  }
}

/// 4 近傍の相対座標。上下左右の順。8 近傍は `eightNeighborOffsets()`。
///
///     for (dy, dx) in fourNeighborOffsets() where grid.indices.contains(y + dy) { … }
func fourNeighborOffsets() -> [(Int, Int)] {
  [(-1, 0), (1, 0), (0, -1), (0, 1)]
}

/// 4 近傍。使い方は `fourNeighborOffsets()` を参照。
@available(*, deprecated, renamed: "fourNeighborOffsets()")
func 四近傍() -> [(Int, Int)] {
  fourNeighborOffsets()
}

/// 隣接リスト。頂点 0..<count と辺の組から、頂点ごとの隣接頂点を作る。
/// 入力が 1 始まりなら、渡す前に 1 を引く。無向グラフなら directed: false で両向きに張る。
///
///     adjacencyList(count: 3, edges: [(0, 1), (1, 2)], directed: false)  // [[1], [0, 2], [1]]
func adjacencyList(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  var graph = Array(repeating: [Int](), count: count)
  for (u, v) in edges {
    graph[u].append(v)
    if !directed { graph[v].append(u) }
  }
  return graph
}

/// 隣接リスト。使い方は `adjacencyList(count:edges:directed:)` を参照。
@available(*, deprecated, renamed: "adjacencyList(count:edges:directed:)")
func 隣接リスト(count: Int, edges: some Sequence<(Int, Int)>, directed: Bool) -> [[Int]] {
  adjacencyList(count: count, edges: edges, directed: directed)
}
