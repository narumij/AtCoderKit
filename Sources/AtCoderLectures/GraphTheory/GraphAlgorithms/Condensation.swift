extension DirectedGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 強連結成分を一頂点に縮約し、元の頂点から縮約後の頂点への対応も返す。
  func condensation() -> (graph: DAG, componentOf: [Int]) { fatalError() }
}
