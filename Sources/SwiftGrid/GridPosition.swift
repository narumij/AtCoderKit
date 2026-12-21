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

// MARK: - SIMD2

extension GridPosition {
  init(_ vector: SIMD2<Scalar>) { storage = vector }
  var vector: SIMD2<Scalar> { storage }
}

// MARK: - IOReader

extension GridPosition: IOConversion, IOReader.Component, IOReader.Numeric
where Scalar: IOReader.Component {}

// MARK: - Direction

extension GridPosition where Scalar: SignedNumeric {
  /// 行を一つ減らす。
  public static var up: Self { [-1, 0] }
  /// 行を一つ増やす。
  public static var down: Self { [1, 0] }
  /// 列を一つ減らす。
  public static var left: Self { [0, -1] }
  /// 列を一つ増やす。
  public static var right: Self { [0, 1] }

  /// 左上に一マス進む。
  public static var upLeft: Self { [-1, -1] }
  /// 右上に一マス進む。
  public static var upRight: Self { [-1, 1] }
  /// 左下に一マス進む。
  public static var downLeft: Self { [1, -1] }
  /// 右下に一マス進む。
  public static var downRight: Self { [1, 1] }

  /// 行と列に指定した移動量を加えた座標を返す。盤面の範囲は調べない。
  public func moved(_ offset: Self) -> Self {
    Self(row: row + offset.row, column: column + offset.column)
  }
}

// MARK: - Neighbors

extension GridPosition where Scalar: SignedInteger {
  /// 盤面の範囲を問わず、上・左・右・下の順に四近傍を返す。
  public var fourNeighbors: [Self] {
    [
      /*         */ moved(.up), /*        */
      moved(.left), /* self */ moved(.right),
      /*         */ moved(.down), /*        */
    ]
  }

  /// 盤面の範囲を問わず、左上から行優先で八近傍を返す。
  public var eightNeighbors: [Self] {
    [
      moved(.upLeft), moved(.up), moved(.upRight),
      moved(.left), /*   self   */ moved(.right),
      moved(.downLeft), moved(.down), moved(.downRight),
    ]
  }

  /// 盤面の範囲を問わず、左上・右上・左下・右下の順に斜め四近傍を返す。
  public var diagonalNeighbors: [Self] {
    [
      moved(.upLeft), /*     */ moved(.upRight),
      /*                self                 */
      moved(.downLeft), /*   */ moved(.downRight),
    ]
  }
}

// MARK: - Distance

extension GridPosition where Scalar: SignedNumeric {
  /// ユークリッド距離の二乗を返す。整数の場合は結果が Scalar に収まること。
  public func squaredDistance(to other: Self) -> Scalar {
    let dr = row - other.row
    let dc = column - other.column
    return dr * dr + dc * dc
  }
}

extension GridPosition where Scalar: SignedNumeric & Comparable {
  /// 四近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  public func manhattanDistance(to other: Self) -> Scalar {
    abs(row - other.row) + abs(column - other.column)
  }

  /// 八近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  public func chebyshevDistance(to other: Self) -> Scalar {
    max(abs(row - other.row), abs(column - other.column))
  }
}
