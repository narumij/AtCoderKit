// (astra) 全頂点の出次数が 1 の有向グラフ（関数グラフ）に対応する。自己ループも扱える。
// (astra) a[v] は頂点 v の唯一の遷移先。頂点番号は 0 始まり。

// MARK: - 関数グラフの閉路

extension Array where Element == Int {
  // (astra) 入次数が 0 の頂点を順に除く。残った頂点は閉路上にある。
  private func peel() -> (order: [Int], indegree: [Int]) {
    var indegree = [Int](repeating: 0, count: count)
    for u in self { indegree[u] += 1 }
    var order = indices.filter { indegree[$0] == 0 }
    var head = 0
    while head < order.count {
      let u = self[order[head]]
      head += 1
      indegree[u] -= 1
      if indegree[u] == 0 { order.append(u) }
    }
    return (order, indegree)
  }

  /// 閉路上の頂点を番号順に返す。時間 O(N)。
  public func cycleVertices() -> [Int] {
    let indegree = peel().indegree
    return indices.filter { indegree[$0] != 0 }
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
    let (order, indegree) = peel()
    var counts = [Int](repeating: 0, count: count)
    for start in indices where indegree[start] != 0 && counts[start] == 0 {
      var length = 1
      var v = self[start]
      while v != start {
        length += 1
        v = self[v]
      }
      repeat {
        counts[v] = length
        v = self[v]
      } while v != start
    }
    // (astra) 除去順を逆にたどると、遷移先の答えが先に確定する。
    for v in order.reversed() { counts[v] = counts[self[v]] + 1 }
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
