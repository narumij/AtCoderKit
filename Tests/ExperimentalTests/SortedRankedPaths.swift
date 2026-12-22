@testable import AlgorithmsAdvance
import AlgorithmsExtra

/// 同じ親の枝をキーの狭義昇順で返す場合の順位検索。
/// 各枝の count はその子で終わる結果も含む。総数は Int に収まること。
public struct SortedRankedPaths<State, Key: Comparable> {
  public typealias Branch = RankedPaths<State, Key>.Branch

  /// 同じ列挙順で経路と順位を相互変換する。
  public let ranking: RankedPaths<State, Key>

  public init(
    root: State,
    endings: @escaping (State) -> Int,
    branches: @escaping (State) -> [Branch]
  ) {
    ranking = RankedPaths(root: root, endings: endings, branches: branches)
  }

  /// この経路より辞書順で小さい結果の個数。
  public func bisectLeft(_ path: some Sequence<Key>) -> Int {
    locate(path).offset
  }

  /// この経路と等しい結果までを含めた個数。子孫は含めない。
  public func bisectRight(_ path: some Sequence<Key>) -> Int {
    let (offset, match) = locate(path)
    guard let match else { return offset }
    return offset + ranking.endings(match.child)
  }

  /// この接頭辞で始まる全結果の順位範囲。空の接頭辞なら全範囲。
  public func prefixRange(_ prefix: some Sequence<Key>) -> Range<Int> {
    let (offset, match) = locate(prefix)
    guard let match else { return offset..<offset }
    let count = match.count ?? ranking.totalCount
    return offset..<(offset + count)
  }

  // (astra) 根だけは親の枝から件数を受け取れない。全件数が必要なときだけ計算する。
  private func locate(_ path: some Sequence<Key>) -> (
    offset: Int, match: (child: State, count: Int?)?
  ) {
    // (astra) 一致しない場合も、飛ばした件数がそのまま挿入位置になる。
    var offset = 0
    let match = path.maybeReduce((child: ranking.root, count: Int?.none)) { position, key in
      offset += ranking.endings(position.child)
      let choices = ranking.branches(position.child)
      assert(zip(choices, choices.dropFirst()).allSatisfy { $0.key < $1.key })
      for branch in choices {
        if branch.key < key {
          offset += branch.count
        } else {
          guard branch.key == key, branch.count > 0 else { return nil }
          return (branch.child, branch.count)
        }
      }
      return nil
    }
    return (offset, match)
  }
}
