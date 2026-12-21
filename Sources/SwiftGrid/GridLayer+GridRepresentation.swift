import AtCoderLectures

extension GridLayer: GridRepresentation {
  public var height: Int { grid.height }
  public var width: Int { grid.width }

  /// レイヤーに含まれるマスを通行可能とする。
  public subscript(_ row: Int, _ column: Int) -> Bool {
    self[GridPosition(row: row, column: column)]
  }
}
