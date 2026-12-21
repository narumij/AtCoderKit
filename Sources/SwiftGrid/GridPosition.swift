//
//  GridPosition.swift
//  AtCoderKit
//
//  Created by narumij on 2026/12/22.
//

import AcFoundation

public struct GridPosition<Scalar: SIMDScalar>: SIMD {

  public typealias MaskStorage = SIMD2<Scalar>.MaskStorage

  private var storage = SIMD2<Scalar>()

  public init() {}

  public init(row: Scalar, column: Scalar) {
    storage = SIMD2(row, column)
  }

  public var scalarCount: Int { 2 }

  public subscript(index: Int) -> Scalar {
    get { storage[index] }
    set { storage[index] = newValue }
  }

  public var row: Scalar {
    get { storage.x }
    set { storage.x = newValue }
  }

  public var column: Scalar {
    get { storage.y }
    set { storage.y = newValue }
  }
}

extension GridPosition {
  init(_ vector: SIMD2<Scalar>) { storage = vector }
  var vector: SIMD2<Scalar> { storage }
}

extension GridPosition: IOConversion, IOReader.Component, IOReader.Numeric
where Scalar: IOReader.Component {}

public extension GridPosition where Scalar: SignedInteger {
  private func moved(_ direction: Self) -> Self {
    Self(row: row + direction.row, column: column + direction.column)
  }

  /// 盤面の範囲を問わず、上・左・右・下の順に四近傍を返す。
  var fourNeighbors: [Self] {
    [moved(.up), moved(.left), moved(.right), moved(.down)]
  }

  /// 盤面の範囲を問わず、左上から行優先で八近傍を返す。
  var eightNeighbors: [Self] {
    let above = moved(.up), below = moved(.down)
    return [
      above.moved(.left), above, above.moved(.right),
      moved(.left), moved(.right),
      below.moved(.left), below, below.moved(.right),
    ]
  }

  /// 盤面の範囲を問わず、左上・右上・左下・右下の順に斜め四近傍を返す。
  var diagonalNeighbors: [Self] {
    let above = moved(.up), below = moved(.down)
    return [
      above.moved(.left), above.moved(.right),
      below.moved(.left), below.moved(.right),
    ]
  }
}

public extension GridPosition where Scalar: SignedNumeric {
  /// 行を一つ減らす。
  static var up: Self { [-1, 0] }
  /// 行を一つ増やす。
  static var down: Self { [1, 0] }
  /// 列を一つ減らす。
  static var left: Self { [0, -1] }
  /// 列を一つ増やす。
  static var right: Self { [0, 1] }

  /// ユークリッド距離の二乗を返す。整数の場合は結果が Scalar に収まること。
  func squaredDistance(to other: Self) -> Scalar {
    let dr = row - other.row
    let dc = column - other.column
    return dr * dr + dc * dc
  }
}

public extension GridPosition where Scalar: SignedNumeric & Comparable {
  /// 四近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  func manhattanDistance(to other: Self) -> Scalar {
    abs(row - other.row) + abs(column - other.column)
  }

  /// 八近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  func chebyshevDistance(to other: Self) -> Scalar {
    max(abs(row - other.row), abs(column - other.column))
  }
}

public extension GridPosition where Scalar: SignedInteger {
  /// ユークリッド距離を返す。差が小さい大座標でも精度を保つため、同符号なら整数で差を取る。
  func distance(to other: Self) -> Double {
    func delta(_ a: Scalar, _ b: Scalar) -> Double {
      (a < 0) == (b < 0) ? Double(a - b) : Double(a) - Double(b)
    }
    let dr = delta(row, other.row)
    let dc = delta(column, other.column)
    return (dr * dr + dc * dc).squareRoot()
  }
}

public extension GridPosition where Scalar: BinaryFloatingPoint {
  /// ユークリッド距離を返す。
  func distance(to other: Self) -> Scalar {
    let dr = abs(row - other.row)
    let dc = abs(column - other.column)
    // 大きな差を直接二乗すると、距離が表現範囲内でも無限大になり得る。
    let scale = max(dr, dc)
    guard scale != 0, scale.isFinite else { return scale }
    let ratio = min(dr, dc) / scale
    return scale * (1 + ratio * ratio).squareRoot()
  }
}
