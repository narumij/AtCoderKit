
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

extension GridLayer {
  subscript(_ row: Int, _ column: Int) -> Bool {
    grid.cells[row][column] == character
  }
}
