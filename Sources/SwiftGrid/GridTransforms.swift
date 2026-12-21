extension Grid {
  public func transposed() -> Self {
    Self(cells: (0..<width).map(column))
  }

  public func flippedVertically() -> Self { Self(cells: cells.reversed()) }

  public func flippedHorizontally() -> Self {
    Self(cells: cells.map { Array($0.reversed()) })
  }

  public func rotatedClockwise() -> Self { transposed().flippedHorizontally() }

  public func rotatedCounterclockwise() -> Self { transposed().flippedVertically() }

  public func rotated180() -> Self { flippedVertically().flippedHorizontally() }

  /// 行は下向き、列は右向き。鏡映は左右反転してから回転する。
  public func oriented(_ orientation: GridOrientation) -> Self {
    switch orientation {
    case .up: self
    case .right: rotatedClockwise()
    case .down: rotated180()
    case .left: rotatedCounterclockwise()
    case .upMirrored: flippedHorizontally()
    case .downMirrored: flippedVertically()
    case .leftMirrored: transposed()
    case .rightMirrored: transposed().rotated180()
    }
  }

  /// 盤面の大きさを保ち、はみ出たマスを捨て、空いたマスを "." で埋める。
  public func translated(by offset: GridPosition<Int>) -> Self {
    var result = Array(repeating: [Character](repeating: ".", count: width), count: height)
    if offset.row.magnitude < height && offset.column.magnitude < width {
      for r in cells.indices where cells.indices.contains(r + offset.row) {
        for c in cells[r].indices where cells[r].indices.contains(c + offset.column) {
          result[r + offset.row][c + offset.column] = cells[r][c]
        }
      }
    }
    return Self(cells: result)
  }

  public func transformed(by offset: GridPosition<Int>) -> Self { translated(by: offset) }

  /// 指定範囲と盤面が重なる部分を返す。
  public func cropped(rows: Range<Int>, columns: Range<Int>) -> Self {
    let r = rows.clamped(to: 0..<height)
    let c = columns.clamped(to: 0..<width)
    guard !r.isEmpty && !c.isEmpty else { return Self(cells: []) }
    return Self(cells: cells[r].map { Array($0[c]) })
  }

  public func cropped(to rect: (rows: Range<Int>, columns: Range<Int>)) -> Self {
    cropped(rows: rect.rows, columns: rect.columns)
  }

  public func padded(by amount: Int, with character: Character) -> Self {
    precondition(amount >= 0)
    guard amount > 0 else { return self }
    let side = [Character](repeating: character, count: amount)
    let border = Array(
      repeating: [Character](repeating: character, count: width + 2 * amount), count: amount)
    return Self(cells: border + cells.map { side + $0 + side } + border)
  }

  /// 外周の "." だけの行と列を取り除く。
  public func trimmed() -> Self {
    guard let rect = layer(".").inverted().boundingBox() else { return Self(cells: []) }
    return cropped(to: rect)
  }
}
