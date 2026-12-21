// 根付き木とその森に対応する。各頂点から親をたどると必ず根に着くこと。
// parent[v] は頂点 v の親。根は nil。頂点番号は 0 始まり。

// MARK: - 根付き木の親子関係

extension Array where Element == Int? {
  /// 各頂点の子を番号順に並べる。時間 O(N)。
  public func children() -> [[Int]] {
    var result = [[Int]](repeating: [], count: count)
    for v in indices {
      if let p = self[v] { result[p].append(v) }
    }
    return result
  }
}

// MARK: - 根付き木の経路と深さ

extension Array where Element == Int? {
  /// 頂点から根までの経路を両端込みで返す。時間 O(経路長)。
  public func pathToRoot(from start: Int) -> [Int] {
    var path = [start]
    while let parent = self[path.last!] {
      precondition(path.count < count, "Cycle in parent array")
      path.append(parent)
    }
    return path
  }

  /// 根を深さ 0 として各頂点の深さを返す。親の番号が子より大きくてもよい。時間 O(N)。
  public func depths() -> [Int] {
    let next = children()
    var depth = [Int](repeating: 0, count: count)
    var stack = indices.filter { self[$0] == nil }
    var visited = 0
    while let v = stack.popLast() {
      visited += 1
      for u in next[v] {
        depth[u] = depth[v] + 1
        stack.append(u)
      }
    }
    precondition(visited == count, "Cycle in parent array")
    return depth
  }
}
