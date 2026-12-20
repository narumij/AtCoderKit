import AlgorithmsExtra

private enum Visit<State> {
  case enter(State)
  case leave(State, [State])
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
  var memo: [State: Value] = [:]
  var active: Set<State> = []

  let events = (0...).flatReductions(Visit.enter(root)) { event, _ -> [Visit<State>] in
    guard case .enter(let state) = event, memo.index(forKey: state) == nil else {
      return []
    }
    active.insert(state)
    let next = children(state)
    return next.map(Visit.enter) + [.leave(state, next)]
  }

  for event in events {
    switch event {
    case .enter(let state):
      if active.contains(state) { throw MemoizedDFSError.cycle }
    case .leave(let state, let next):
      let values = next.map { memo[$0]! }
      memo.updateValue(combine(state, values), forKey: state)
      active.remove(state)
    }
  }
  return memo[root]!
}
