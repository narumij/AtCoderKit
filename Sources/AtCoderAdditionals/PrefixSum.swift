import Algorithms

extension Sequence where Element: AdditiveArithmetic {

  /// Returns the prefix sums of the sequence, starting with zero.
  ///
  /// The result at index `i` is the sum of the first `i` elements.
  /// An empty sequence produces `[.zero]`.
  ///
  /// ```swift
  /// let sums = [2, -3, 4].prefixSum()  // [0, 2, -1, 3]
  /// let sum = sums[3] - sums[1]       // 1, the sum over 1..<3
  /// ```
  ///
  /// - Complexity: O(n) time for n elements, assuming constant-time addition.
  @inlinable
  public func prefixSum() -> [Element] {
    reductions(.zero, +)
  }
}

extension Collection where Element: Collection {

  /// Returns the two-dimensional prefix sums of a rectangular grid.
  ///
  /// The entry at `[r][c]` sums the first `c` elements of each of the first
  /// `r` rows. The first row and column of the result contain only zeros.
  ///
  /// ```swift
  /// let sums = [[1, 2, 3], [4, 5, 6]].prefixSum()
  /// let sum = sums[2][3] - sums[1][3] - sums[2][1] + sums[1][1]
  /// // 11, the sum over rows 1..<2 and columns 1..<3
  /// ```
  ///
  /// - Precondition: All rows have the same length.
  /// - Complexity: O((h + 1) × (w + 1)) time for h rows and w columns,
  ///   assuming constant-time addition.
  @inlinable
  public func prefixSum<T: AdditiveArithmetic>() -> [[T]] where Element.Element == T {
    let width = first?.count ?? 0
    let zeroRow = Array(repeating: T.zero, count: width + 1)
    return reductions(zeroRow) { prev, row in
      precondition(row.count == width)
      return zip(prev, row.prefixSum()).map(+)
    }
  }

  /// Returns the three-dimensional prefix sums of a rectangular volume.
  ///
  /// The entry at `[d][r][c]` sums the first `c` elements of each of the
  /// first `r` rows in each of the first `d` planes. An entry is zero
  /// whenever any of its indices is zero.
  ///
  /// ```swift
  /// let sums = [[[1, 2], [3, 4]], [[5, 6], [7, 8]]].prefixSum()
  /// let sum = sums[2][1][2]  // 14, the first row of both planes
  /// ```
  ///
  /// - Precondition: All planes have the same number of rows, and all
  ///   rows have the same length.
  /// - Complexity: O((d + 1) × (h + 1) × (w + 1)) time for d planes of
  ///   h rows and w columns, assuming constant-time addition.
  @inlinable
  public func prefixSum<Row: Collection, T: AdditiveArithmetic>() -> [[[T]]]
  where Element.Element == Row, Row.Element == T {
    let height = first?.count ?? 0
    let width = first?.first?.count ?? 0
    let zeroRow = Array(repeating: T.zero, count: width + 1)
    let zeroPlane = Array(repeating: zeroRow, count: height + 1)
    return reductions(zeroPlane) { prev, plane in
      precondition(plane.count == height && (plane.first?.count ?? 0) == width)
      return zip(prev, plane.prefixSum()).map { zip($0, $1).map(+) }
    }
  }
}
