// (astra) 提出時はこのファイルを貼り付ける。座標は行・列の順で 0 始まり。
import AcFoundation

// MARK: - GridPosition

public struct GridPosition<Scalar: SIMDScalar>: SIMD {

  public typealias MaskStorage = SIMD2<Scalar>.MaskStorage

  private var storage = SIMD2<Scalar>()

  public init() {}

  public init(row: Scalar, column: Scalar) {
    storage = SIMD2(row, column)
  }

  public var scalarCount: Int { 2 }

  public subscript(index: Int) -> Scalar {
    get { storage[index] }
    set { storage[index] = newValue }
  }

  public var row: Scalar {
    get { storage.x }
    set { storage.x = newValue }
  }

  public var column: Scalar {
    get { storage.y }
    set { storage.y = newValue }
  }
}

// MARK: - Direction

extension GridPosition where Scalar: SignedNumeric {
  /// 行を一つ減らす。
  public static var up: Self { [-1, 0] }
  /// 行を一つ増やす。
  public static var down: Self { [1, 0] }
  /// 列を一つ減らす。
  public static var left: Self { [0, -1] }
  /// 列を一つ増やす。
  public static var right: Self { [0, 1] }

  /// 左上に一マス進む。
  public static var upLeft: Self { [-1, -1] }
  /// 右上に一マス進む。
  public static var upRight: Self { [-1, 1] }
  /// 左下に一マス進む。
  public static var downLeft: Self { [1, -1] }
  /// 右下に一マス進む。
  public static var downRight: Self { [1, 1] }

  /// 行と列に指定した移動量を加えた座標を返す。盤面の範囲は調べない。
  public func moved(_ offset: Self) -> Self {
    Self(row: row + offset.row, column: column + offset.column)
  }
}

// MARK: - Neighbors

extension GridPosition where Scalar: SignedInteger {
  /// 盤面の範囲を問わず、上・左・右・下の順に四近傍を返す。
  public var fourNeighbors: [Self] {
    [
      /*         */ moved(.up), /*        */
      moved(.left), /* self */ moved(.right),
      /*         */ moved(.down), /*        */
    ]
  }

  /// 盤面の範囲を問わず、左上から行優先で八近傍を返す。
  public var eightNeighbors: [Self] {
    [
      moved(.upLeft), moved(.up), moved(.upRight),
      moved(.left), /*   self   */ moved(.right),
      moved(.downLeft), moved(.down), moved(.downRight),
    ]
  }

  /// 盤面の範囲を問わず、左上・右上・左下・右下の順に斜め四近傍を返す。
  public var diagonalNeighbors: [Self] {
    [
      moved(.upLeft), /*     */ moved(.upRight),
      /*                self                 */
      moved(.downLeft), /*   */ moved(.downRight),
    ]
  }
}

// MARK: - Distance

extension GridPosition where Scalar: SignedNumeric {
  /// ユークリッド距離の二乗を返す。整数の場合は結果が Scalar に収まること。
  public func squaredDistance(to other: Self) -> Scalar {
    let dr = row - other.row
    let dc = column - other.column
    return dr * dr + dc * dc
  }
}

extension GridPosition where Scalar: SignedNumeric & Comparable {
  /// 四近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  public func manhattanDistance(to other: Self) -> Scalar {
    abs(row - other.row) + abs(column - other.column)
  }

  /// 八近傍で障害物がないときの最短距離を返す。整数の場合は結果が Scalar に収まること。
  public func chebyshevDistance(to other: Self) -> Scalar {
    Swift.max(abs(row - other.row), abs(column - other.column))
  }
}

// MARK: - GridOrientation

public enum GridOrientation: CaseIterable {
  case up
  case down
  case left
  case right
  case upMirrored
  case downMirrored
  case leftMirrored
  case rightMirrored

  /// 鏡映を含めず、元の向きから時計回りに 90 度ずつ進む 4 方向を返す。
  public static var directions: [Self] { [.up, .right, .down, .left] }
}

// MARK: - Grid

private func gridPositions(height: Int, width: Int) -> some Sequence<GridPosition<Int>> {
  (0..<height).lazy.flatMap { row in
    (0..<width).lazy.map { GridPosition(row: row, column: $0) }
  }
}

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
    Self(cells: [[Character]].stdin(rows: rows, columns: columns))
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

  subscript(_ position: GridPosition<Int>) -> Character {
    get { self[position.row, position.column] }
    set { self[position.row, position.column] = newValue }
  }
}

public extension Grid {
  var height: Int { cells.count }
  var width: Int { cells.first?.count ?? 0 }

  func contains(_ position: GridPosition<Int>) -> Bool {
    cells.indices.contains(position.row) && (0..<width).contains(position.column)
  }

  func row(_ index: Int) -> [Character] { cells[index] }

  func column(_ index: Int) -> [Character] { cells.map { $0[index] } }

  fileprivate var positions: some Sequence<GridPosition<Int>> {
    gridPositions(height: height, width: width)
  }

  func coordinates() -> [GridPosition<Int>] {
    Array(positions)
  }
}

// MARK: - Grid の変換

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

// MARK: - GridLayer

public struct GridLayer {
  let character: Character
  let grid: Grid
  private(set) var isInverted = false
  // (astra) 文字による選択は遅延評価する。文字だけで表せない領域には選択座標を保持する。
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
  public var height: Int { grid.height }
  public var width: Int { grid.width }

  /// レイヤーに含まれるマスを通行可能とする。
  public subscript(_ row: Int, _ column: Int) -> Bool {
    self[GridPosition(row: row, column: column)]
  }
}

extension GridLayer {
  private var positions: some Sequence<GridPosition<Int>> {
    grid.positions.lazy.filter { self[$0] }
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
    // (astra) 連結成分ごとに盤面全体を走査しない。反転時は領域の外側を調べる。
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
      height: height - box.rows.count + 1, width: width - box.columns.count + 1)
    return origins.map { offset in Set(shape.lazy.map { $0 &+ offset }) }
  }

  private func isSelected(_ position: GridPosition<Int>) -> Bool {
    grid.contains(position) && self[position]
  }

  public func fourNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.fourNeighbors.filter(isSelected)
  }

  public func eightNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.eightNeighbors.filter(isSelected)
  }

  public func diagonalNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.diagonalNeighbors.filter(isSelected)
  }

  /// 選択領域を上下左右に一マス広げる。盤面外には広げない。
  public func dilated() -> Self {
    let outside = inverted()
    var result = Set<GridPosition<Int>>()
    for p in positions {
      result.insert(p)
      result.formUnion(outside.fourNeighbors(of: p))
    }
    return selecting(result)
  }

  /// 盤面外は未選択として、上下左右すべてが選択されたマスだけを残す。
  public func eroded() -> Self {
    return selecting(Set(positions.filter { fourNeighbors(of: $0).count == 4 }))
  }

  // MARK: - 四近傍の連結成分

  private func component(
    from start: GridPosition<Int>, visited: inout Set<GridPosition<Int>>
  ) -> Set<GridPosition<Int>> {
    var cells: Set<GridPosition<Int>> = [start]
    var stack = [start]
    visited.insert(start)
    while let p = stack.popLast() {
      for q in fourNeighbors(of: p) where visited.insert(q).inserted {
        cells.insert(q)
        stack.append(q)
      }
    }
    return cells
  }

  /// 始点を含む四近傍の連結成分を返す。盤面外や未選択の始点なら空にする。
  public func floodFill(from position: GridPosition<Int>) -> Self {
    guard isSelected(position) else { return selecting([]) }
    var visited = Set<GridPosition<Int>>()
    return selecting(component(from: position, visited: &visited))
  }

  public func connectedComponents() -> [Self] {
    var visited = Set<GridPosition<Int>>()
    var result = [Self]()
    for p in positions where !visited.contains(p) {
      result.append(selecting(component(from: p, visited: &visited)))
    }
    return result
  }
}
