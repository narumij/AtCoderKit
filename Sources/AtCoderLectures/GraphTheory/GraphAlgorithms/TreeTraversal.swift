extension RootedTreeProtocol where Self: ChildEnumeration {
  /// 子がいないかを返す。
  public func isLeaf(_ vertex: Int) -> Bool { !children(of: vertex).contains { _ in true } }

  /// 指定した頂点からその下の最も遠い葉までの辺数を返す。
  public func height(of vertex: Int) -> Int {
    var stack = [(vertex, 0)]
    var h = 0
    while let (v, d) = stack.popLast() {
      h = max(h, d)
      for u in children(of: v) { stack.append((u, d + 1)) }
    }
    return h
  }

  /// 指定した頂点自身を含む部分木の頂点数を返す。
  public func subtreeSize(of vertex: Int) -> Int {
    var stack = [vertex]
    var n = 0
    while let v = stack.popLast() {
      n += 1
      stack.append(contentsOf: children(of: v))
    }
    return n
  }

  /// 深さ優先で各頂点に入った順に返す。
  public func preorder() -> [Int] {
    var stack = [root]
    var result = [Int]()
    while let v = stack.popLast() {
      result.append(v)
      stack.append(contentsOf: children(of: v).reversed())
    }
    return result
  }

  /// 深さ優先で各頂点から帰る順に返す。
  public func postorder() -> [Int] {
    var stack = [root]
    var result = [Int]()
    while let v = stack.popLast() {
      result.append(v)
      stack.append(contentsOf: children(of: v))
    }
    result.reverse()
    return result
  }

  /// 行きがけ順の配列で、自身を含む部分木に対応する添字範囲を返す。
  public func subtreeRange(of vertex: Int) -> Range<Int> {
    var stack = [root]
    var first = 0
    while let v = stack.popLast() {
      if v == vertex { return first..<(first + subtreeSize(of: v)) }
      first += 1
      stack.append(contentsOf: children(of: v).reversed())
    }
    preconditionFailure("Vertex is not in the tree")
  }

  /// 深さの浅い順に、各段を左から右へたどる。
  public func levelOrder() -> [Int] {
    var q = [root]
    var i = 0
    while i < q.count {
      let v = q[i]
      i += 1
      q.append(contentsOf: children(of: v))
    }
    return q
  }
}
