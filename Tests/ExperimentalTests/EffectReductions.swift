extension Sequence {
  /// 初期値から最後までの状態を返す。遷移に失敗したら履歴全体を捨てる。
  func compactReductions<State>(
    _ initial: State, _ step: (State, Element) throws -> State?
  ) rethrows -> [State]? {
    var states = [initial]
    for x in self {
      guard let next = try step(states[states.count - 1], x) else { return nil }
      states.append(next)
    }
    return states
  }

  /// 失敗した場合は最初のエラーを返す。以降の入力は読まない。
  func resultReductions<State, Failure: Error>(
    _ initial: State, _ step: (State, Element) -> Result<State, Failure>
  ) -> Result<[State], Failure> {
    var states = [initial]
    for x in self {
      switch step(states[states.count - 1], x) {
      case .success(let next): states.append(next)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(states)
  }
}
