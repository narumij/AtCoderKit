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
    guard range.lowerBound >= 0, range.upperBound <= count(root) else { return nil }
    if range.isEmpty { return identity }
    var result = identity
    var stack = [(root, 0)]
    while let (node, start) = stack.popLast() {
      let end = start + count(node)
      if start >= end || start >= range.upperBound || end <= range.lowerBound { continue }
      if range.lowerBound <= start && end <= range.upperBound {
        result = combine(result, aggregate(node))
        continue
      }
      var offset = end
      for child in children(node).reversed() {
        offset -= count(child)
        if offset < range.upperBound { stack.append((child, offset)) }
        if offset <= range.lowerBound { break }
      }
    }
    return result
  }

  /// 先頭からちょうど k 件を集計する。件数が足りなければ nil を返す。
  public func prefixReduction(_ k: Int) -> Value? {
    guard k >= 0 else { return nil }
    return rangeReduction(0..<k)
  }
}
