import AlgorithmsExtra

/// 各頂点からちょうど一本の辺が出るグラフ。
public struct FunctionalGraph {
  private let next: SuccessorArray

  /// 各頂点から一歩進んだ先を指定する。
  public init(_ next: [Int]) { self.init(from: SuccessorArray(next)) }

  /// 一歩進んだ先を返す。
  public func successor(of vertex: Int) -> Int { next.successor(of: vertex) }

  /// 初めて到達するまでの歩数を返す。到達不能なら nil を返す。
  public func distance(from start: Int, to goal: Int) -> Int? {
    var seen = Set<Int>()
    var v = start
    while v != goal {
      guard seen.insert(v).inserted else { return nil }
      v = successor(of: v)
    }
    return seen.count
  }
}

// MARK: - 表現からの構築

extension FunctionalGraph {
  /// 各頂点の遷移先をそのまま使う。
  public init(from next: SuccessorArray) { self.next = next }

  /// 出次数が 1 でない頂点があれば nil を返す。
  public init?(from edges: EdgeList) {
    guard edges.edges.count == edges.vertexCount else { return nil }
    // (astra) 辺数が頂点数と等しいので、出発点に重複がなければ全頂点が一度ずつ現れる。
    var next = Array(repeating: -1, count: edges.vertexCount)
    for (v, u) in edges.edges {
      guard next[v] == -1 else { return nil }
      next[v] = u
    }
    self.init(next)
  }

  /// 出次数が 1 でない頂点があれば nil を返す。
  public init?(from list: AdjacencyList) {
    guard let a = list.rows.maybeCollect({ $0.count == 1 ? $0.first : nil }) else { return nil }
    self.init(a)
  }
}

extension FunctionalGraph: FunctionalGraphProtocol, NeighborEnumeration {
  /// 遷移先配列の要素数を返す。
  public var vertexCount: Int { next.vertexCount }

  /// 唯一の遷移先を一要素の列として返す。
  public func neighbors(of vertex: Int) -> CollectionOfOne<Int> { CollectionOfOne(successor(of: vertex)) }
}
