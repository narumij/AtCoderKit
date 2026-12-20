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

  // 順位で枝を選んだ時点で、呼び出し側が必要とする値を記録する。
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
