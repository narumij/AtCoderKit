import AtCoderKit

// 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

/// Counts how many half-open ranges cover each position in `0..<count`.
///
/// - Parameters:
///   - ranges: Zero-based ranges with both bounds in `0...count`. Empty ranges have no effect.
///   - count: The nonnegative number of positions.
/// - Returns: An array of length `count` indexed by position.
///
///     imos([0..<2, 1..<3], count: 3)  // [1, 2, 1]
///
/// - Complexity: O(m + count) time for m ranges and O(count) space.
func imos(_ ranges: some Sequence<Range<Int>>, count: Int) -> [Int] {
  var diff = Array(repeating: 0, count: count + 1)
  for range in ranges {
    diff[range.lowerBound] += 1
    diff[range.upperBound] -= 1
  }
  return diff.dropLast().reductions(+)
}

/// いもす法で、各位置がいくつの区間に含まれるかをまとめて数える。
///
/// `count` には結果を求める位置の数を指定する。各区間は 0 始まりの半開区間で渡す。
/// 鉄則本 A07 のように L 日目から R 日目まで参加する人は `(L - 1)..<R` で表す。
///
///     let 参加日 = [0..<2, 1..<3]  // 1〜2 日目と 2〜3 日目
///     いもす法(参加日, count: 3)    // 日ごとの参加人数は [1, 2, 1]
@available(*, deprecated, renamed: "imos(_:count:)")
func いもす法(_ ranges: some Sequence<Range<Int>>, count: Int) -> [Int] {
  imos(ranges, count: count)
}

/// 二次元いもす法（鉄則本 A09・B09）。各マスを覆う長方形の数を返す。
/// 行、列の順に 0 始まりの半開区間を渡す。四隅の差分を横、縦の順に累積する。
///
///     imos([(0..<2, 1..<3)], height: 2, width: 3)  // [[0, 1, 1], [0, 1, 1]]
func imos(
  _ rectangles: some Sequence<(Range<Int>, Range<Int>)>, height: Int, width: Int
) -> [[Int]] {
  var diff = Array(repeating: Array(repeating: 0, count: width + 1), count: height + 1)
  for (rows, columns) in rectangles {
    diff[rows.lowerBound][columns.lowerBound] += 1
    diff[rows.lowerBound][columns.upperBound] -= 1
    diff[rows.upperBound][columns.lowerBound] -= 1
    diff[rows.upperBound][columns.upperBound] += 1
  }
  return diff.dropLast().map { $0.dropLast().reductions(+) }.reductions {
    zip($0, $1).map(+)
  }
}

@available(*, deprecated, renamed: "imos(_:height:width:)")
func 二次元いもす法(
  _ rectangles: some Sequence<(Range<Int>, Range<Int>)>, height: Int, width: Int
) -> [[Int]] {
  imos(rectangles, height: height, width: width)
}

extension Collection where Element: Comparable {
  /// 区間外の最大値（鉄則本 A10）。両端から累積最大値を作り、各質問に O(1) で答える。
  /// 先頭からの距離で除外区間を指定する。全要素を除くと nil。
  ///
  ///     let best = [3, 8, 5].maximumOutsideRange()
  ///     best(1..<2)  // 5
  func maximumOutsideRange() -> (Range<Int>) -> Element? {
    let left = prefixMaxima()
    let right = reversed().prefixMaxima()
    return { range in
      let l = range.lowerBound
      let r = left.count - range.upperBound
      precondition(l >= 0 && r >= 0)
      if l == 0 { return r == 0 ? nil : right[r - 1] }
      if r == 0 { return left[l - 1] }
      return Swift.max(left[l - 1], right[r - 1])
    }
  }

  @available(*, deprecated, renamed: "maximumOutsideRange()")
  func 区間外の最大値() -> (Range<Int>) -> Element? {
    maximumOutsideRange()
  }
}
