import SwiftGrid

public extension Grid {
  /// 行と列の入れ替え
  @available(*, deprecated, renamed: "transposed()")
  func 転置() -> Self {
    transposed()
  }

  /// 時計回りに90度回転
  @available(*, deprecated, renamed: "rotatedClockwise()")
  func 右90度回転() -> Self {
    rotatedClockwise()
  }

  /// 反時計回りに90度回転
  @available(*, deprecated, renamed: "rotatedCounterclockwise()")
  func 左90度回転() -> Self {
    rotatedCounterclockwise()
  }

  /// 行の順序を反転
  @available(*, deprecated, renamed: "flippedVertically()")
  func 上下反転() -> Self {
    flippedVertically()
  }

  /// 列の順序を反転
  @available(*, deprecated, renamed: "flippedHorizontally()")
  func 左右反転() -> Self {
    flippedHorizontally()
  }
}

public extension GridPosition where Scalar: SignedInteger {
  /// 上下左右の座標（上・左・右・下の順）
  @available(*, deprecated, renamed: "fourNeighbors")
  var 四近傍: [Self] {
    fourNeighbors
  }

  /// 上下左右と斜めの座標（左上から行順）
  @available(*, deprecated, renamed: "eightNeighbors")
  var 八近傍: [Self] {
    eightNeighbors
  }

  /// 斜めの座標（左上・右上・左下・右下の順）
  @available(*, deprecated, renamed: "diagonalNeighbors")
  var 斜め四近傍: [Self] {
    diagonalNeighbors
  }
}

public extension GridMask {
  /// マスクが true の座標を行順に列挙
  @available(*, deprecated, renamed: "coordinates()")
  func 座標列挙() -> [Position] {
    coordinates()
  }

  /// マスクが true のマスを囲む最小の長方形。空なら nil。
  @available(*, deprecated, renamed: "boundingBox()")
  func 外接矩形() -> (rows: Range<Int>, columns: Range<Int>)? {
    boundingBox()
  }

  /// 向きを保ったまま指定の大きさに収まる全配置
  @available(*, deprecated, renamed: "placements(height:width:)")
  func 配置列挙(height: Int, width: Int) -> [Set<Position>] {
    placements(height: height, width: width)
  }

  /// 上下左右につながるマスごとに分けたマスクの配列
  @available(*, deprecated, renamed: "connectedComponents()")
  func 連結成分分解() -> [Self] {
    connectedComponents()
  }

  /// 始点から上下左右にたどれるマスのマスク。始点が範囲外または false なら空。
  @available(*, deprecated, renamed: "floodFill(from:)")
  func 塗りつぶし(from position: Position) -> Self {
    floodFill(from: position)
  }
}
