/// 隣接先を必要なときに列挙する関数。
struct NeighborFunction<Vertex: Hashable> {
  private let next: (Vertex) -> [Vertex]

  /// 頂点から一歩で移れる頂点を返す関数を受け取る。
  init(_ neighbors: @escaping (Vertex) -> [Vertex]) { self.next = neighbors }
}

extension NeighborFunction: NeighborEnumeration {
  func neighbors(of vertex: Vertex) -> [Vertex] { next(vertex) }
}
