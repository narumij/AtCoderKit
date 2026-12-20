import AcFoundation
import AtCoderLectures

public struct Grid {
  public internal(set) var cells: [[Character]]

  public init(cells: [[Character]]) {
    let width = cells.first?.count ?? 0
    precondition(cells.allSatisfy { $0.count == width })
    self.cells = cells
  }
}

extension Grid {
  public static func stdin(rows: Int, columns: Int) -> Self {
    // 次の盤面に改行を残さないよう、列数を指定した場合も行末まで読む。
    let grid = Self.stdin(rows: rows)
    precondition(rows == 0 || grid.width == columns)
    return grid
  }

  public static func stdin(rows: Int) -> Self {
    Self(cells: [[Character]].stdin(rows: rows))
  }
}

extension Grid {
  public func layer(_ c: Character) -> GridLayer {
    GridLayer(character: c, grid: self)
  }
}

public extension Grid {
  subscript(_ row: Int, _ column: Int) -> Character {
    get { cells[row][column] }
    set { cells[row][column] = newValue }
  }

  subscript(_ position: SIMD2<Int>) -> Character {
    get { self[position.row, position.column] }
    set { self[position.row, position.column] = newValue }
  }
}

public extension SIMD2 where Scalar: FixedWidthInteger {
  var row: Scalar { x }
  var column: Scalar { y }

  init(row: Scalar, column: Scalar) {
    self.init(row, column)
  }
}

public extension Grid {
  var height: Int { cells.count }
  var width: Int { cells.first?.count ?? 0 }

  func contains(_ position: SIMD2<Int>) -> Bool {
    cells.indices.contains(position.row) && (0..<width).contains(position.column)
  }

  func row(_ index: Int) -> [Character] { cells[index] }

  func column(_ index: Int) -> [Character] { cells.map { $0[index] } }

  func coordinates() -> [SIMD2<Int>] {
    Array(gridPositions(height: height, width: width))
  }
}
