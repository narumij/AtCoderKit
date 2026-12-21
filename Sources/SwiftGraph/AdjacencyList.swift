// 重みなしの有向・無向グラフに対応する。無向辺は両方向に登録する。
// g[v] は頂点 v から一歩で進める頂点の列。頂点番号は 0 始まり。

import AtCoder

// MARK: - 有向グラフから ACL の SCCGraph へ

extension Array where Element == [Int] {
  /// 各行を出辺として登録する。空の行も頂点に含める。時間 O(V + E)。
  public func sccGraph() -> SCCGraph {
    var graph = SCCGraph(count)
    for v in indices {
      for u in self[v] { graph.add_edge(v, u) }
    }
    return graph
  }
}

// MARK: - 無向グラフから ACL の DSU へ

extension Array where Element == [Int] {
  /// 各辺の両端を併合する。有向辺を渡すと向きを無視した連結性が得られる。時間 O(V + E α(V))。
  public func dsu() -> DSU {
    var sets = DSU(count)
    for v in indices {
      for u in self[v] { _ = sets.merge(v, u) }
    }
    return sets
  }
}

// MARK: - 有向・無向グラフの幅優先探索

extension Array where Element == [Int] {
  /// 幅優先探索で始点からの最短距離を返す。到達不能なら nil。時間 O(V + E)。
  public func distances(from start: Int) -> [Int?] {
    distances(fromAnyOf: [start])
  }

  /// 最寄りの始点からの距離を返す。始点がなければ全頂点が nil。時間 O(V + E + 始点数)。
  public func distances(fromAnyOf starts: some Sequence<Int>) -> [Int?] {
    var distance = [Int?](repeating: nil, count: count)
    var queue = [Int]()
    for v in starts where distance[v] == nil {
      distance[v] = 0
      queue.append(v)
    }
    var head = 0
    while head < queue.count {
      let v = queue[head]
      head += 1
      for u in self[v] where distance[u] == nil {
        distance[u] = distance[v]! + 1
        queue.append(u)
      }
    }
    return distance
  }

  /// 最短経路を一本復元するための親配列を返す。始点と未到達の頂点は nil。時間 O(V + E)。
  public func breadthFirstParents(from start: Int) -> [Int?] {
    var parent = [Int?](repeating: nil, count: count)
    var queue = [start]
    var head = 0
    while head < queue.count {
      let v = queue[head]
      head += 1
      for u in self[v] where u != start && parent[u] == nil {
        parent[u] = v
        queue.append(u)
      }
    }
    return parent
  }

  /// 各頂点への最短経路数を正の modulus で割った余りを返す。多重辺は区別する。時間 O(V + E)。
  public func shortestPathCounts(from start: Int, modulus: Int) -> [Int] {
    precondition(modulus > 0)
    var ways = [Int](repeating: 0, count: count)
    ways[start] = 1 % modulus
    var d = [Int](repeating: -1, count: count)
    d[start] = 0
    var queue = [start]
    var head = 0
    while head < queue.count {
      let v = queue[head]
      head += 1
      for u in self[v] {
        if d[u] == -1 {
          d[u] = d[v] + 1
          queue.append(u)
        }
        if d[u] == d[v] + 1 {
          ways[u] = Int((UInt(ways[u]) + UInt(ways[v])) % UInt(modulus))
        }
      }
    }
    return ways
  }
}

// MARK: - 有向・無向グラフの深さ優先探索（木の部分木区間）

extension Array where Element == [Int] {
  /// 深さ優先探索の訪問順と、各頂点の部分木が占める半開区間を返す。未到達なら nil。時間 O(V + E)。
  public func depthFirstOrder(from start: Int) -> (order: [Int], ranges: [Range<Int>?]) {
    var order = [Int]()
    var ranges = [Range<Int>?](repeating: nil, count: count)
    depthFirstTraversal(
      from: start,
      onEnter: { v in
        ranges[v] = order.count..<order.count
        order.append(v)
      },
      onExit: { v in ranges[v] = ranges[v]!.lowerBound..<order.count }
    )
    return (order, ranges)
  }

  /// 隣接順に深さ優先探索し、初訪問時と全ての隣接先を調べ終えた時に一度ずつ呼ぶ。時間 O(V + E)。
  public func depthFirstTraversal(
    from start: Int, onEnter: (Int) -> Void, onExit: (Int) -> Void
  ) {
    var seen = [Bool](repeating: false, count: count)
    seen[start] = true
    onEnter(start)
    var stack = [(vertex: start, index: 0)]
    while let (v, i) = stack.popLast() {
      if i == self[v].count {
        onExit(v)
        continue
      }
      stack.append((v, i + 1))
      let u = self[v][i]
      if seen[u] { continue }
      seen[u] = true
      onEnter(u)
      stack.append((u, 0))
    }
  }
}

// MARK: - 無向グラフの二部判定と彩色

extension Array where Element == [Int] {
  /// 無向グラフを連結成分ごとに二色に塗り分ける。二部グラフでなければ nil。時間 O(V + E)。
  public func bipartitions() -> [(left: [Int], right: [Int])]? {
    var color = [Bool?](repeating: nil, count: count)
    var result = [(left: [Int], right: [Int])]()
    for root in indices where color[root] == nil {
      var left = [Int](), right = [Int]()
      var stack = [root]
      color[root] = false
      while let v = stack.popLast() {
        let side = color[v]!
        if side { right.append(v) } else { left.append(v) }
        for u in self[v] {
          if color[u] == side { return nil }
          if color[u] == nil {
            color[u] = !side
            stack.append(u)
          }
        }
      }
      result.append((left, right))
    }
    return result
  }
}

// MARK: - 有向グラフの閉路判定と DAG のトポロジカルソート

extension Array where Element == [Int] {
  /// 有向グラフのトポロジカル順序を返す。閉路があれば nil。時間 O(V + E)。
  public func topologicalOrder() -> [Int]? {
    var degree = [Int](repeating: 0, count: count)
    for row in self {
      for u in row { degree[u] += 1 }
    }
    var order = indices.filter { degree[$0] == 0 }
    var head = 0
    while head < order.count {
      let v = order[head]
      head += 1
      for u in self[v] {
        degree[u] -= 1
        if degree[u] == 0 { order.append(u) }
      }
    }
    return order.count == count ? order : nil
  }

  /// 入次数 0 の頂点から常に最小の番号を選ぶ。閉路があれば nil。時間 O(E + V log(V + 1))。
  public func lexicographicallyFirstTopologicalOrder() -> [Int]? {
    var degree = [Int](repeating: 0, count: count)
    for row in self {
      for u in row { degree[u] += 1 }
    }
    var heap = indices.filter { degree[$0] == 0 }
    var order = [Int]()
    while !heap.isEmpty {
      heap.swapAt(0, heap.count - 1)
      let v = heap.removeLast()
      var i = 0
      while 2 * i + 1 < heap.count {
        var child = 2 * i + 1
        if child + 1 < heap.count && heap[child + 1] < heap[child] { child += 1 }
        if heap[i] <= heap[child] { break }
        heap.swapAt(i, child)
        i = child
      }
      order.append(v)
      for u in self[v] {
        degree[u] -= 1
        guard degree[u] == 0 else { continue }
        i = heap.count
        heap.append(u)
        while i > 0 && heap[(i - 1) / 2] > u {
          heap.swapAt((i - 1) / 2, i)
          i = (i - 1) / 2
        }
      }
    }
    return order.count == count ? order : nil
  }
}

// MARK: - 有向・無向グラフの単純路

extension Array where Element == [Int] {
  /// 始点を含む単純路を隣接順に列挙する。終点を省くと始点だけの経路から順に全て渡す。
  /// maxEdges は辺数の上限。visit が false を返すと列挙全体を終了する。多重辺は別々に数える。
  /// 時間は O(V + 探索中に調べた延べ辺数 + visit の総処理時間)。経路数は階乗規模になり得る。
  public func forEachSimplePath(
    from start: Int, to goal: Int? = nil, maxEdges: Int = .max,
    _ visit: ([Int]) throws -> Bool
  ) rethrows {
    precondition(maxEdges >= 0)
    var used = [Bool](repeating: false, count: count)
    var path = [start]
    var next = [0]
    used[start] = true
    while let v = path.last {
      let depth = path.count - 1
      let i = next[depth]
      if i == 0 && (goal == nil || v == goal) {
        guard try visit(path) else { return }
      }
      if v == goal || depth == maxEdges || i == self[v].count {
        used[v] = false
        path.removeLast()
        next.removeLast()
        continue
      }
      next[depth] += 1
      let u = self[v][i]
      if used[u] { continue }
      used[u] = true
      path.append(u)
      next.append(0)
    }
  }
}

// MARK: - 有向・無向グラフの到達可能性

extension Array where Element == [Int] {
  /// 始点を追加し、そこから到達できる頂点を true にする。グラフを固定し、全て false から使い始める。
  /// 既に到達済みの頂点は再探索しない。Q 回の呼び出しで合計時間 O(V + E + Q)。
  public func markReachable(from start: Int, in reached: inout [Bool]) {
    precondition(reached.count == count)
    guard !reached[start] else { return }
    reached[start] = true
    var stack = [start]
    while let v = stack.popLast() {
      for u in self[v] where !reached[u] {
        reached[u] = true
        stack.append(u)
      }
    }
  }
}

// MARK: - 有向・無向グラフの幅優先順

extension Array where Element == [Int] {
  /// 始点を含め、距離 maxDepth 以内の頂点を幅優先順に返す。境界の先は探索しない。
  /// 期待時間は訪問頂点数と調べた辺数の和に比例し、全頂点分の初期化を行わない。
  public func breadthFirstOrder(from start: Int, maxDepth: Int = .max) -> [Int] {
    precondition(maxDepth >= 0)
    var seen: Set<Int> = [start]
    var order = [start]
    var head = 0
    var depth = 0
    while head < order.count && depth < maxDepth {
      let end = order.count
      while head < end {
        let v = order[head]
        head += 1
        for u in self[v] where seen.insert(u).inserted { order.append(u) }
      }
      depth += 1
    }
    return order
  }
}

// MARK: - 有向グラフの後退解析

extension Array where Element == [Int] {
  /// 交互に一辺進み、動けない側が負けるゲームで、手番側の勝ちは true、負けは false、引き分けは nil。時間 O(V + E)。
  public func winningStates() -> [Bool?] {
    var reverse = [[Int]](repeating: [], count: count)
    for v in indices {
      for u in self[v] { reverse[u].append(v) }
    }
    var remaining = map(\.count)
    var result = [Bool?](repeating: nil, count: count)
    var stack = indices.filter { remaining[$0] == 0 }
    for v in stack { result[v] = false }
    while let v = stack.popLast() {
      for u in reverse[v] where result[u] == nil {
        remaining[u] -= 1
        if result[v] == false || remaining[u] == 0 {
          result[u] = result[v] == false
          stack.append(u)
        }
      }
    }
    return result
  }
}

// MARK: - 隣接頂点の集計

extension Array where Element == [Int] {
  /// 各頂点について出辺の行き先の値を合計する。多重辺は本数分加算する。時間 O(V + E)。
  public func neighborSums<Value: AdditiveArithmetic>(_ values: [Value]) -> [Value] {
    precondition(values.count == count)
    return map { row in row.reduce(Value.zero) { $0 + values[$1] } }
  }
}

// MARK: - 無向木の全方位の距離和

extension Array where Element == [Int] {
  /// 各始点からの辺数に到着先の頂点重みを掛けて合計する。連結な木を渡す。時間 O(V)。
  public func distanceSums(vertexWeights: [Int]) -> [Int] {
    precondition(vertexWeights.count == count)
    guard !isEmpty else { return [] }
    let parent = breadthFirstParents(from: 0)
    let order = breadthFirstOrder(from: 0)
    var mass = vertexWeights
    var sums = [Int](repeating: 0, count: count)
    for v in order.dropFirst().reversed() {
      mass[parent[v]!] += mass[v]
      sums[0] += mass[v]
    }
    // 根を子へ移すと、子の部分木だけ一歩近づき、残りは一歩遠ざかる。
    for v in order.dropFirst() {
      sums[v] = sums[parent[v]!] + (mass[0] - mass[v]) - mass[v]
    }
    return sums
  }
}

// MARK: - 無向グラフの奇閉路

extension Array where Element == [Int] {
  /// 奇閉路を頂点順に一つ返す。先頭は末尾に重ねない。二部グラフなら nil。時間 O(V + E)。
  public func oddCycle() -> [Int]? {
    var depth = [Int](repeating: -1, count: count)
    var parent = [Int](repeating: -1, count: count)
    for root in indices where depth[root] == -1 {
      depth[root] = 0
      var queue = [root]
      var head = 0
      while head < queue.count {
        let v = queue[head]
        head += 1
        for u in self[v] {
          if depth[u] == -1 {
            depth[u] = depth[v] + 1
            parent[u] = v
            queue.append(u)
          } else if depth[u] == depth[v] {
            var a = u, b = v
            var left = [Int](), right = [Int]()
            while a != b {
              left.append(a)
              right.append(b)
              a = parent[a]
              b = parent[b]
            }
            return left + [a] + right.reversed()
          }
        }
      }
    }
    return nil
  }
}

// MARK: - 無向グラフの頂点除去

extension Array where Element == [Int] {
  /// 残っている隣接頂点の重みの合計が limit 以下の頂点を順に除き、除去順を返す。
  /// 頂点重みは非負とする。全て 1 なら次数による除去になる。時間 O(V + E)。
  public func removalOrder(vertexWeights: [Int], atMost limit: Int) -> [Int] {
    var sums = neighborSums(vertexWeights)
    var order = indices.filter { sums[$0] <= limit }
    var head = 0
    while head < order.count {
      let v = order[head]
      head += 1
      for u in self[v] where sums[u] > limit {
        sums[u] -= vertexWeights[v]
        if sums[u] <= limit { order.append(u) }
      }
    }
    return order
  }
}
