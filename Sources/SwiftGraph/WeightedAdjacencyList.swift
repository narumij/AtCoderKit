// 重み付きの有向・無向グラフに対応する。無向辺は両方向に登録する。
// g[v] は (行き先, 重み) の列。頂点番号は 0 始まり。

// MARK: - 非負重みグラフの単一始点最短距離

extension Array {
  /// ダイクストラ法で始点からの最短距離を返す。到達不能なら nil。
  /// 重みは非負で、途中の和は Weight に収まること。時間 O(V + E log(E + 2))。
  public func distances<Weight: AdditiveArithmetic & Comparable>(from start: Int) -> [Weight?]
  where Element == [(Int, Weight)] {
    distances(from: start, initial: .zero, arrival: +)
  }
}

// MARK: - 時刻依存グラフの最早到着時刻

extension Array {
  /// 到着時刻と辺の情報から次の到着時刻を求める。時間 O(V + E log(E + 2))。
  /// 各辺で到着時刻は出発時刻以上とし、出発を遅らせても到着が早まらないこと。
  public func distances<Edge, Cost: Comparable>(
    from start: Int, initial: Cost, arrival: (Cost, Edge) -> Cost
  ) -> [Cost?] where Element == [(Int, Edge)] {
    var distance = [Cost?](repeating: nil, count: count)
    distance[start] = initial
    var heap: [(Int, Cost)] = [(start, initial)]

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

    while !heap.isEmpty {
      let (v, cost) = pop()
      guard distance[v] == cost else { continue }
      for (u, weight) in self[v] {
        let candidate = arrival(cost, weight)
        if let old = distance[u], old <= candidate { continue }
        distance[u] = candidate
        push(u, candidate)
      }
    }
    return distance
  }
}
