/// 長方形の盤面。行・列は 0 始まりで、通行できるマスを true とする。
package protocol GridRepresentation {
  var height: Int { get }
  var width: Int { get }
  subscript(_ row: Int, _ column: Int) -> Bool { get }
}

/// 長方形の座標を行優先で一つずつ返す。マスの値や通行条件は参照しない。
@inlinable
package func gridPositions(height: Int, width: Int) -> some Sequence<SIMD2<Int>> {
  (0..<height).lazy.flatMap { row in
    (0..<width).lazy.map { SIMD2(row, $0) }
  }
}
