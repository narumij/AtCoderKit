/// 隣接先を必要なときに列挙する関数。
public struct NeighborFunction<Vertex: Hashable> {
  private let next: (Vertex) -> [Vertex]

  /// 頂点から一歩で移れる頂点を返す関数を受け取る。
  public init(_ neighbors: @escaping (Vertex) -> [Vertex]) { self.next = neighbors }
}

extension NeighborFunction: NeighborEnumeration {
  public func neighbors(of vertex: Vertex) -> [Vertex] { next(vertex) }
}
