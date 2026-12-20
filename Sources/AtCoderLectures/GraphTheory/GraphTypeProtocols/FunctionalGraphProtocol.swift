/// 各頂点から出る辺がちょうど一本の有向グラフ。
protocol FunctionalGraphProtocol: DirectedGraphProtocol, SuccessorLookup {}

extension FunctionalGraphProtocol {
  /// 始点自身を含め、訪問できる異なる頂点数を返す。
  func reachableCount(from start: Int) -> Int { fatalError() }
}

// cycles、orbit、歩数指定の successor は SuccessorLookup から得る。
extension SuccessorArray: FunctionalGraphProtocol {}

extension FunctionalGraph: FunctionalGraphProtocol, NeighborEnumeration {
  /// 遷移先配列の要素数を返す。
  var vertexCount: Int { fatalError() }

  /// 唯一の遷移先を一要素の列として返す。
  func neighbors(of vertex: Int) -> CollectionOfOne<Int> { CollectionOfOne(successor(of: vertex)) }
}
