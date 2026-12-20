/// 遷移先配列。各頂点から出る辺は一本に限る。
public struct SuccessorArray {
  private let next: [Int]

  /// 添字を始点、値を終点とする。
  /// - Precondition: 各遷移先は 0..<next.count の範囲にある。
  public init(_ next: [Int]) {
    precondition(next.allSatisfy { next.indices.contains($0) })
    self.next = next
  }
}

extension SuccessorArray: SuccessorLookup, NeighborEnumeration {
  public var vertexCount: Int { next.count }

  public func successor(of vertex: Int) -> Int { next[vertex] }

  /// 唯一の遷移先を一要素の列として返す。
  public func neighbors(of vertex: Int) -> CollectionOfOne<Int> { CollectionOfOne(next[vertex]) }
}

extension SuccessorArray: FunctionalGraphProtocol {}
