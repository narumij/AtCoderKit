// (astra) 遷移先を関数で与える状態グラフに対応する。状態は Hashable で、到達可能な状態数は有限とする。
// (astra) 状態を頂点に見立て、到達した状態の遷移先だけを生成する。

// MARK: - 単位コストの状態グラフの幅優先探索

/// 単位コストの遷移で到達した状態と最短距離を返す。期待時間 O(V + E)。
public func distances<State: Hashable, Next: Sequence>(
  from start: State, neighbors: (State) -> Next
) -> [State: Int] where Next.Element == State {
  distances(fromAnyOf: [start], neighbors: neighbors)
}

/// いずれかの始点から到達できる状態に、最小の遷移回数を付ける。期待時間 O(V + E + 始点数)。
public func distances<State: Hashable, Next: Sequence>(
  fromAnyOf starts: some Sequence<State>, neighbors: (State) -> Next
) -> [State: Int] where Next.Element == State {
  var d = [State: Int]()
  var queue = [State]()
  for v in starts where d[v] == nil {
    d[v] = 0
    queue.append(v)
  }
  var head = 0
  while head < queue.count {
    let v = queue[head]
    head += 1
    for u in neighbors(v) where d[u] == nil {
      d[u] = d[v]! + 1
      queue.append(u)
    }
  }
  return d
}

// MARK: - 遷移コストが 0 または 1 の状態グラフの 0-1 BFS

/// (次の状態, 0 または 1) の列から最短距離を求める。期待時間 O(V + E)。
public func zeroOneDistances<State: Hashable, Next: Sequence>(
  from start: State, neighbors: (State) -> Next
) -> [State: Int] where Next.Element == (State, Int) {
  var d = [start: 0]
  var current = [start]
  var next = [State]()
  var cost = 0
  while !current.isEmpty {
    while let v = current.popLast() {
      guard d[v] == cost else { continue }
      for (u, weight) in neighbors(v) {
        precondition(weight == 0 || weight == 1)
        let candidate = cost + weight
        if let old = d[u], old <= candidate { continue }
        d[u] = candidate
        if weight == 0 { current.append(u) } else { next.append(u) }
      }
    }
    swap(&current, &next)
    cost += 1
  }
  return d
}

// MARK: - ラベル付き状態の多始点 BFS

/// 各頂点で異なるラベルを距離順に limit 個まで採用し、採用した状態だけから遷移する。
/// 打ち切った候補を使わずに解ける場合に限る。例えば次の辺で禁止されるラベルが一つなら上位二つで足りる。
/// limit が定数のとき、期待時間は始点数と実際に生成した遷移数の和に比例する。
public func nearestLabels<Vertex: Hashable, Label: Equatable, Next: Sequence>(
  fromAnyOf starts: some Sequence<(Vertex, Label)>, limit: Int,
  neighbors: (Vertex, Label) -> Next
) -> [Vertex: [(label: Label, distance: Int)]] where Next.Element == (Vertex, Label) {
  precondition(limit > 0)
  var result = [Vertex: [(label: Label, distance: Int)]]()
  var queue = [(Vertex, Label, Int)]()
  func enqueue(_ v: Vertex, _ label: Label, _ distance: Int) {
    if let candidates = result[v] {
      if candidates.count == limit || candidates.contains(where: { $0.label == label }) { return }
    }
    result[v, default: []].append((label, distance))
    queue.append((v, label, distance))
  }
  for (v, label) in starts { enqueue(v, label, 0) }
  var head = 0
  while head < queue.count {
    let (v, label, distance) = queue[head]
    head += 1
    for (u, next) in neighbors(v, label) { enqueue(u, next, distance + 1) }
  }
  return result
}
