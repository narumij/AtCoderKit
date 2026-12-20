/// 親配列。添字を頂点番号とする。
public struct ParentArray {
  public let parents: [Int?]
  public let root: Int

  /// 根の位置を nil とし、他の位置には親の頂点番号を置く。
  public init(_ parents: [Int?]) {
    guard let root = parents.firstIndex(of: nil) else { preconditionFailure("Missing root") }
    self.parents = parents
    self.root = root
    var seen = Array(repeating: -1, count: parents.count)
    seen[root] = root
    for v in parents.indices where seen[v] == -1 {
      var u = v
      while seen[u] == -1 {
        seen[u] = v
        guard let p = parents[u] else { preconditionFailure("Multiple roots") }
        u = p
      }
      precondition(seen[u] != v, "Cycle in parent array")
    }
  }
}

extension ParentArray: ParentLookup {
  public var vertexCount: Int { parents.count }

  public func parent(of vertex: Int) -> Int? { parents[vertex] }
}

extension ParentArray: RootedTreeProtocol {}
