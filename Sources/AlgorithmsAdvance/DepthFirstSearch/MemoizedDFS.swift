import AlgorithmsExtra
import Algorithms

private enum Visit<State, Context> {
  case enter(State)
  case leave(State, [State], Context)
}

public enum MemoizedDFSError: Error {
  case cycle
}

/// 根から到達する各状態を一度だけ計算し、根の値を返す。
/// 同じ状態からは常に同じ遷移と結果が得られること。
/// combine には children の順序と重複を保ったまま子の値を渡す。
public func memoizedDFS<State: Hashable, Value>(
  _ root: State,
  children: @escaping (State) -> [State],
  combine: (State, [Value]) -> Value
) throws -> Value {
  try memoizedDFS(root, expand: { ((), children($0)) }) { state, _, values in
    combine(state, values)
  }
}

/// 行きがけに expand が返す情報を帰りがけの combine に渡す。メモのキーは状態だけ。
/// 同じ状態からは常に同じ結果が得られること。循環を検出すると MemoizedDFSError.cycle を投げる。
public func memoizedDFS<State: Hashable, Context, Value>(
  _ root: State,
  expand: @escaping (State) -> (context: Context, children: [State]),
  combine: (State, Context, [Value]) -> Value
) throws -> Value {
  typealias Event = Visit<State, Context>
  var memo: [State: Value] = [:]
  var active: Set<State> = []

  // (astra) 帰りがけにも使う子の列をそのまま走査し、訪問イベントの配列を別に作らない。
  func visits(_ children: [State], followedBy tail: [Event]) -> some Sequence<Event> {
    chain(children.lazy.map(Event.enter), tail)
  }

  let events = (0...).lazy.flatten(tree: Event.enter(root)) { event, _ in
    guard case .enter(let state) = event, memo.index(forKey: state) == nil else {
      return visits([], followedBy: [])
    }
    active.insert(state)
    let (context, next) = expand(state)
    return visits(next, followedBy: [.leave(state, next, context)])
  }

  for event in events {
    switch event {
    case .enter(let state):
      if active.contains(state) { throw MemoizedDFSError.cycle }
    case .leave(let state, let next, let context):
      let values = next.map { memo[$0]! }
      memo.updateValue(combine(state, context, values), forKey: state)
      active.remove(state)
    }
  }
  return memo[root]!
}
