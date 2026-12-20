@usableFromInline
struct BFSResult {
  /// 始点から各頂点への最小辺数を返す。到達できない頂点は nil とする。
  @usableFromInline let distances: [Int?]
  @usableFromInline let parents: [Int?]

  @usableFromInline
  init(distances: [Int?], parents: [Int?]) {
    self.distances = distances
    self.parents = parents
  }

  /// 始点と終点を含む最短経路を一本返す。到達できなければ nil を返す。
  @inlinable
  func path(to goal: Int) -> [Int]? {
    guard distances[goal] != nil else { return nil }
    return restored(goal, parents)
  }
}

public struct DijkstraResult<Weight> {
  /// 始点から各頂点への最小コストを返す。到達できない頂点は nil とする。
  public let distances: [Weight?]
  let parents: [Int?]

  /// 始点と終点を含む最小コストの経路を一本返す。到達できなければ nil を返す。
  public func path(to goal: Int) -> [Int]? {
    guard distances[goal] != nil else { return nil }
    return restored(goal, parents)
  }
}

@usableFromInline
func restored(_ end: Int, _ parents: [Int?]) -> [Int] {
  var p = [end]
  while let v = parents[p.last!] { p.append(v) }
  return p.reversed()
}
