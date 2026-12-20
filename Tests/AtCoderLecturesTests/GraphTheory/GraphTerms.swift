@testable import AtCoderLectures

// 用語集の定義と呼び出し方を並べる。仮実装なのでビルドだけで確認する。
private func parallelEdgesAndLoop() {
  let g = UndirectedGraph(vertexCount: 3, edges: [(0, 1), (0, 1), (1, 1)])
  assert(g.edges(between: 0, and: 1) == [0, 1])
  assert(g.incidentEdges(of: 1) == [0, 1, 2])
  assert(g.neighbors(of: 1) == [0, 0, 1, 1])
  assert(g.degree(of: 1) == 4)
  assert(g.connectedComponents().count == 2)  // 頂点 2 は孤立点
  assert(g.bridges().isEmpty)

  // 同じ 0 → 1 → 0 でも、帰りに使った辺で判定が変わる。
  assert(g.walk(from: 0, edges: [0, 1]) == [0, 1, 0])
  assert(g.walk(from: 0, edges: [0, 0]) == [0, 1, 0])
  assert(g.isCycle(from: 0, edges: [0, 1]))
  assert(!g.isCycle(from: 0, edges: [0, 0]))
  assert(g.isCycle(from: 1, edges: [2]))
  assert(!g.isIndependentSet([1]))  // ループ
}

private func bipartiteGraph() {
  let g = UndirectedGraph(vertexCount: 4, edges: [(0, 1), (1, 2), (2, 3)])
  guard let (left, right) = g.bipartition() else { return }
  assert(g.isIndependentSet(Set(left)))
  assert(g.isVertexCover(Set(right)))
  assert(g.isMatching(edges: [0, 2]))
}

// A65・B65。TypicalProblems.swift の一括計算と、根を決めて各頂点に尋ねる案を比べる。
private func organization(n: Int, edges: [(Int, Int)], president: Int) {
  let graph = UndirectedGraph(vertexCount: n, edges: edges)
  let tree = graph.rooted(at: president)
  let subordinates = (0..<n).map { tree.subtreeSize(of: $0) - 1 }
  let ranks = (0..<n).map { tree.height(of: $0) }
  print(subordinates, ranks)
}

private func prerequisites() {
  let g = DirectedGraph(vertexCount: 3, edges: [(0, 2), (1, 2)])
  assert(g.predecessors(of: 2) == [0, 1])
  assert(g.inDegree(of: 2) == 2)
  assert(g.topologicalOrder()?.last == 2)

  let cycle = DirectedGraph(vertexCount: 3, edges: [(0, 1), (1, 0), (1, 2)])
  assert(cycle.topologicalOrder() == nil)
  assert(cycle.stronglyConnectedComponents().count == 2)
}
