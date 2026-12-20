/// 遷移先配列。各頂点から出る辺は一本に限る。
struct SuccessorArray {
  /// 添字を始点、値を終点とする。
  init(_ next: [Int]) { fatalError() }
}

extension SuccessorArray: SuccessorLookup, NeighborEnumeration {
  var vertexCount: Int { fatalError() }

  func successor(of vertex: Int) -> Int { fatalError() }

  /// 唯一の遷移先を一要素の列として返す。
  func neighbors(of vertex: Int) -> CollectionOfOne<Int> { fatalError() }
}

extension SuccessorArray: FunctionalGraphProtocol {}
