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
    // (astra) 両端のうち、読み飛ばす件数の少ない側から始める。
    if size - range.upperBound < range.lowerBound {
      let reversed = (size - range.upperBound)..<(size - range.lowerBound)
      return scan(reversed, size: size, ordered: { children($0).reversed() },
                  append: { combine($1, $0) }, while: { _ in true }).value
    }
    return scan(range, size: size, ordered: children,
                append: combine, while: { _ in true }).value
  }

  // (astra) 順位区間を走査し、受け入れた部分の右端と集計値を返す。
  // (astra) 兄弟の件数はその枝に進むときに調べる。
  func scan<Children: Sequence>(
    _ range: Range<Int>, size: Int, ordered: (State) -> Children,
    append: (Value, Value) -> Value, while accepts: (Value) -> Bool
  ) -> (end: Int, value: Value) where Children.Element == State {
    if range.isEmpty { return (range.upperBound, identity) }
    var result = identity
    var stack: [(siblings: Children.Iterator, start: Int)] = []
    var node = root
    var bounds = 0..<size
    visit: while true {
      if range.lowerBound <= bounds.lowerBound && bounds.upperBound <= range.upperBound {
        let next = append(result, aggregate(node))
        if accepts(next) {
          result = next
        } else if bounds.count == 1 {
          return (bounds.lowerBound, result)
        } else {
          stack.append((ordered(node).makeIterator(), bounds.lowerBound))
        }
      } else {
        stack.append((ordered(node).makeIterator(), bounds.lowerBound))
      }
      while let i = stack.indices.last {
        let start = stack[i].start
        guard start < range.upperBound, let child = stack[i].siblings.next() else {
          stack.removeLast()
          continue
        }
        let end = start + count(child)
        stack[i].start = end
        if start < end && end > range.lowerBound {
          node = child
          bounds = start..<end
          continue visit
        }
      }
      return (range.upperBound, result)
    }
  }

  /// 先頭からちょうど k 件を集計する。件数が足りなければ nil を返す。
  public func prefixReduction(_ k: Int) -> Value? {
    guard k >= 0 else { return nil }
    return rangeReduction(0..<k)
  }
}
