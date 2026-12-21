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
