import AtCoderLectures

public struct GridLayer {
  let character: Character
  let grid: Grid
  private(set) var isInverted = false
  // 文字による選択は遅延評価する。文字だけで表せない領域には選択座標を保持する。
  private let region: Set<GridPosition<Int>>?

  init(character: Character, grid: Grid, region: Set<GridPosition<Int>>? = nil) {
    self.character = character
    self.grid = grid
    self.region = region
  }

  private func selecting(_ positions: Set<GridPosition<Int>>) -> Self {
    Self(character: character, grid: grid, region: positions)
  }

  public subscript(_ position: GridPosition<Int>) -> Bool {
    let selected = region?.contains(position) ?? (grid[position] == character)
    return isInverted ? !selected : selected
  }

  /// 盤面内の選択を反転する。時間計算量は O(1)。
  public func inverted() -> Self {
    var result = self
    result.isInverted.toggle()
    return result
  }
}

extension GridLayer {
  private var positions: some Sequence<GridPosition<Int>> {
    gridPositions(height: height, width: width).lazy.map(GridPosition.init).filter { self[$0] }
  }

  private var storedCount: Int? {
    guard let region else { return nil }
    return isInverted ? height * width - region.count : region.count
  }

  public var count: Int {
    storedCount ?? positions.reduce(0) { n, _ in n + 1 }
  }

  public var isEmpty: Bool {
    if let storedCount { return storedCount == 0 }
    var iterator = positions.makeIterator()
    return iterator.next() == nil
  }

  public func coordinates() -> [GridPosition<Int>] { Array(positions) }

  public func boundingBox() -> (rows: Range<Int>, columns: Range<Int>)? {
    // 連結成分ごとに盤面全体を走査しない。反転時は領域の外側を調べる。
    if let region, !isInverted { return bounds(of: region) }
    return bounds(of: positions)
  }

  private func bounds(of points: some Sequence<GridPosition<Int>>) -> (rows: Range<Int>, columns: Range<Int>)? {
    var top = height
    var bottom = -1
    var left = width
    var right = -1
    for p in points {
      top = min(top, p.row)
      bottom = max(bottom, p.row)
      left = min(left, p.column)
      right = max(right, p.column)
    }
    guard bottom >= 0 else { return nil }
    return (top..<(bottom + 1), left..<(right + 1))
  }

  /// 向きは固定し、余白を除いた図形を行優先で配置する。空の図形には配置がない。
  public func placements(height: Int, width: Int) -> [Set<GridPosition<Int>>] {
    guard let box = boundingBox(), box.rows.count <= height, box.columns.count <= width else {
      return []
    }
    let origin = GridPosition(row: box.rows.lowerBound, column: box.columns.lowerBound)
    let shape = positions.map { $0 &- origin }
    let origins = gridPositions(
      height: height - box.rows.count + 1, width: width - box.columns.count + 1).lazy.map(GridPosition.init)
    return origins.map { offset in Set(shape.lazy.map { $0 &+ offset }) }
  }

  public func fourNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    GridGraph(self).fourNeighbors(of: position.vector).map(GridPosition.init)
  }

  public func eightNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    GridGraph(self).eightNeighbors(of: position.vector).map(GridPosition.init)
  }

  public func diagonalNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    eightNeighbors(of: position).filter { $0.row != position.row && $0.column != position.column }
  }

  /// 選択領域を上下左右に一マス広げる。盤面外には広げない。
  public func dilated() -> Self {
    let outside = GridGraph(inverted())
    var result = Set<GridPosition<Int>>()
    for p in positions {
      result.insert(p)
      result.formUnion(outside.fourNeighbors(of: p.vector).lazy.map(GridPosition.init))
    }
    return selecting(result)
  }

  /// 盤面外は未選択として、上下左右すべてが選択されたマスだけを残す。
  public func eroded() -> Self {
    let graph = GridGraph(self)
    return selecting(Set(positions.filter { graph.fourNeighbors(of: $0.vector).count == 4 }))
  }

  /// 始点を含む四近傍の連結成分を返す。盤面外や未選択の始点なら空にする。
  public func floodFill(from position: GridPosition<Int>) -> Self {
    selecting(Set(GridGraph(self).connectedComponent(containing: position.vector).lazy.map(GridPosition.init)))
  }

  public func connectedComponents() -> [Self] {
    GridGraph(self).connectedComponents().map { selecting(Set($0.lazy.map(GridPosition.init))) }
  }
}
