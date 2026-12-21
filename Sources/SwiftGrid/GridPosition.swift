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
  /// 盤面の範囲を問わず、上・左・右・下の順に四近傍を返す。
  var fourNeighbors: [Self] {
    [[row - 1, column], [row, column - 1], [row, column + 1], [row + 1, column]]
  }

  /// 盤面の範囲を問わず、左上から行優先で八近傍を返す。
  var eightNeighbors: [Self] {
    let up = row - 1, down = row + 1
    let left = column - 1, right = column + 1
    return [
      [up, left], [up, column], [up, right],
      [row, left], [row, right],
      [down, left], [down, column], [down, right],
    ]
  }

  /// 盤面の範囲を問わず、左上・右上・左下・右下の順に斜め四近傍を返す。
  var diagonalNeighbors: [Self] {
    let up = row - 1, down = row + 1
    let left = column - 1, right = column + 1
    return [[up, left], [up, right], [down, left], [down, right]]
  }
}
