/// 各部分木の件数と集計値を、全列挙せずに取得できる場合の区間集計。
/// combine は結合則を満たし、identity を単位元とする。交換則や逆演算は不要。
struct RankedPathReductions<State, Value> {
  let root: State
  let identity: Value
  let combine: (Value, Value) -> Value
  let count: (State) -> Int
  let aggregate: (State) -> Value
  let children: (State) -> [State]

  /// 同じ経路で終わる結果は、子の先頭に葉として並べる。
  /// 各内部ノードの件数は子の件数の和と一致すること。
  func rangeReduction(_ range: Range<Int>) -> Value? {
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
  func prefixReduction(_ k: Int) -> Value? {
    guard k >= 0 else { return nil }
    return rangeReduction(0..<k)
  }
}
