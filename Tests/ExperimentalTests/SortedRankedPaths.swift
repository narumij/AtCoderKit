import AlgorithmsExtra

/// 同じ親の枝をキーの狭義昇順で返す場合の順位検索。
/// 各枝の count はその子で終わる結果も含む。総数は Int に収まること。
struct SortedRankedPaths<State, Key: Comparable> {
  typealias Branch = RankedPaths<State, Key>.Branch

  let root: State
  let endings: (State) -> Int
  let branches: (State) -> [Branch]

  /// この経路より辞書順で小さい結果の個数。
  func bisectLeft(_ path: some Sequence<Key>) -> Int {
    locate(path).offset
  }

  /// この経路と等しい結果までを含めた個数。子孫は含めない。
  func bisectRight(_ path: some Sequence<Key>) -> Int {
    let (offset, match) = locate(path)
    guard let match else { return offset }
    return offset + endings(match.child)
  }

  /// この接頭辞で始まる全結果の順位範囲。空の接頭辞なら全範囲。
  func prefixRange(_ prefix: some Sequence<Key>) -> Range<Int> {
    let (offset, match) = locate(prefix)
    guard let match else { return offset..<offset }
    let count = match.count ?? branches(root).reduce(endings(root)) { $0 + $1.count }
    return offset..<(offset + count)
  }

  // 根だけは親の枝から件数を受け取れない。全件数が必要なときだけ計算する。
  private func locate(_ path: some Sequence<Key>) -> (
    offset: Int, match: (child: State, count: Int?)?
  ) {
    var state = root
    var offset = 0
    var count: Int?
    search: for key in path {
      offset += endings(state)
      let choices = branches(state)
      assert(zip(choices, choices.dropFirst()).allSatisfy { $0.key < $1.key })
      for branch in choices {
        if branch.key < key {
          offset += branch.count
        } else if branch.key == key && branch.count > 0 {
          state = branch.child
          count = branch.count
          continue search
        } else {
          break
        }
      }
      return (offset, nil)
    }
    return (offset, (state, count))
  }
}
