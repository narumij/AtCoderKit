import AlgorithmsExtra

/// 先頭から選んだ値をもとに次の候補を決め、長さ k の列を深さ優先で返す。
/// 次の候補を空にすると、その先は調べない。
func selections<Choices: Sequence>(
  ofCount k: Int,
  choices: @escaping ([Choices.Element]) -> Choices
) -> some Sequence<[Choices.Element]> {
  precondition(k >= 0)
  let start = (prefix: [Choices.Element](), levels: [Choices.Iterator](), done: false)
  return sequence(state: start) { state in
    if state.done { return nil }
    if k == 0 {
      state.done = true
      return []
    }
    if state.levels.isEmpty {
      state.levels.append(choices([]).makeIterator())
    }
    while !state.levels.isEmpty {
      let depth = state.levels.count - 1
      if let value = state.levels[depth].next() {
        state.prefix.append(value)
        if state.prefix.count == k {
          defer { state.prefix.removeLast() }
          return state.prefix
        }
        state.levels.append(choices(state.prefix).makeIterator())
      } else {
        state.levels.removeLast()
        if !state.prefix.isEmpty { state.prefix.removeLast() }
      }
    }
    state.done = true
    return nil
  }
}

/// selections と比較するため、選択済みの列を状態として渡す。
func selectionsViaFoldM<Choices: Sequence>(
  ofCount k: Int,
  choices: @escaping ([Choices.Element]) -> Choices
) -> some Sequence<[Choices.Element]> {
  precondition(k >= 0)
  return (0..<k).flatReduce([Choices.Element]()) { prefix, _ in
    choices(prefix).lazy.map { prefix + [$0] }
  }
}
