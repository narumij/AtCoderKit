/// 親配列。添字を頂点番号とする。
struct ParentArray {
  /// 根の位置を nil とし、他の位置には親の頂点番号を置く。
  init(_ parents: [Int?]) { fatalError() }
}

extension ParentArray: ParentLookup {
  var vertexCount: Int { fatalError() }

  func parent(of vertex: Int) -> Int? { fatalError() }
}

extension ParentArray: RootedTreeProtocol {
  /// 親が nil の頂点を返す。
  var root: Int { fatalError() }
}
