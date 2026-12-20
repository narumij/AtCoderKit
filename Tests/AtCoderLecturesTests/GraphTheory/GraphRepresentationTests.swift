@testable import AtCoderLectures

// 入力の形を変えずに使う案。仮実装の間は呼び出し方と型だけを検査する。

// B61・A62。辺を無向として扱い、隣接リストを作らずに調べる。
private func friendships(n: Int, input: [(Int, Int)]) {
  let graph = EdgeList(vertexCount: n, edges: input)
  let degrees = graph.undirectedDegrees()
  let mostFriends = degrees.indices.max { degrees[$0] < degrees[$1] }
  let connected = graph.undirectedComponents().count == 1
  _ = (mostFriends, connected)
}

// A63・B62。全頂点の番号と隣接先が分かれば距離と経路を同時に扱える。
private func search<G: GraphRepresentation & NeighborEnumeration<Int>>(_ graph: G) {
  let result = graph.bfs(from: 0)
  let distances: [Int?] = result.distances
  let path: [Int]? = result.path(to: graph.vertexCount - 1)
  _ = (distances, path)
}

private func inputs() {
  let list = AdjacencyList([[1], [2], [2]])
  let matrix = AdjacencyMatrix(counts: [[0, 1, 0], [0, 0, 1], [0, 0, 1]])
  let next = SuccessorArray([1, 2, 2])
  search(list)
  search(matrix)
  search(next)

  // 行列では二頂点を直接指定できる。
  assert(matrix.hasEdge(from: 2, to: 2))
  assert(matrix.multiplicity(from: 2, to: 2) == 1)

  // 遷移先配列では歩数を指定できる。
  assert(next.successor(of: 0, steps: 100) == 2)
  assert(next.orbit(from: 0).prefix == [0, 1])
  _ = next.stronglyConnectedComponents()
}

// A65。直属の上司が先頭の社員だけいない場合。
private func organization(_ bosses: [Int]) -> [Int] {
  let parents = ParentArray([nil] + bosses.map { Optional($0) })
  return parents.descendantCounts()
}

// A70。頂点数を与えずに、スイッチを押す最小回数を求める。
private func lamps(n: Int, initial: Int, switches: [Int]) -> Int {
  let moves = NeighborFunction { (state: Int) in switches.map { state ^ $0 } }
  return moves.distance(from: initial, to: (1 << n) - 1) ?? -1
}

// B63。整数の頂点番号を振らずに、座標の列を復元する。
private func maze(_ cells: [[Character]], start: SIMD2<Int>, goal: SIMD2<Int>) -> [SIMD2<Int>]? {
  let steps: [SIMD2<Int>] = [[1, 0], [-1, 0], [0, 1], [0, -1]]
  let moves = NeighborFunction { (p: SIMD2<Int>) in
    steps.map { p &+ $0 }.filter { q in
      cells.indices.contains(q.x) && cells[q.x].indices.contains(q.y) && cells[q.x][q.y] == "."
    }
  }
  return moves.shortestPath(from: start, to: goal)
}
