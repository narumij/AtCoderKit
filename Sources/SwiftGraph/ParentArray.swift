// (astra) 根付き木とその森に対応する。各頂点から親をたどると必ず根に着くこと。
// (astra) parent[v] は頂点 v の親。根は nil。頂点番号は 0 始まり。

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

// MARK: - 根付き木と森の祖先・距離クエリ

extension Array where Element == Int? {
  /// ダブリング表を一度作り、K 代祖先・最小共通祖先・辺数を求める関数を返す。
  /// 0 代祖先は自身。根を越える場合や別の木に属する場合は nil。
  /// 前処理は時間・空間 O(N log(N + 2))、各問い合わせは時間 O(log(N + 2))。
  public func ancestorQueries() -> (
    ancestor: (Int, Int) -> Int?, lca: (Int, Int) -> Int?, distance: (Int, Int) -> Int?
  ) {
    let depth = depths()
    var levels = [indices.map { self[$0] ?? $0 }]
    var height = depth.max() ?? 0
    while height > 1 {
      let last = levels.last!
      levels.append(last.map { last[$0] })
      height >>= 1
    }

    func ancestor(_ vertex: Int, _ steps: Int) -> Int? {
      guard steps >= 0 && steps <= depth[vertex] else { return nil }
      var v = vertex
      var k = steps
      while k > 0 {
        v = levels[k.trailingZeroBitCount][v]
        k &= k - 1
      }
      return v
    }

    func lca(_ a: Int, _ b: Int) -> Int? {
      let d = Swift.min(depth[a], depth[b])
      var u = ancestor(a, depth[a] - d)!
      var v = ancestor(b, depth[b] - d)!
      if u == v { return u }
      for level in levels.reversed() where level[u] != level[v] {
        u = level[u]
        v = level[v]
      }
      return levels[0][u] == levels[0][v] ? levels[0][u] : nil
    }

    func distance(_ a: Int, _ b: Int) -> Int? {
      lca(a, b).map { depth[a] + depth[b] - 2 * depth[$0] }
    }
    return (ancestor, lca, distance)
  }
}
