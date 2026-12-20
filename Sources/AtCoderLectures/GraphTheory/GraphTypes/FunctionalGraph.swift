/// 各頂点からちょうど一本の辺が出るグラフ。
struct FunctionalGraph {
  private let next: SuccessorArray

  /// 各頂点から一歩進んだ先を指定する。
  init(_ next: [Int]) { self.init(from: SuccessorArray(next)) }

  /// 一歩進んだ先を返す。
  func successor(of vertex: Int) -> Int { next.successor(of: vertex) }

  /// 非負の指定歩数だけ進んだ先を返す。0 歩なら元の頂点を返す。
  func successor(of vertex: Int, steps: Int) -> Int { fatalError() }

  /// 初めて到達するまでの歩数を返す。到達不能なら nil を返す。
  func distance(from start: Int, to goal: Int) -> Int? { fatalError() }
}

// MARK: - 表現からの構築

extension FunctionalGraph {
  /// 各頂点の遷移先をそのまま使う。
  init(from next: SuccessorArray) { self.next = next }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from list: AdjacencyList) { fatalError() }
}

extension FunctionalGraph: FunctionalGraphProtocol, NeighborEnumeration {
  /// 遷移先配列の要素数を返す。
  var vertexCount: Int { next.vertexCount }

  /// 唯一の遷移先を一要素の列として返す。
  func neighbors(of vertex: Int) -> CollectionOfOne<Int> { CollectionOfOne(successor(of: vertex)) }
}
