import Algorithms

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

/// Adds each value to every position in its zero-based half-open range.
///
/// The result starts at zero and has `count` elements. All bounds must be
/// in `0...count`. The value type must represent intermediate differences,
/// including negative ones, as well as the final sums.
///
///     imos([(0..<3, 5), (1..<4, 2)], count: 4)  // [5, 7, 7, 2]
///
/// - Complexity: O(m + count) arithmetic operations for m updates.
public func imos<T: AdditiveArithmetic>(
  _ updates: some Sequence<(Range<Int>, T)>, count: Int
) -> [T] {
  var diff = Array(repeating: T.zero, count: count + 1)
  for (range, value) in updates {
    diff[range.lowerBound] += value
    diff[range.upperBound] -= value
  }
  return diff.dropLast().reductions(+)
}

/// 区間ごとに加算する値が異なるときは、半開区間と加算値を組にして渡す。
/// 初期値は 0。途中の差分が負になるため、整数なら符号付きの型を使う。
///
///     いもす法([(0..<3, 5), (1..<4, 2)], count: 4)  // [5, 7, 7, 2]
@available(*, deprecated, renamed: "imos(_:count:)")
public func いもす法<T: AdditiveArithmetic>(
  _ updates: some Sequence<(Range<Int>, T)>, count: Int
) -> [T] {
  imos(updates, count: count)
}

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
public func imos(_ ranges: some Sequence<Range<Int>>, count: Int) -> [Int] {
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
public func いもす法(_ ranges: some Sequence<Range<Int>>, count: Int) -> [Int] {
  imos(ranges, count: count)
}

/// Adds each value to the rectangle given by its row and column ranges.
///
/// The result is a zero-initialized grid of `height` rows and `width` columns
/// with all updates applied. Use zero-based half-open ranges within the grid.
/// The value type must represent signed differences and the final sums.
///
///     imos([(0..<2, 1..<3, 5)], height: 2, width: 3)  // [[0, 5, 5], [0, 5, 5]]
///
/// - Complexity: O(m + height × width) arithmetic operations for m updates.
public func imos<T: AdditiveArithmetic>(
  _ updates: some Sequence<(Range<Int>, Range<Int>, T)>, height: Int, width: Int
) -> [[T]] {
  var diff = Array(repeating: Array(repeating: T.zero, count: width + 1), count: height + 1)
  for (rows, columns, value) in updates {
    diff[rows.lowerBound][columns.lowerBound] += value
    diff[rows.lowerBound][columns.upperBound] -= value
    diff[rows.upperBound][columns.lowerBound] -= value
    diff[rows.upperBound][columns.upperBound] += value
  }
  return diff.dropLast().map { $0.dropLast().reductions(+) }.reductions {
    zip($0, $1).map(+)
  }
}

/// 長方形ごとに、行の範囲、列の範囲、加算値の順に渡す。範囲は 0 始まりの半開区間。
/// 途中の差分が負になるため、整数なら符号付きの型を使う。
///
///     二次元いもす法([(0..<2, 1..<3, 5)], height: 2, width: 3)  // [[0, 5, 5], [0, 5, 5]]
@available(*, deprecated, renamed: "imos(_:height:width:)")
public func 二次元いもす法<T: AdditiveArithmetic>(
  _ updates: some Sequence<(Range<Int>, Range<Int>, T)>, height: Int, width: Int
) -> [[T]] {
  imos(updates, height: height, width: width)
}

/// Counts how many rectangles cover each cell of a grid with the given height and width.
/// Each pair specifies a zero-based half-open row range followed by a column range.
///
///     imos([(0..<2, 1..<3)], height: 2, width: 3)  // [[0, 1, 1], [0, 1, 1]]
///
/// - Complexity: O(m + height × width) arithmetic operations for m rectangles.
public func imos(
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

/// 各マスが何枚の長方形に覆われるかを数える（鉄則本 A09・B09）。
/// 行、列の順に 0 始まりの半開区間を渡す。各長方形の加算値は 1。
///
///     二次元いもす法([(0..<2, 1..<3)], height: 2, width: 3)  // [[0, 1, 1], [0, 1, 1]]
@available(*, deprecated, renamed: "imos(_:height:width:)")
public func 二次元いもす法(
  _ rectangles: some Sequence<(Range<Int>, Range<Int>)>, height: Int, width: Int
) -> [[Int]] {
  imos(rectangles, height: height, width: width)
}

public extension Collection where Element: Comparable {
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
