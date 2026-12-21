// 全頂点の出次数が 1 の有向グラフ（関数グラフ）に対応する。自己ループも扱える。
// a[v] は頂点 v の唯一の遷移先。頂点番号は 0 始まり。

import AtCoder

// MARK: - 関数グラフから ACL の SCCGraph へ

extension Array where Element == Int {
  /// 各頂点から遷移先への辺を一本ずつ登録する。時間 O(N)。
  public func sccGraph() -> SCCGraph {
    var graph = SCCGraph(count)
    for v in indices { graph.add_edge(v, self[v]) }
    return graph
  }
}

// MARK: - 関数グラフの閉路

extension Array where Element == Int {
  private func componentsInTopologicalOrder() -> [[Int]] {
    guard !isEmpty else { return [] }
    return sccGraph().scc()
  }

  /// 閉路上の頂点を番号順に返す。時間 O(N)。
  public func cycleVertices() -> [Int] {
    var onCycle = [Bool](repeating: false, count: count)
    for group in componentsInTopologicalOrder() {
      for v in group { onCycle[v] = group.count > 1 || self[v] == v }
    }
    return indices.filter { onCycle[$0] }
  }

  /// 各閉路を最小の頂点から遷移順に一周する。始点は末尾に重ねない。時間 O(N)。
  public func cycles() -> [[Int]] {
    var seen = [Bool](repeating: false, count: count)
    var result = [[Int]]()
    for start in cycleVertices() where !seen[start] {
      var cycle = [Int]()
      var v = start
      repeat {
        seen[v] = true
        cycle.append(v)
        v = self[v]
      } while v != start
      result.append(cycle)
    }
    return result
  }
}

// MARK: - 関数グラフの K 歩先と到達可能な頂点数

extension Array where Element == Int {
  /// start から k 歩進む。再訪したら閉路の周回分を飛ばす。時間 O(min(N, k) + 1)（期待値）。
  public func successor(of start: Int, steps k: Int) -> Int {
    precondition(indices.contains(start) && k >= 0)
    var first = [Int: Int]()
    var path = [Int]()
    var v = start
    while path.count < k {
      if let i = first[v] {
        return path[i + (k - i) % (path.count - i)]
      }
      first[v] = path.count
      path.append(v)
      v = self[v]
    }
    return v
  }

  /// 各頂点から到達可能な頂点数を、自身を含めて返す。時間 O(N)。
  public func reachableCounts() -> [Int] {
    var counts = [Int](repeating: 0, count: count)
    // 閉路では成分の大きさ、閉路の手前では遷移先の答えに自分を足す。
    for group in componentsInTopologicalOrder().reversed() {
      for v in group {
        counts[v] = (group.count > 1 || self[v] == v) ? group.count : 1 + counts[self[v]]
      }
    }
    return counts
  }
}

// MARK: - 関数グラフの周期と一括移動

extension Array where Element == Int {
  /// start から訪問順に、閉路に入る前の頂点と閉路一周分を返す。時間 O(N)。
  public func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) {
    var first = [Int](repeating: -1, count: count)
    var path = [Int]()
    var v = start
    while first[v] == -1 {
      first[v] = path.count
      path.append(v)
      v = self[v]
    }
    return (Array(path[..<first[v]]), Array(path[first[v]...]))
  }

  /// 全頂点からそれぞれ k 歩進んだ行き先を頂点順に返す。時間 O(N log(k + 2))、補助空間 O(N)。
  public func successors(steps k: Int) -> [Int] {
    precondition(k >= 0)
    var result = Array(indices)
    var jump = self
    var remaining = k
    while remaining > 0 {
      if remaining & 1 == 1 { result = result.map { jump[$0] } }
      remaining >>= 1
      if remaining > 0 { jump = jump.map { jump[$0] } }
    }
    return result
  }
}
