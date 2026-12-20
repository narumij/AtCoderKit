@testable import AtCoderLectures

// 呼び出し方を読み比べるための例。実装前なのでテストとして実行しない。
// 入力の頂点番号は 0 始まりに変換済みとする。

private func unweighted(n: Int, edges: [(Int, Int)]) {
  let graph = [[Int]](vertexCount: n, undirectedEdges: edges)

  // A61 隣接先を入力順に出力する。
  for (v, row) in graph.enumerated() {
    let list = row.map { String($0 + 1) }.joined(separator: ", ")
    print("\(v + 1): {\(list)}")
  }

  // B61 最も友達が多い人
  let v = graph.indices.max { graph[$0].count < graph[$1].count }!
  print(v + 1)

  // A62 連結判定
  print(graph.isConnected ? "The graph is connected." : "The graph is not connected.")

  // A63 各頂点までの距離
  let search = graph.bfs(from: 0)
  for distance in search.distances { print(distance ?? -1) }
}

private func routes(_ graph: [[Int]]) {
  let n = graph.count
  // B62 経路を一本。最短経路でもよいので、二通りを比較する。
  let path = graph.dfsPath(from: 0, to: n - 1)!
  let shortest = graph.bfs(from: 0).path(to: n - 1)!
  _ = (path, shortest)
}

// A70 ランプの状態をビット列で持ち、スイッチごとに反転する。
private func lamps(n: Int, initial: Int, switches: [Int]) -> Int {
  bfs(from: initial, to: (1 << n) - 1) { state in
    switches.map { state ^ $0 }
  } ?? -1
}

// B63 通れるマスだけを次の候補にする。
private func maze(_ cells: [[Character]], start: SIMD2<Int>, goal: SIMD2<Int>) -> Int? {
  let steps: [SIMD2<Int>] = [[1, 0], [-1, 0], [0, 1], [0, -1]]
  return bfs(from: start, to: goal) { p in
    steps.map { p &+ $0 }.filter { q in
      cells.indices.contains(q.x) && cells[q.x].indices.contains(q.y) && cells[q.x][q.y] == "."
    }
  }
}

private func weighted(n: Int, edges: [(Int, Int, Int)]) {
  // A64・B64 最短距離と経路
  let graph = WeightedGraph(vertexCount: n, undirectedEdges: edges)
  let search = graph.dijkstra(from: 0)
  for distance in search.distances { print(distance ?? -1) }
  if let path = search.path(to: n - 1) {
    print(path.map { String($0 + 1) }.joined(separator: " "))
  }
}

private func spanningTrees(n: Int, edges: [(Int, Int, Int)]) {
  // A67・B67 全域木は入力の辺をそのまま渡す。
  print(kruskal(vertexCount: n, edges: edges, by: <)!)
  print(kruskal(vertexCount: n, edges: edges, by: >)!)
}

// A65 上司の一覧から直属の部下を並べる。
private func subordinates(_ bosses: [Int]) -> [Int] {
  var children = Array(repeating: [Int](), count: bosses.count + 1)
  for (i, boss) in bosses.enumerated() { children[boss].append(i + 1) }
  return children.descendantCounts(root: 0)
}

// B65 無向木で指定された社員を社長にする。
private func ranks(n: Int, edges: [(Int, Int)], president: Int) -> [Int] {
  let tree = [[Int]](vertexCount: n, undirectedEdges: edges)
  return tree.subtreeHeights(root: president)
}
