/// 必要になったときに次の状態を列挙するグラフ。
public struct StateGraph<State: Hashable>: NeighborEnumeration {
  private let next: NeighborFunction<State>

  /// 一手で移れる状態を返す関数から作る。
  public init(neighbors: @escaping (State) -> [State]) { self.init(from: NeighborFunction(neighbors)) }

  /// 指定した状態から一手で移れる状態を返す。
  public func neighbors(of state: State) -> [State] { next.neighbors(of: state) }

  /// 条件を満たす状態を最小手数で一つ探す。探索が尽きれば nil を返す。
  public func firstReachable(from start: State, where isGoal: (State) -> Bool) -> State? {
    visits(from: start).first { isGoal($0.vertex) }?.vertex
  }
}

// MARK: - 表現からの構築

extension StateGraph {
  /// 隣接先を列挙する関数を状態遷移に使う。
  public init(from neighbors: NeighborFunction<State>) { next = neighbors }
}
