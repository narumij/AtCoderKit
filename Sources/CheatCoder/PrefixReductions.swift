import Algorithms
import Recipes

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

extension Sequence where Element: AdditiveArithmetic {
  /// Returns the sums of all prefixes, starting with zero for the empty prefix.
  ///
  /// The result has one more element than the input. Entry `i` is the sum of
  /// the first `i` elements, even when the input is a slice.
  ///
  ///     [3, 1, 4].prefixSum()  // [0, 3, 4, 8]
  ///
  /// - Complexity: O(n) additions for n elements.
  func prefixSum() -> [Element] {
    reductions(.zero, +)
  }

  /// 累積和を作り、区間の和を両端の差で求める。
  ///
  /// 先頭の 0 は空区間の和。先頭から数えて l..<r の和は `s[r] - s[l]`。
  /// 鉄則本 A06 のように 1 始まりで両端を含む L〜R が与えられたら、左端だけ 1 を引く。
  ///
  ///     let s = [3, 1, 4].累積和()  // [0, 3, 4, 8]
  ///     s[3] - s[2 - 1]             // 2 番目から 3 番目までの和は 5
  @available(*, deprecated, renamed: "prefixSum()")
  func 累積和() -> [Element] {
    prefixSum()
  }

  /// 隣接差分。adjacentPairs の後の値から前の値を引く。
  ///
  ///     [3, 1, 4].adjacentDifferences()  // [-2, 3]
  func adjacentDifferences() -> [Element] {
    adjacentPairs().map { $1 - $0 }
  }

  /// 隣接差分。使い方は `adjacentDifferences()` を参照。
  @available(*, deprecated, renamed: "adjacentDifferences()")
  func 隣接差分() -> [Element] {
    adjacentDifferences()
  }
}

extension Sequence where Element: BinaryInteger {
  /// 累積 XOR。reductions の先頭に 0 を置く。区間 l..<r の XOR は s[r] ^ s[l]。
  ///
  ///     [3, 1, 3].prefixXOR()  // [0, 3, 2, 1]
  func prefixXOR() -> [Element] {
    reductions(.zero, ^)
  }

  /// 累積XOR。使い方は `prefixXOR()` を参照。
  @available(*, deprecated, renamed: "prefixXOR()")
  func 累積XOR() -> [Element] {
    prefixXOR()
  }
}

extension Sequence where Element: Comparable {
  /// 累積最小値。初期値なしの reductions で入力と同じ長さにする。
  ///
  ///     [3, 1, 4].prefixMinima()  // [3, 1, 1]
  func prefixMinima() -> [Element] {
    reductions(Swift.min)
  }

  /// 累積最小値。使い方は `prefixMinima()` を参照。
  @available(*, deprecated, renamed: "prefixMinima()")
  func 累積最小値() -> [Element] {
    prefixMinima()
  }

  /// 累積最大値。初期値なしの reductions で入力と同じ長さにする。
  ///
  ///     [3, 1, 4].prefixMaxima()  // [3, 3, 4]
  func prefixMaxima() -> [Element] {
    reductions(Swift.max)
  }

  /// 累積最大値。使い方は `prefixMaxima()` を参照。
  @available(*, deprecated, renamed: "prefixMaxima()")
  func 累積最大値() -> [Element] {
    prefixMaxima()
  }
}

extension Array where Element == Int {
  /// ダブリング。各値は次の添字。reductions で遷移を合成し、行 i に 2^i 回後の添字を並べる。
  ///
  ///     [1, 2, 0].doublingTable(levels: 2)  // [[1, 2, 0], [2, 0, 1]]
  func doublingTable(levels: Int) -> [[Int]] {
    precondition(levels >= 0)
    guard levels > 0 else { return [] }
    precondition(allSatisfy { indices.contains($0) })
    return (1..<levels).reductions(self) { p, _ in p.map { p[$0] } }
  }

  /// ダブリング。使い方は `doublingTable(levels:)` を参照。
  @available(*, deprecated, renamed: "doublingTable(levels:)")
  func ダブリング(levels: Int) -> [[Int]] {
    doublingTable(levels: levels)
  }
}

/// 2 次元累積和。各軸の先頭に 0 の境界を置く。空でない長方形の配列を渡す。
/// Swift Algorithms では各軸に reductions を適用する。ここでは AtCoderKit の prefixSum に渡す。
///
///     prefixSum([[1, 2], [3, 4]])[2][2]  // 10
@available(*, deprecated, renamed: "prefixSum(_:)")
func 二次元累積和<T: AdditiveArithmetic & ExpressibleByIntegerLiteral>(
  _ a: [[T]]
) -> [[T]] {
  prefixSum(a)
}

/// 3 次元累積和。各軸の先頭に 0 の境界を置く。少なくとも 1 面 1 行ある直方体の配列を渡す。
/// Swift Algorithms では各軸に reductions を適用する。ここでは AtCoderKit の prefixSum に渡す。
///
///     prefixSum([[[1, 2]], [[3, 4]]])[2][1][2]  // 10
@available(*, deprecated, renamed: "prefixSum(_:)")
func 三次元累積和<T: AdditiveArithmetic & ExpressibleByIntegerLiteral>(
  _ a: [[[T]]]
) -> [[[T]]] {
  prefixSum(a)
}

#if false
extension Collection {
  /// しゃくとり法。各左端 i について、i より後で条件を満たす相手の範囲 i+1..<end の end を返す。
  /// 相手を右へ進めると true から false に変わり、左端を進めても end が戻らないこと。
  ///
  ///     [1, 3, 4, 8].pairUpperBounds { $1 - $0 <= 2 }  // [2, 3, 3, 4]
  func pairUpperBounds(while matches: (Element, Element) -> Bool) -> [Index] {
    var end = startIndex
    return indices.map { left in
      end = Swift.max(end, index(after: left))
      while end != endIndex, matches(self[left], self[end]) {
        formIndex(after: &end)
      }
      return end
    }
  }

  /// しゃくとり法。使い方は `pairUpperBounds(while:)` を参照。
  @available(*, deprecated, renamed: "pairUpperBounds(while:)")
  func しゃくとり法(while matches: (Element, Element) -> Bool) -> [Index] {
    pairUpperBounds(while: matches)
  }
}
#endif

#if false
extension Array {
  /// 右下方向の 2 次元累積最大値。各マスから右下隅までの長方形の最大値を返す。
  /// 各行の長さをそろえ、行と列の両方に逆向きの reductions を適用する。
  ///
  ///     [[0, 0, 2], [3, 1, 0]].suffixMaxima2D()  // [[3, 2, 2], [3, 1, 0]]
  func suffixMaxima2D<T: Comparable>() -> [[T]] where Element == [T] {
    let width = first?.count ?? 0
    let rows = reversed().map { row in
      precondition(row.count == width)
      return Array<T>(row.reversed().prefixMaxima().reversed())
    }
    let maxima = rows.reductions { below, row in
      zip(below, row).map(Swift.max)
    }
    return Array(maxima.reversed())
  }

  /// 右下方向の 2 次元累積最大値。使い方は `suffixMaxima2D()` を参照。
  @available(*, deprecated, renamed: "suffixMaxima2D()")
  func 二次元累積最大値<T: Comparable>() -> [[T]] where Element == [T] {
    suffixMaxima2D()
  }
}
#endif
