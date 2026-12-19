
public struct Grid {
  var cells: [[Character]]
}

extension Grid {
  
  static func stdin(rows: Int, columns: Int) -> Self {
    fatalError()
  }
  
  static func stdin(rows: Int) -> Self {
    fatalError()
  }
}

public struct GridLayer {
  let character: Character
  let grid: Grid
}

extension Grid {
  
  func layer(_ c: Character) -> GridLayer {
    fatalError()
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

extension GridLayer {
  subscript(_ row: Int, _ column: Int) -> Bool {
    grid.cells[row][column] == character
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
    fatalError()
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
  var height: Int { fatalError() }
  var width: Int { fatalError() }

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
  func inverted() -> Self {
    fatalError()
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
