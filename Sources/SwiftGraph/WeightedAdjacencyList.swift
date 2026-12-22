// (astra) 重み付きの有向・無向グラフに対応する。無向辺は両方向に登録する。
// (astra) g[v] は (行き先, 重み) の列。頂点番号は 0 始まり。

// MARK: - 非負重みグラフの単一始点最短距離

extension Array {
  /// ダイクストラ法で始点からの最短距離を返す。到達不能なら nil。
  /// 重みは非負で、途中の和は Weight に収まること。時間 O(V + E log(E + 2))。
  public func distances<Weight: AdditiveArithmetic & Comparable>(from start: Int) -> [Weight?]
  where Element == [(Int, Weight)] {
    distances(from: start, initial: .zero, arrival: +)
  }
}

/// ダイクストラ法で求めた始点からの距離と最短経路木
public struct WeightedShortestPaths<Weight> {
  /// 始点からの最短距離。到達不能なら nil。
  public let distances: [Weight?]
  /// 最短経路上の直前の頂点。始点と未到達の頂点は nil。
  public let parents: [Int?]

  /// 始点と終点を含む最短経路の一つ。到達不能なら nil。時間 O(経路長)。
  public func path(to goal: Int) -> [Int]? {
    guard distances[goal] != nil else { return nil }
    var path = [goal]
    while let parent = parents[path.last!] { path.append(parent) }
    return path.reversed()
  }
}

extension Array {
  /// 非負の重みのグラフで始点からの最短距離と親を求める。時間 O(V + E log(E + 2))。
  /// 距離だけが必要な場合は distances(from:) で親配列の確保を省ける。
  public func shortestPaths<Weight: AdditiveArithmetic & Comparable>(
    from start: Int
  ) -> WeightedShortestPaths<Weight> where Element == [(Int, Weight)] {
    var parents = [Int?](repeating: nil, count: count)
    let distances = distances(fromAnyOf: [(start, Weight.zero)], arrival: +) { v, u in
      parents[u] = v
    }
    return WeightedShortestPaths(distances: distances, parents: parents)
  }
}

// MARK: - 時刻依存グラフの最早到着時刻

extension Array {
  /// 到着時刻と辺の情報から次の到着時刻を求める。時間 O(V + E log(E + 2))。
  /// 各辺で到着時刻は出発時刻以上とし、出発を遅らせても到着が早まらないこと。
  public func distances<Edge, Cost: Comparable>(
    from start: Int, initial: Cost, arrival: (Cost, Edge) -> Cost
  ) -> [Cost?] where Element == [(Int, Edge)] {
    distances(fromAnyOf: [(start, initial)], arrival: arrival)
  }
}

// MARK: - 非負重みグラフの多始点最短距離

extension Array {
  /// (始点, 初期費用) ごとに出発して到達できる最小費用を返す。重みは非負。途中の和は Weight に収める。
  /// 始点数を S とすると時間 O(V + (E + S) log(E + S + 2))。
  public func distances<Weight: AdditiveArithmetic & Comparable>(
    fromAnyOf starts: some Sequence<(Int, Weight)>
  ) -> [Weight?] where Element == [(Int, Weight)] {
    distances(fromAnyOf: starts, arrival: +)
  }

  /// 始点ごとに初期時刻を指定する。各辺の到着時刻は出発時刻以上かつ出発時刻に対して単調非減少とする。
  /// 始点数を S とすると時間 O(V + (E + S) log(E + S + 2))。
  public func distances<Edge, Cost: Comparable>(
    fromAnyOf starts: some Sequence<(Int, Cost)>, arrival: (Cost, Edge) -> Cost
  ) -> [Cost?] where Element == [(Int, Edge)] {
    distances(fromAnyOf: starts, arrival: arrival, onRelax: { _, _ in })
  }

  private func distances<Edge, Cost: Comparable>(
    fromAnyOf starts: some Sequence<(Int, Cost)>, arrival: (Cost, Edge) -> Cost,
    onRelax: (Int, Int) -> Void
  ) -> [Cost?] where Element == [(Int, Edge)] {
    var distance = [Cost?](repeating: nil, count: count)
    var heap = [(Int, Cost)]()

    func push(_ v: Int, _ cost: Cost) {
      var i = heap.count
      heap.append((v, cost))
      while i > 0 {
        let parent = (i - 1) / 2
        if heap[parent].1 <= cost { break }
        heap.swapAt(parent, i)
        i = parent
      }
    }

    func pop() -> (Int, Cost) {
      heap.swapAt(0, heap.count - 1)
      let minimum = heap.removeLast()
      var i = 0
      while 2 * i + 1 < heap.count {
        var child = 2 * i + 1
        if child + 1 < heap.count && heap[child + 1].1 < heap[child].1 { child += 1 }
        if heap[i].1 <= heap[child].1 { break }
        heap.swapAt(i, child)
        i = child
      }
      return minimum
    }

    for (v, initial) in starts {
      if let old = distance[v], old <= initial { continue }
      distance[v] = initial
      push(v, initial)
    }
    while !heap.isEmpty {
      let (v, cost) = pop()
      guard distance[v] == cost else { continue }
      for (u, weight) in self[v] {
        let candidate = arrival(cost, weight)
        if let old = distance[u], old <= candidate { continue }
        distance[u] = candidate
        onRelax(v, u)
        push(u, candidate)
      }
    }
    return distance
  }
}

// MARK: - 辺の制約から頂点の値を求める

extension Array {
  /// 始点に initial を置き、辺に沿って値を決める。未到達の頂点は nil、値が矛盾したら全体が nil。
  /// 始点を省く場合は逆向きの制約も登録する。各連結成分の最小番号の頂点を initial とする。
  /// step と比較が定数時間なら時間 O(V + E)。
  public func propagatedValues<Edge, Value: Equatable>(
    from start: Int? = nil, initial: Value, _ step: (Value, Edge) -> Value
  ) -> [Value?]? where Element == [(Int, Edge)] {
    var values = [Value?](repeating: nil, count: count)
    let roots = start.map { $0..<($0 + 1) } ?? indices
    for root in roots where values[root] == nil {
      values[root] = initial
      var stack = [root]
      while let v = stack.popLast() {
        for (u, edge) in self[v] {
          let next = step(values[v]!, edge)
          if let known = values[u] {
            if known != next { return nil }
          } else {
            values[u] = next
            stack.append(u)
          }
        }
      }
    }
    return values
  }
}

// MARK: - 重み付きグラフの歩道列挙

extension Array {
  /// ちょうど steps 辺を通る歩道ごとに終点と重みの和を渡す。同じ辺の再利用を許し、多重辺は別々に数える。
  /// 途中の和は Weight に収める。時間は途中を含む歩道数と visit の総処理時間に比例し、歩道数は指数的に増え得る。
  public func forEachWalk<Weight: AdditiveArithmetic>(
    from start: Int, steps: Int, _ visit: (Int, Weight) throws -> Void
  ) rethrows where Element == [(Int, Weight)] {
    precondition(steps >= 0)
    var stack = [(start, Weight.zero, 0)]
    while let (v, cost, i) = stack.popLast() {
      if stack.count == steps {
        try visit(v, cost)
        continue
      }
      guard i < self[v].count else { continue }
      let (u, weight) = self[v][i]
      stack.append((v, cost, i + 1))
      stack.append((u, cost + weight, 0))
    }
  }
}
