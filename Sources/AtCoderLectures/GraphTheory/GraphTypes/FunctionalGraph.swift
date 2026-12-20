import AlgorithmsExtra

/// 各頂点からちょうど一本の辺が出るグラフ。
struct FunctionalGraph {
  private let next: SuccessorArray

  /// 各頂点から一歩進んだ先を指定する。
  init(_ next: [Int]) { self.init(from: SuccessorArray(next)) }

  /// 一歩進んだ先を返す。
  func successor(of vertex: Int) -> Int { next.successor(of: vertex) }

  /// 非負の指定歩数だけ進んだ先を返す。0 歩なら元の頂点を返す。
  func successor(of vertex: Int, steps: Int) -> Int { next.successor(of: vertex, steps: steps) }

  /// 初めて到達するまでの歩数を返す。到達不能なら nil を返す。
  func distance(from start: Int, to goal: Int) -> Int? {
    let (prefix, cycle) = orbit(from: start)
    return prefix.firstIndex(of: goal) ?? cycle.firstIndex(of: goal).map { prefix.count + $0 }
  }
}

// MARK: - 表現からの構築

extension FunctionalGraph {
  /// 各頂点の遷移先をそのまま使う。
  init(from next: SuccessorArray) { self.next = next }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from edges: EdgeList) { self.init(from: edges.adjacency(directed: true)) }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from list: AdjacencyList) {
    guard let a = list.rows.compactCollect({ $0.count == 1 ? $0.first : nil }) else { return nil }
    self.init(a)
  }
}

extension FunctionalGraph: FunctionalGraphProtocol, NeighborEnumeration {
  /// 遷移先配列の要素数を返す。
  var vertexCount: Int { next.vertexCount }

  /// 唯一の遷移先を一要素の列として返す。
  func neighbors(of vertex: Int) -> CollectionOfOne<Int> { CollectionOfOne(successor(of: vertex)) }
}
