/// 各部分木の件数と集計値を、全列挙せずに取得できる場合の区間集計。
/// combine は結合則を満たし、identity を単位元とする。交換則や逆演算は不要。
public struct RankedPathReductions<State, Value> {
  public let root: State
  public let identity: Value
  public let combine: (Value, Value) -> Value
  public let count: (State) -> Int
  public let aggregate: (State) -> Value
  public let children: (State) -> [State]

  public init(
    root: State,
    identity: Value,
    combine: @escaping (Value, Value) -> Value,
    count: @escaping (State) -> Int,
    aggregate: @escaping (State) -> Value,
    children: @escaping (State) -> [State]
  ) {
    self.root = root
    self.identity = identity
    self.combine = combine
    self.count = count
    self.aggregate = aggregate
    self.children = children
  }

  /// 同じ経路で終わる結果は、子の先頭に葉として並べる。
  /// 各内部ノードの件数は子の件数の和と一致すること。
  public func rangeReduction(_ range: Range<Int>) -> Value? {
    let size = count(root)
    guard range.lowerBound >= 0, range.upperBound <= size else { return nil }
    return scan(range, size: size, stacking: { children($0).reversed() },
                append: combine, while: { _ in true }).value
  }

  // 順位区間を走査し、受け入れた部分の右端と集計値を返す。
  // スタックには走査と逆の順で子を積む。部分木の範囲は積む時点で確定する。
  func scan(
    _ range: Range<Int>, size: Int, stacking childrenInReverse: (State) -> some Sequence<State>,
    append: (Value, Value) -> Value, while accepts: (Value) -> Bool
  ) -> (end: Int, value: Value) {
    if range.isEmpty { return (range.upperBound, identity) }
    var result = identity
    var stack = [(root, 0..<size)]
    while let (node, bounds) = stack.popLast() {
      if range.lowerBound <= bounds.lowerBound && bounds.upperBound <= range.upperBound {
        let next = append(result, aggregate(node))
        if accepts(next) {
          result = next
          continue
        }
        if bounds.count == 1 { return (bounds.lowerBound, result) }
      }
      var end = bounds.upperBound
      for child in childrenInReverse(node) {
        let start = end - count(child)
        if start < end && start < range.upperBound { stack.append((child, start..<end)) }
        if start <= range.lowerBound { break }
        end = start
      }
    }
    return (range.upperBound, result)
  }

  /// 先頭からちょうど k 件を集計する。件数が足りなければ nil を返す。
  public func prefixReduction(_ k: Int) -> Value? {
    guard k >= 0 else { return nil }
    return rangeReduction(0..<k)
  }
}
