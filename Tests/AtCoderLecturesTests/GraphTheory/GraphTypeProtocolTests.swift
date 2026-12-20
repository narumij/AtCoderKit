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

private func examples(_ directed: DirectedGraph, _ dag: DAG, _ next: [Int]) {
  dependencies(directed)
  dependencies(dag)
  schedule(dag)
  orbit(FunctionalGraph(next), start: 0)
  orbit(SuccessorArray(next), start: 0)
  dependencies(SuccessorArray(next))
}
