// 仮実装の間は型検査だけで、呼び出し側が必要とする制約を確認する。
@testable import AtCoderLectures

// 一般の有向グラフでは閉路があり得る。縮約後は DAG として扱える。
private func dependencies<G: DirectedGraphProtocol & NeighborEnumeration<Int>>(_ graph: G) {
  let order: [Int]? = graph.topologicalOrder()
  let groups = graph.stronglyConnectedComponents()
  let (dag, componentOf) = graph.condensation()
  let path = dag.longestPath()
  _ = (order, groups, componentOf, path)
}

private func schedule<G: DAGProtocol & NeighborEnumeration<Int>>(_ graph: G) {
  let order = graph.topologicalOrder()
  let vertices: [Int] = order
  let path: [Int] = graph.longestPath()
  _ = (vertices, path)
}

private func orbit(_ graph: some FunctionalGraphProtocol, start: Int) {
  let cycles = graph.cycles()
  let count = graph.reachableCount(from: start)
  _ = (cycles, count)
}

private func examples<R>(_ directed: DirectedGraph<R>, _ dag: DAG, _ next: [Int]) {
  dependencies(directed)
  dependencies(dag)
  schedule(dag)
  orbit(FunctionalGraph(next), start: 0)
  orbit(SuccessorArray(next), start: 0)
  dependencies(SuccessorArray(next))
}

// 連結性は全頂点と隣接先を使う。辺番号が必要な橋の検出とは条件が異なる。
private func connectivity<G: UndirectedGraphProtocol & NeighborEnumeration<Int>>(_ graph: G) {
  let connected: Bool = graph.isConnected
  let components: [[Int]] = graph.connectedComponents()
  _ = (connected, components)
}

private func treeRoutes<G: TreeProtocol & NeighborEnumeration<Int>>(_ tree: G) {
  let diameter: [Int] = tree.diameter()
  let path: [Int] = tree.path(from: 0, to: tree.vertexCount - 1)
  _ = (diameter, path)
}

private func undirectedExamples<R>(_ graph: UndirectedGraph<R>, _ complete: CompleteGraph, _ tree: Tree) {
  connectivity(graph)
  connectivity(complete)
  connectivity(tree)
  treeRoutes(tree)
  if let checked = graph.asTree() { treeRoutes(checked) }
}

// 親配列と根付き木で同じ問い合わせを使う。
private func ancestry<T: RootedTreeProtocol & ParentLookup>(_ tree: T, u: Int, v: Int) {
  let ancestor: Int = tree.lowestCommonAncestor(u, v)
  let distance: Int = tree.distance(from: u, to: v)
  let includes: Bool = tree.isAncestor(ancestor, of: u)
  _ = (distance, includes)
}

// 子をたどれるなら、根付き木でも二分木でも同じ手順で部分木を切り出せる。
private func subtree<T: RootedTreeProtocol & ChildEnumeration>(_ tree: T, at v: Int) -> ArraySlice<Int> {
  tree.preorder()[tree.subtreeRange(of: v)]
}

private func rootedExamples(_ parents: ParentArray, _ tree: RootedTree, _ binary: BinaryTree) {
  ancestry(parents, u: 0, v: parents.root)
  ancestry(tree, u: 0, v: tree.root)
  _ = subtree(tree, at: 0)
  _ = subtree(binary, at: 0)
  _ = binary.inorder()
}
