import AtCoderLectures

extension GridLayer: GridRepresentation {
  package var height: Int { grid.height }
  package var width: Int { grid.width }

  /// レイヤーに含まれるマスを通行可能とする。
  package subscript(_ row: Int, _ column: Int) -> Bool {
    let matches = grid[row, column] == character
    return isInverted ? !matches : matches
  }
}
