@testable import AtCoderLectures

// 型名から操作を探すための呼び出し例。仮実装の間は実行せず、型だけを検査する。

// MARK: - 問題文から分かる場合と、入力を調べて分かる場合

private func assignments(n: Int, m: Int, candidates: [(Int, Int)]) {
  let graph = BipartiteGraph(left: n, right: m, edges: candidates)
  for (worker, job) in graph.maximumMatching() { print(worker, job) }
}

private func pairing<R>(_ graph: UndirectedGraph<R>) {
  guard let groups = graph.asBipartiteGraph() else {
    print(graph.oddCycle()!)
    return
  }
  for (left, right) in groups.maximumMatching() {
    print(groups.leftVertices[left], groups.rightVertices[right])
  }
}

private func dependencies<R>(_ graph: DirectedGraph<R>) {
  if let dag = graph.asDAG() {
    print(dag.lexicographicallyFirstTopologicalOrder())
    print(dag.longestPath())
  } else {
    // 循環する依存関係をまとめ、グループ間の順序を求める。
    let (dag, componentOf) = graph.condensation()
    let groups = Dictionary(grouping: componentOf.indices) { componentOf[$0] }
    for id in dag.topologicalOrder() { print(groups[id]!) }
  }
}

private func transitions(_ next: [Int], start: Int, steps: Int) {
  let graph = FunctionalGraph(next)
  print(graph.successor(of: start, steps: steps))
  let (prefix, cycle) = graph.orbit(from: start)
  print(prefix.count, cycle.count)
}

// MARK: - 根を決める前と後

private func routes(_ tree: Tree, root: Int, u: Int, v: Int) {
  print(tree.diameter())
  let rooted = tree.rooted(at: root)
  print(rooted.lowestCommonAncestor(u, v))
  let order = rooted.preorder()
  print(order[rooted.subtreeRange(of: u)])
}

private func expression(_ left: [Int?], _ right: [Int?], root: Int) {
  let tree = BinaryTree(root: root, left: left, right: right)
  print(tree.inorder(), tree.postorder())
}

// MARK: - 同じ入力に対して辺をどう扱うか

private func roads(n: Int, edges: [(Int, Int, Int)], start: Int) {
  // 通行料が非負のとき、双方向なら全域木、一方通行なら往路と復路を調べる。
  let roads = WeightedGraph(vertexCount: n, undirectedEdges: edges)
  if let tree = roads.minimumSpanningTree() { print(tree.weight, tree.edges) }

  let oneWay = WeightedDirectedGraph(vertexCount: n, edges: edges)
  print(oneWay.dijkstra(from: start).distances)
  print(oneWay.reversed().dijkstra(from: start).distances)
}

private func streets(n: Int, edges: [(Int, Int)]) {
  let graph = Multigraph(vertexCount: n, edges: edges)
  if let trail = graph.eulerTrail(from: 0) {
    for id in trail { print(id, edges[id]) }
  }
}

private func league(n: Int, results: [(Int, Int)]) {
  let schedule = CompleteGraph(vertexCount: n)
  for round in schedule.edgeColoring() { print(round) }
  if let finished = Tournament(vertexCount: n, edges: results) {
    print(finished.hamiltonianPath())
  }
}

// MARK: - TypicalProblems.swift の B63・A70 を型から書く

private func mazeRoute(_ cells: [[Character]], start: SIMD2<Int>, goal: SIMD2<Int>) -> Int {
  let graph = GridGraph(cells, wall: "#")
  return graph.distance(from: start, to: goal) ?? -1
}

private func switchCount(n: Int, initial: Int, switches: [Int]) -> Int {
  let graph = StateGraph { (state: Int) in switches.map { state ^ $0 } }
  return graph.distance(from: initial, to: (1 << n) - 1) ?? -1
}
