import AlgorithmsExtra

/// 各枝の件数は min(実際の件数, limit) まで求めればよい。
/// 同じ経路で終わる結果は子孫より先に並ぶ。
public struct CappedPaths<State, Key> {
  public typealias Branch = (key: Key, child: State, count: UInt)

  let root: State
  let endings: (State) -> UInt
  let branches: (State, UInt) -> [Branch]

  public init(
    root: State,
    endings: @escaping (State) -> UInt,
    branches: @escaping (State, UInt) -> [Branch]
  ) {
    self.root = root
    self.endings = endings
    self.branches = branches
  }

  public func unrank(_ index: Int) -> [Key]? {
    unrank(index, startingWith: []) { $0.key }
  }

  // (astra) 順位で枝を選んだ時点で、呼び出し側が必要とする値を記録する。
  func unrank<Value>(
    _ index: Int, startingWith prefix: [Value], recording value: (Branch) -> Value
  ) -> [Value]? {
    guard index >= 0 else { return nil }
    var offset = UInt(index)
    var state = root
    var path = prefix
    search: while true {
      let count = endings(state)
      if offset < count { return path }
      offset -= count
      for branch in branches(state, offset + 1) {
        if offset < branch.count {
          path.append(value(branch))
          state = branch.child
          continue search
        }
        offset -= branch.count
      }
      return nil
    }
  }
}

extension CappedPaths where Key: Equatable {
  /// 同じキー列が占める最初の順位を返す。列が存在しないか順位が Int を超えると nil。
  /// 兄弟のキーは互いに異なり、各枝は指定された上限までは正確な件数を返すこと。
  /// 各段で枝の生成に加え、選んだ枝までを一度ずつ調べる。
  public func firstRank(of path: some Sequence<Key>) -> Int? {
    let limit = UInt(Int.max) + 1
    let match = path.maybeReduce((root, UInt.zero)) { position, key in
      let (state, rank) = position
      let ends = endings(state)
      guard ends < limit - rank else { return nil }
      var offset = rank + ends
      for branch in branches(state, limit - offset) {
        if branch.key == key {
          return branch.count == 0 ? nil : (branch.child, offset)
        }
        guard branch.count < limit - offset else { return nil }
        offset += branch.count
      }
      return nil
    }
    guard let (state, rank) = match, endings(state) > 0 else { return nil }
    return Int(rank)
  }
}
