import Algorithms
import SwiftExtra

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Sequence where Element: Sequence {
  /// 転置。行と列を入れ替える。行の長さが違うときは最短の行に合わせる。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].transposed()  // [[1, 4], [2, 5], [3, 6]]
  @available(*, deprecated, renamed: "transposed()")
  func 転置() -> [[Element.Element]] {
    transposed()
  }
}

public extension Collection where Element: Collection {
  /// 二次元配列を時計回りに 90 度回転する。各行の長さは同じとする。
  /// 上下を反転してから転置すると、左下の要素が左上に移る。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].rotatedClockwise()  // [[4, 1], [5, 2], [6, 3]]
  func rotatedClockwise() -> [[Element.Element]] {
    guard !isEmpty else { return [] }
    return reversed().transposed()
  }

  /// 右90度回転。使い方は `rotatedClockwise()` を参照。
  @available(*, deprecated, renamed: "rotatedClockwise()")
  func 右90度回転() -> [[Element.Element]] {
    rotatedClockwise()
  }

  /// 二次元配列を反時計回りに 90 度回転する。各行の長さは同じとする。
  /// 転置してから上下を反転すると、右上の要素が左上に移る。
  ///
  ///     [[1, 2, 3], [4, 5, 6]].rotatedCounterclockwise()  // [[3, 6], [2, 5], [1, 4]]
  func rotatedCounterclockwise() -> [[Element.Element]] {
    guard !isEmpty else { return [] }
    return transposed().reversed()
  }

  /// 左90度回転。使い方は `rotatedCounterclockwise()` を参照。
  @available(*, deprecated, renamed: "rotatedCounterclockwise()")
  func 左90度回転() -> [[Element.Element]] {
    rotatedCounterclockwise()
  }
}

public extension Collection where Element: Collection {
  /// Returns matching (row, column) offsets in row-major order, starting at zero.
  func coordinates(where matches: (Element.Element) throws -> Bool) rethrows -> [SIMD2<Int>] {
    var cells: [SIMD2<Int>] = []
    for (row, line) in enumerated() {
      for (column, cell) in line.enumerated() where try matches(cell) {
        cells.append([row, column])
      }
    }
    return cells
  }

  /// 条件を満たすマスの位置を上から行ごとに左から列挙する。行・列ともに0始まり。
  @available(*, deprecated, renamed: "coordinates(where:)")
  func 座標列挙(where matches: (Element.Element) throws -> Bool) rethrows -> [SIMD2<Int>] {
    try coordinates(where: matches)
  }
}

/// 8 近傍の相対座標。product で作った 3 × 3 の位置から中心を除く。
///
///     for (dy, dx) in eightNeighborOffsets() { print(y + dy, x + dx) }
public func eightNeighborOffsets() -> [(Int, Int)] {
  product(-1...1, -1...1).filter { $0 != (0, 0) }
}

/// 8 近傍。使い方は `eightNeighborOffsets()` を参照。
@available(*, deprecated, renamed: "eightNeighborOffsets()")
public func 八近傍() -> [(Int, Int)] {
  eightNeighborOffsets()
}

/// 4 近傍の相対座標。上下左右の順。8 近傍は `eightNeighborOffsets()`。
///
///     for (dy, dx) in fourNeighborOffsets() where grid.indices.contains(y + dy) { … }
public func fourNeighborOffsets() -> [(Int, Int)] {
  [(-1, 0), (1, 0), (0, -1), (0, 1)]
}

/// 4 近傍。使い方は `fourNeighborOffsets()` を参照。
@available(*, deprecated, renamed: "fourNeighborOffsets()")
public func 四近傍() -> [(Int, Int)] {
  fourNeighborOffsets()
}

public func diagonalNeighborOffsets() -> [(Int, Int)] {
  [(-1, -1), (-1, 1), (1, -1), (1, 1)]
}

@available(*, deprecated, renamed: "diagonalNeighborOffsets()")
public func 斜め四近傍() -> [(Int, Int)] {
  diagonalNeighborOffsets()
}
