@testable import AtCoderLectures

// 同じ辺リストを、問題文に応じて異なる種類のグラフとして読む。
private func sameEdges() {
  let edges = EdgeList(vertexCount: 4, edges: [(0, 1), (0, 2), (1, 3), (2, 3)])
  let directed = DirectedGraph(from: edges)
  let undirected = UndirectedGraph(from: edges)
  print(directed.stronglyConnectedComponents())
  print(undirected.connectedComponents())
  if let dag = DAG(from: edges) { print(dag.longestPath()) }
  if let graph = BipartiteGraph(from: edges) { print(graph.maximumMatching()) }
}

// 同じ無向グラフを、入力形式に合わせて組み立てる。
private func sameGraph() {
  let edges = EdgeList(vertexCount: 3, edges: [(0, 1), (1, 2)])
  let list = AdjacencyList([[1], [0, 2], [1]])
  let matrix = AdjacencyMatrix(counts: [[0, 1, 0], [1, 0, 1], [0, 1, 0]])
  func check<R>(_ graph: UndirectedGraph<R>) {
    assert(graph.bfs(from: 0).distances == [0, 1, 2])
  }
  check(UndirectedGraph(from: edges))
  check(UndirectedGraph(from: list))
  check(UndirectedGraph(from: matrix))
}

// 一つの親配列から、根を利用する場合と、根を決めずに調べる場合。
private func organization() {
  let parents = ParentArray([nil, 0, 0, 1])
  print(RootedTree(from: parents).subtreeSize(of: 1))
  print(Tree(from: parents)!.diameter())
}

// 遷移の繰り返しと、循環するグループの検出。
private func transitions() {
  let next = SuccessorArray([1, 2, 1])
  print(FunctionalGraph(from: next).successor(of: 0, steps: 100))
  print(DirectedGraph(from: next).stronglyConnectedComponents())
}

// 重み 0 の辺と辺なしを区別する。
private func weighted() {
  let matrix = WeightedAdjacencyMatrix<Int>([[nil, 0], [0, nil]])
  print(WeightedGraph(from: matrix).minimumSpanningTree()!.weight)
  print(WeightedDirectedGraph(from: matrix).dijkstra(from: 0).distances)
}

private func implicitGraph() {
  let moves = NeighborFunction { (v: Int) in [v ^ 1, v ^ 2] }
  print(StateGraph(from: moves).distance(from: 0, to: 3) as Any)
}
