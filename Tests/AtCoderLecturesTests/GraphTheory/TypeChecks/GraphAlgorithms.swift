@testable import AtCoderLectures

// 既存のグラフ型に変換せず、問題固有の型で使えるかを型検査する。
// アルゴリズム本体は仮実装なので、ここでは呼び出し例を実行しない。

/// 頂点 0 から n−1 までが一列に並ぶ無向木。n は正とする。
private struct Line: TreeProtocol, NeighborEnumeration {
  let vertexCount: Int

  func neighbors(of vertex: Int) -> [Int] {
    [vertex - 1, vertex + 1].filter { (0..<vertexCount).contains($0) }
  }
}

/// 番号が小さい頂点から大きい頂点にだけ進めるグラフ。
private struct IncreasingMoves: DAGProtocol, NeighborEnumeration {
  let vertexCount: Int
  let steps: [Int]

  func neighbors(of vertex: Int) -> [Int] {
    steps.filter { $0 > 0 && $0 < vertexCount - vertex }.map { vertex + $0 }
  }

  func topologicalOrder() -> [Int] { Array(0..<vertexCount) }
}

private func examples() {
  let line = Line(vertexCount: 5)
  let groups = line.bipartition()
  let diameter = line.diameter()
  let connected = line.isConnected
  _ = (groups, diameter, connected)

  let moves = IncreasingMoves(vertexCount: 8, steps: [2, 3])
  let components = moves.stronglyConnectedComponents()
  let longest = moves.longestDistances(from: 0)
  let shortest = moves.bfs(from: 0).distances
  _ = (components, longest, shortest)
}
