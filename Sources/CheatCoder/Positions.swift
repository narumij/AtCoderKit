import Algorithms
import AtCoder

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Collection where Element: Hashable {
  /// 出現位置表。indices.grouped で値ごとに元の添字を出現順に集める。
  ///
  ///     [7, 3, 7].positions()[7]  // [0, 2]
  func positions() -> [Element: [Index]] {
    indices.grouped { self[$0] }
  }

  /// 出現位置表。使い方は `positions()` を参照。
  @available(*, deprecated, renamed: "positions()")
  func 出現位置表() -> [Element: [Index]] {
    positions()
  }

  /// 初出位置。keyed は後勝ちなので、添字を逆順に渡す。
  ///
  ///     [7, 3, 7].firstPositions()[7]  // 0
  func firstPositions() -> [Element: Index] {
    indices.reversed().keyed { self[$0] }
  }

  /// 初出位置。使い方は `firstPositions()` を参照。
  @available(*, deprecated, renamed: "firstPositions()")
  func 初出位置() -> [Element: Index] {
    firstPositions()
  }

  /// 最終出現位置。indices.keyed は同じ値の最後の添字を残す。
  ///
  ///     [7, 3, 7].lastPositions()[7]  // 2
  func lastPositions() -> [Element: Index] {
    indices.keyed { self[$0] }
  }

  /// 最終出現位置。使い方は `lastPositions()` を参照。
  @available(*, deprecated, renamed: "lastPositions()")
  func 最終出現位置() -> [Element: Index] {
    lastPositions()
  }
}

public extension Collection where Element: Comparable & Hashable {
  // (astra) AlgorithmsExtra への移管候補。
  /// Returns the zero-based rank of each element in the original order.
  ///
  /// Each rank counts the distinct values smaller than that element.
  /// Equal values share a rank. The gaps between values are discarded.
  ///
  ///     [7, 3, 3, 7, 5].compressedRanks()  // [2, 0, 0, 2, 1]
  ///
  /// - Complexity: Expected O(n + k log k) time for n elements and k distinct values.
  func compressedRanks() -> [Int] {
    let values = uniqued().sorted()
    let ranks = values.indices.keyed { values[$0] }
    return map { ranks[$0]! }
  }

  /// 座標圧縮で、大きな値や負の値を配列の添字に使える 0 始まりの順位に変える。
  ///
  /// 同じ値は同じ順位になる。大小関係は保たれるが、座標間の距離は変わる。
  /// 鉄則本 A15 のように 1 始まりの順位を出力するときは、各順位に 1 を足す。
  ///
  ///     let rank = [46, 80, 11, 77, 46].座標圧縮()  // [1, 3, 0, 2, 1]
  ///     rank.map { $0 + 1 }                         // [2, 4, 1, 3, 2]
  @available(*, deprecated, renamed: "compressedRanks()")
  func 座標圧縮() -> [Int] {
    compressedRanks()
  }
}

public extension Collection where Element: Comparable {
  /// argmin と argmax。minAndMax は最小値の最初と最大値の最後を選ぶ。空なら nil。
  ///
  ///     [3, 1, 1, 3].minAndMaxIndices()  // (1, 3)
  func minAndMaxIndices() -> (min: Index, max: Index)? {
    indices.minAndMax { self[$0] < self[$1] }
  }

  /// 最小最大位置。使い方は `minAndMaxIndices()` を参照。
  @available(*, deprecated, renamed: "minAndMaxIndices()")
  func 最小最大位置() -> (min: Index, max: Index)? {
    minAndMaxIndices()
  }

  /// 単調非減少区間。chunked(by:) で直前の値より小さくなった所から次の区間にする。
  ///
  ///     [1, 1, 3, 2].nondecreasingRuns()  // [[1, 1, 3], [2]]
  func nondecreasingRuns() -> [SubSequence] {
    chunked(by: <=)
  }

  /// 単調非減少区間。使い方は `nondecreasingRuns()` を参照。
  @available(*, deprecated, renamed: "nondecreasingRuns()")
  func 単調非減少区間() -> [SubSequence] {
    nondecreasingRuns()
  }
}

public extension Sequence where Element: Hashable {
  /// 重複除去。uniqued は初出順のまま列挙する。
  ///
  ///     Array([3, 1, 3].uniqued())  // [3, 1]
  @available(*, deprecated, renamed: "uniqued()")
  func 重複除去() -> UniquedSequence<Self, Element> {
    uniqued()
  }
}

public extension Collection where Element: Comparable & Hashable {
  /// 転倒数。i < j かつ a[i] > a[j] となる組を数える。同じ値の組は含めない。
  /// 座標圧縮した順位を右から登録し、Fenwick 木で自分より小さい順位の個数を引く。
  ///
  ///     [3, 1, 3, 2].inversionCount()  // 3
  func inversionCount() -> Int {
    var tree = FenwickTree<Int>(count)
    var result = 0
    for rank in compressedRanks().reversed() {
      result += tree.sum(0, rank)
      tree.add(rank, 1)
    }
    return result
  }

  /// 転倒数。使い方は `inversionCount()` を参照。
  @available(*, deprecated, renamed: "inversionCount()")
  func 転倒数() -> Int {
    inversionCount()
  }
}
