import AcFoundation

public struct Grid {
  var cells: [[Character]]

  package init(cells: [[Character]]) {
    let width = cells.first?.count ?? 0
    precondition(cells.allSatisfy { $0.count == width })
    self.cells = cells
  }
}

extension Grid {
  package static func stdin(rows: Int, columns: Int) -> Self {
    // 次の盤面に改行を残さないよう、列数を指定した場合も行末まで読む。
    let grid = Self.stdin(rows: rows)
    precondition(rows == 0 || grid.width == columns)
    return grid
  }

  package static func stdin(rows: Int) -> Self {
    Self(cells: [[Character]].stdin(rows: rows))
  }
}

public struct GridLayer {
  let character: Character
  let grid: Grid
  private(set) var isInverted = false
}

extension Grid {
  package func layer(_ c: Character) -> GridLayer {
    GridLayer(character: c, grid: self)
  }
}

extension Grid {
  subscript(_ row: Int, _ column: Int) -> Character {
    get { cells[row][column] }
    set { cells[row][column] = newValue }
  }

  subscript(_ position: SIMD2<Int>) -> Character {
    get { self[position.row, position.column] }
    set { self[position.row, position.column] = newValue }
  }
}

extension Grid {
  func coordinates() -> [SIMD2<Int>] {
    fatalError()
  }

  func rotatedClockwise() -> Self {
    fatalError()
  }
}

extension GridLayer {
  subscript(_ position: SIMD2<Int>) -> Bool {
    self[position.row, position.column]
  }

  func coordinates() -> [SIMD2<Int>] {
    fatalError()
  }

  func placements(height: Int, width: Int) -> [Set<SIMD2<Int>>] {
    fatalError()
  }
}

extension SIMD2 where Scalar: FixedWidthInteger {
  var row: Scalar { x }
  var column: Scalar { y }

  init(row: Scalar, column: Scalar) {
    self.init(row, column)
  }
}

extension Grid {
  var height: Int { cells.count }
  var width: Int { cells.first?.count ?? 0 }

  func contains(_ position: SIMD2<Int>) -> Bool {
    fatalError()
  }

  func row(_ index: Int) -> [Character] {
    fatalError()
  }

  func column(_ index: Int) -> [Character] {
    fatalError()
  }
}

extension Grid {
  func transposed() -> Self {
    fatalError()
  }

  func flippedVertically() -> Self {
    fatalError()
  }

  func flippedHorizontally() -> Self {
    fatalError()
  }

  func rotatedCounterclockwise() -> Self {
    fatalError()
  }

  func rotated180() -> Self {
    fatalError()
  }

  func translated(by offset: SIMD2<Int>) -> Self {
    fatalError()
  }

  func cropped(rows: Range<Int>, columns: Range<Int>) -> Self {
    fatalError()
  }

  func padded(by amount: Int, with character: Character) -> Self {
    fatalError()
  }

  func trimmed() -> Self {
    fatalError()
  }
}

extension GridLayer {
  var count: Int { fatalError() }
  var isEmpty: Bool { fatalError() }

  func boundingBox() -> (rows: Range<Int>, columns: Range<Int>)? {
    fatalError()
  }
}

extension GridLayer {
  /// 盤面内で選択したマスと選択していないマスを入れ替える。
  package func inverted() -> Self {
    var result = self
    result.isInverted.toggle()
    return result
  }
}

extension GridLayer {
  func fourNeighbors(of position: SIMD2<Int>) -> [SIMD2<Int>] {
    fatalError()
  }

  func eightNeighbors(of position: SIMD2<Int>) -> [SIMD2<Int>] {
    fatalError()
  }

  func diagonalNeighbors(of position: SIMD2<Int>) -> [SIMD2<Int>] {
    fatalError()
  }

  func dilated() -> Self {
    fatalError()
  }

  func eroded() -> Self {
    fatalError()
  }

  func floodFill(from position: SIMD2<Int>) -> Self {
    fatalError()
  }

  func connectedComponents() -> [Self] {
    fatalError()
  }
}
