import AtCoderLectures

extension GridLayer: GridRepresentation {
  package var height: Int { grid.height }
  package var width: Int { grid.width }

  /// レイヤーで選んだ文字のマスだけを通行可能とする。
  package subscript(_ row: Int, _ column: Int) -> Bool {
    grid[row, column] == character
  }
}
