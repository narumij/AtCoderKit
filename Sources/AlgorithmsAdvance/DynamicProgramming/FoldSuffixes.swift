struct SuffixPosition<Index: Hashable, State: Hashable>: Hashable {
  let index: Index
  let state: State
}

extension Collection where Index: Hashable {
  /// 同じ入力位置と状態から始まる続きを一度だけ評価する。
  /// 終端では finish、入力を残して行き止まった場合は combine([]) を呼ぶ。
  func foldSuffixes<State: Hashable, Next: Sequence, Result>(
    _ initial: State,
    _ step: @escaping (State, Element) -> Next,
    finish: (State) -> Result,
    combine: ([Result]) -> Result
  ) throws -> Result where Next.Element == State {
    let start = SuffixPosition(index: startIndex, state: initial)
    return try memoizedDFS(start) { position in
      guard position.index != endIndex else { return [] }
      let next = index(after: position.index)
      return step(position.state, self[position.index]).map { SuffixPosition(index: next, state: $0) }
    } combine: { position, children in
      position.index == endIndex ? finish(position.state) : combine(children)
    }
  }
}
