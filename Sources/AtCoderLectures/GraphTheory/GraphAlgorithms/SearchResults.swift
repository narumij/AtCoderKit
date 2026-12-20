public struct BFSResult {
  /// 始点から各頂点への最小辺数を返す。到達できない頂点は nil とする。
  public let distances: [Int?]
  public let parents: [Int?]

  @usableFromInline
  init(distances: [Int?], parents: [Int?]) {
    self.distances = distances
    self.parents = parents
  }

  /// 始点と終点を含む最短経路を一本返す。到達できなければ nil を返す。
  @inlinable
  public func path(to goal: Int) -> [Int]? {
    guard distances[goal] != nil else { return nil }
    return restored(goal, parents)
  }
}

public struct DijkstraResult<Weight> {
  /// 始点から各頂点への最小コストを返す。到達できない頂点は nil とする。
  public let distances: [Weight?]
  public let parents: [Int?]

  /// 始点と終点を含む最小コストの経路を一本返す。到達できなければ nil を返す。
  public func path(to goal: Int) -> [Int]? {
    guard distances[goal] != nil else { return nil }
    return restored(goal, parents)
  }
}

/// 親配列をたどり、根から end までの経路を返す。親が nil ならその頂点を根とする。
/// end とたどる親は有効な添字で、親の列は循環せず nil に到達すること。
@inlinable
public func restored(_ end: Int, _ parents: [Int?]) -> [Int] {
  var p = [end]
  while let v = parents[p.last!] { p.append(v) }
  return p.reversed()
}
