/// 既に作った列を連結し、長さと集計値を連結ごとに一度だけ計算する。
/// 同じ列を左右の両方や複数の親から参照できる。問い合わせの深さは連結順に依存する。
public struct ReductionBlocks<Value> {
  private struct Block {
    let count: Int
    let value: Value
    let children: [Int]
  }

  private let identity: Value
  private let combine: (Value, Value) -> Value
  private var blocks: [Block] = []

  public init(identity: Value, combine: @escaping (Value, Value) -> Value) {
    self.identity = identity
    self.combine = combine
  }

  public mutating func leaf(_ value: Value) -> Int {
    blocks.append(Block(count: 1, value: value, children: []))
    return blocks.count - 1
  }

  /// 引数はこの表で作成済みの番号。連結後の長さは Int に収まること。
  public mutating func concatenate(_ left: Int, _ right: Int) -> Int {
    let a = blocks[left]
    let b = blocks[right]
    blocks.append(Block(count: a.count + b.count, value: combine(a.value, b.value),
                        children: [left, right]))
    return blocks.count - 1
  }

  /// 現時点の表を共有する。返り値を保持したまま表を更新するとコピーが発生しうる。
  public func reductions(at root: Int) -> RankedPathReductions<Int, Value> {
    RankedPathReductions(
      root: root, identity: identity, combine: combine,
      count: { blocks[$0].count }, aggregate: { blocks[$0].value },
      children: { blocks[$0].children })
  }
}
