/// 必要になったときに次の状態を列挙するグラフ。
struct StateGraph<State: Hashable> {
  private let next: NeighborFunction<State>

  /// 一手で移れる状態を返す関数から作る。
  init(neighbors: @escaping (State) -> [State]) { self.init(from: NeighborFunction(neighbors)) }

  /// 指定した状態から一手で移れる状態を返す。
  func neighbors(of state: State) -> [State] { next.neighbors(of: state) }

  /// 最小手数を返す。探索が尽きれば nil を返す。
  func distance(from start: State, to goal: State) -> Int? { next.distance(from: start, to: goal) }

  /// 最短の状態列を両端込みで返す。探索が尽きれば nil を返す。
  func shortestPath(from start: State, to goal: State) -> [State]? {
    next.shortestPath(from: start, to: goal)
  }

  /// 条件を満たす状態を最小手数で一つ探す。探索が尽きれば nil を返す。
  func firstReachable(from start: State, where isGoal: (State) -> Bool) -> State? {
    next.searchPath(from: start, until: isGoal)?.last
  }
}

// MARK: - 表現からの構築

extension StateGraph {
  /// 隣接先を列挙する関数を状態遷移に使う。
  init(from neighbors: NeighborFunction<State>) { next = neighbors }
}
