// (astra) 提出時はこのファイルを貼り付ける。座標は行・列の順で 0 始まり。
import AcFoundation

// MARK: - GridPosition

/// 行と列の座標
///
/// 左上を `[0, 0]` とし、下へ進むと行が、右へ進むと列が増えます。
/// 配列リテラルも `[行, 列]` の順です。
///
///     let p: GridPosition<Int> = [2, 3]
///     p.moved(.up)  // [1, 3]
public struct GridPosition<Scalar: SIMDScalar>: SIMD {

  /// SIMD の比較マスクの格納型
  public typealias MaskStorage = SIMD2<Scalar>.MaskStorage

  private var storage = SIMD2<Scalar>()

  /// 原点 `[0, 0]`
  public init() {}

  /// 行と列を指定した座標
  public init(row: Scalar, column: Scalar) {
    storage = SIMD2(row, column)
  }

  /// 座標の成分数（常に 2）
  public var scalarCount: Int { 2 }

  /// 座標の成分
  ///
  /// `0` で行、`1` で列を読み書きします。
  public subscript(index: Int) -> Scalar {
    get { storage[index] }
    set { storage[index] = newValue }
  }

  /// 行座標（下が正）
  public var row: Scalar {
    get { storage.x }
    set { storage.x = newValue }
  }

  /// 列座標（右が正）
  public var column: Scalar {
    get { storage.y }
    set { storage.y = newValue }
  }
}

// MARK: - Direction

extension GridPosition where Scalar: SignedNumeric {
  /// 上へ 1 マス
  public static var up: Self { [-1, 0] }
  /// 下へ 1 マス
  public static var down: Self { [1, 0] }
  /// 左へ 1 マス
  public static var left: Self { [0, -1] }
  /// 右へ 1 マス
  public static var right: Self { [0, 1] }

  /// 左上へ 1 マス
  public static var upLeft: Self { [-1, -1] }
  /// 右上へ 1 マス
  public static var upRight: Self { [-1, 1] }
  /// 左下へ 1 マス
  public static var downLeft: Self { [1, -1] }
  /// 右下へ 1 マス
  public static var downRight: Self { [1, 1] }

  /// 平行移動した座標
  ///
  /// 行と列にそれぞれ移動量を加えます。盤面の範囲は調べません。
  public func moved(_ offset: Self) -> Self {
    Self(row: row + offset.row, column: column + offset.column)
  }
}

// MARK: - Neighbors

extension GridPosition where Scalar: SignedInteger {
  /// 四近傍
  ///
  /// 上・左・右・下の順です。盤面外の座標も含みます。
  public var fourNeighbors: [Self] {
    [
      /*         */ moved(.up), /*        */
      moved(.left), /* self */ moved(.right),
      /*         */ moved(.down), /*        */
    ]
  }

  /// 八近傍
  ///
  /// 左上から行ごとに左から右へ進み、中心を飛ばします。盤面外の座標も含みます。
  public var eightNeighbors: [Self] {
    [
      moved(.upLeft), moved(.up), moved(.upRight),
      moved(.left), /*   self   */ moved(.right),
      moved(.downLeft), moved(.down), moved(.downRight),
    ]
  }

  /// 斜め四近傍
  ///
  /// 左上・右上・左下・右下の順です。盤面外の座標も含みます。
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
  /// ユークリッド距離の二乗
  ///
  /// 行の差と列の差をそれぞれ二乗して足します。整数では計算結果が `Scalar` に収まる必要があります。
  public func squaredDistance(to other: Self) -> Scalar {
    let dr = row - other.row
    let dc = column - other.column
    return dr * dr + dc * dc
  }
}

extension GridPosition where Scalar: SignedNumeric & Comparable {
  /// マンハッタン距離
  ///
  /// 行と列の差の絶対値の和です。障害物のない整数格子では、上下左右に移動する最短歩数です。
  /// 整数では計算結果が `Scalar` に収まる必要があります。
  public func manhattanDistance(to other: Self) -> Scalar {
    abs(row - other.row) + abs(column - other.column)
  }

  /// チェビシェフ距離
  ///
  /// 行と列の差の絶対値のうち大きい方です。障害物のない整数格子では、斜めも含めた最短歩数です。
  /// 整数では計算結果が `Scalar` に収まる必要があります。
  public func chebyshevDistance(to other: Self) -> Scalar {
    Swift.max(abs(row - other.row), abs(column - other.column))
  }
}

// MARK: - GridOrientation

/// 盤面の向き
///
/// 回転だけなら `directions`、鏡映も含めるなら `allCases` を使います。
/// 鏡映を含む向きでは、元の盤面を左右反転してから回転します。
public enum GridOrientation: CaseIterable {
  /// 元の向き
  case up
  /// 180 度回転
  case down
  /// 反時計回りに 90 度回転
  case left
  /// 時計回りに 90 度回転
  case right
  /// 左右反転
  case upMirrored
  /// 上下反転
  case downMirrored
  /// 主対角線に沿った反転（転置）
  case leftMirrored
  /// 副対角線に沿った反転
  ///
  /// 転置してから 180 度回転します。
  case rightMirrored

  /// 鏡映を含まない 4 方向
  ///
  /// 元の向きから時計回りに `.up`、`.right`、`.down`、`.left` の順です。
  public static var directions: [Self] { [.up, .right, .down, .left] }
}

// MARK: - Grid

private func gridPositions(height: Int, width: Int) -> some Sequence<GridPosition<Int>> {
  (0..<height).lazy.flatMap { row in
    (0..<width).lazy.map { GridPosition(row: row, column: $0) }
  }
}

/// 文字の盤面
///
/// 左上のマスは `grid[0, 0]` です。変換操作は元の盤面を変更せず、新しい盤面を返します。
///
///     let grid = Grid(cells: [Array("S."), Array("#G")])
///     grid[1, 0]  // "#"
///     grid.layer("G").coordinates()  // [[1, 1]]
public struct Grid {
  /// 行ごとの文字配列
  public internal(set) var cells: [[Character]]

  /// 文字配列から作る盤面
  ///
  /// - Precondition: すべての行の文字数が等しいこと。
  public init(cells: [[Character]]) {
    let width = cells.first?.count ?? 0
    precondition(cells.allSatisfy { $0.count == width })
    self.cells = cells
  }
}

extension Grid {
  /// 固定幅の盤面入力
  ///
  /// 各行から空白を含まない ASCII 文字を `columns` 個読み、直後に改行または入力の終端を要求します。
  /// 正の列数を指定すると、各行の先頭の空白や空行は読み飛ばします。
  public static func stdin(rows: Int, columns: Int) -> Self {
    Self(cells: [[Character]].stdin(rows: rows, columns: columns))
  }

  /// 行数だけを指定する盤面入力
  ///
  /// 改行を除き、空白もマスとして読みます。各行の幅は揃えてください。
  public static func stdin(rows: Int) -> Self {
    Self(cells: [[Character]].stdin(rows: rows))
  }
}

extension Grid {
  /// 指定した文字のレイヤー
  ///
  /// 作成時の盤面で `c` と一致するマスを選びます。判定はマスを参照するときに行います。
  ///
  ///     let walls = grid.layer("#")
  ///     let passable = walls.inverted()
  public func layer(_ c: Character) -> GridLayer {
    GridLayer(character: c, grid: self)
  }
}

public extension Grid {
  /// 行と列で指定したマスの文字
  ///
  /// 行と列は 0 始まりです。盤面内の位置を指定してください。
  subscript(_ row: Int, _ column: Int) -> Character {
    get { cells[row][column] }
    set { cells[row][column] = newValue }
  }

  /// 座標で指定したマスの文字
  ///
  /// 盤面内かどうかは `contains(_:)` で確認できます。
  subscript(_ position: GridPosition<Int>) -> Character {
    get { self[position.row, position.column] }
    set { self[position.row, position.column] = newValue }
  }
}

public extension Grid {
  /// 行数
  var height: Int { cells.count }
  /// 列数
  ///
  /// 行がなければ 0。
  var width: Int { cells.first?.count ?? 0 }

  /// 座標が盤面内にあるかどうか
  ///
  ///     let neighbors = p.fourNeighbors.filter(grid.contains)
  func contains(_ position: GridPosition<Int>) -> Bool {
    cells.indices.contains(position.row) && (0..<width).contains(position.column)
  }

  /// 指定した行の文字配列
  ///
  /// 左から右へ並びます。
  func row(_ index: Int) -> [Character] { cells[index] }

  /// 指定した列の文字配列
  ///
  /// 上から下へ並びます。
  func column(_ index: Int) -> [Character] { cells.map { $0[index] } }

  fileprivate var positions: some Sequence<GridPosition<Int>> {
    gridPositions(height: height, width: width)
  }

  /// 全マスの座標
  ///
  /// 左上から行ごとに左から右へ列挙します。
  func coordinates() -> [GridPosition<Int>] {
    Array(positions)
  }
}

// MARK: - Grid の変換

extension Grid {
  /// 盤面の転置
  ///
  /// 元の `[行, 列]` の文字は `[列, 行]` に移ります。
  public func transposed() -> Self {
    Self(cells: (0..<width).map(column))
  }

  /// 上下反転
  ///
  /// 行の順序を逆にします。
  public func flippedVertically() -> Self { Self(cells: cells.reversed()) }

  /// 左右反転
  ///
  /// 各行の文字の順序を逆にします。
  public func flippedHorizontally() -> Self {
    Self(cells: cells.map { Array($0.reversed()) })
  }

  /// 時計回りに 90 度回転
  public func rotatedClockwise() -> Self { transposed().flippedHorizontally() }

  /// 反時計回りに 90 度回転
  public func rotatedCounterclockwise() -> Self { transposed().flippedVertically() }

  /// 180 度回転
  public func rotated180() -> Self { flippedVertically().flippedHorizontally() }

  /// 指定した向きへの変換
  ///
  /// 鏡映を含む場合は左右反転してから回転します。
  ///
  ///     let rotations = GridOrientation.directions.map(grid.oriented)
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

  /// 盤面の平行移動
  ///
  /// 盤面の大きさは変えず、はみ出すマスは捨て、空いたマスは `"."` で埋めます。
  /// 例えば `[1, -2]` は下に 1 マス、左に 2 マスの移動です。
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

  /// 盤面の平行移動
  ///
  /// `translated(by:)` と同じ操作です。
  public func transformed(by offset: GridPosition<Int>) -> Self { translated(by: offset) }

  /// 行と列の範囲による切り出し
  ///
  /// 指定した範囲と盤面が重なる部分だけを残します。重ならなければ空の盤面を返します。
  public func cropped(rows: Range<Int>, columns: Range<Int>) -> Self {
    let r = rows.clamped(to: 0..<height)
    let c = columns.clamped(to: 0..<width)
    guard !r.isEmpty && !c.isEmpty else { return Self(cells: []) }
    return Self(cells: cells[r].map { Array($0[c]) })
  }

  /// 長方形の切り出し
  ///
  /// `GridLayer.boundingBox()` の結果をそのまま渡せます。盤面の外側は含みません。
  public func cropped(to rect: (rows: Range<Int>, columns: Range<Int>)) -> Self {
    cropped(rows: rect.rows, columns: rect.columns)
  }

  /// 盤面の四辺への余白の追加
  ///
  /// 各辺に `amount` マスずつ追加し、指定した文字で埋めます。幅は 0 以上で指定します。
  public func padded(by amount: Int, with character: Character) -> Self {
    precondition(amount >= 0)
    guard amount > 0 else { return self }
    let side = [Character](repeating: character, count: amount)
    let border = Array(
      repeating: [Character](repeating: character, count: width + 2 * amount), count: amount)
    return Self(cells: border + cells.map { side + $0 + side } + border)
  }

  /// 外周の余白の除去
  ///
  /// `"."` 以外のマスをすべて含む最小の長方形を切り出します。すべて `"."` なら空の盤面を返します。
  public func trimmed() -> Self {
    guard let rect = layer(".").inverted().boundingBox() else { return Self(cells: []) }
    return cropped(to: rect)
  }
}

// MARK: - GridLayer

/// 盤面上のマスの選択
///
/// 元の盤面と同じ座標を使います。添字で選択の有無を調べ、`coordinates()` で選んだマスを列挙できます。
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

  /// 指定座標の選択状態
  ///
  /// 盤面内の座標を指定してください。選択したマスなら `true` です。
  public subscript(_ position: GridPosition<Int>) -> Bool {
    let selected = region?.contains(position) ?? (grid[position] == character)
    return isInverted ? !selected : selected
  }

  /// 選択の反転
  ///
  /// 盤面内で選択と未選択を入れ替えます。
  ///
  /// - Complexity: 時間 O(1)。
  public func inverted() -> Self {
    var result = self
    result.isInverted.toggle()
    return result
  }
}

extension GridLayer {
  /// 元の盤面の行数
  public var height: Int { grid.height }
  /// 元の盤面の列数
  public var width: Int { grid.width }

  /// 指定した行と列の選択状態
  ///
  /// 盤面内の位置を指定してください。選択したマスなら `true` です。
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

  /// 選択したマスの数
  ///
  /// 文字で選択したレイヤーでは、参照するたびに盤面全体を調べます。
  public var count: Int {
    storedCount ?? positions.reduce(0) { n, _ in n + 1 }
  }

  /// 選択したマスがないかどうか
  ///
  /// 文字で選択したレイヤーでは、最初の 1 マスが見つかった時点で探索を終えます。
  public var isEmpty: Bool {
    if let storedCount { return storedCount == 0 }
    var iterator = positions.makeIterator()
    return iterator.next() == nil
  }

  /// 選択したマスの座標
  ///
  /// 元の盤面の左上から行ごとに左から右へ列挙します。
  public func coordinates() -> [GridPosition<Int>] { Array(positions) }

  /// 選択範囲の外接矩形
  ///
  /// 選んだマスをすべて囲む最小の長方形を、行と列の半開区間で返します。選択が空なら `nil` です。
  ///
  ///     if let box = grid.layer("#").boundingBox() {
  ///       let piece = grid.cropped(to: box)
  ///     }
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

  /// 平行移動だけで収まる全配置
  ///
  /// 外接矩形の左上を、配置先の左上から行ごとに左から右へ動かします。
  /// 各配置は選択したマスの座標の集合です。元の余白は含めず、向きは変えません。
  /// 選択が空のときや、外接矩形が収まらないときは空配列を返します。
  ///
  ///     let placements = GridOrientation.directions.flatMap { direction in
  ///       grid.oriented(direction).layer("#").placements(height: 4, width: 4)
  ///     }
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

  /// 選択したマスに限った四近傍
  ///
  /// 盤面外と未選択のマスを除き、上・左・右・下の順に返します。
  public func fourNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.fourNeighbors.filter(isSelected)
  }

  /// 選択したマスに限った八近傍
  ///
  /// 盤面外と未選択のマスを除き、左上から行ごとに左から右へ列挙します。
  public func eightNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.eightNeighbors.filter(isSelected)
  }

  /// 選択したマスに限った斜め四近傍
  ///
  /// 盤面外と未選択のマスを除き、左上・右上・左下・右下の順に返します。
  public func diagonalNeighbors(of position: GridPosition<Int>) -> [GridPosition<Int>] {
    position.diagonalNeighbors.filter(isSelected)
  }

  /// 選択領域の膨張
  ///
  /// 選択したマスを残し、上下左右に隣接する盤面内のマスを加えます。
  public func dilated() -> Self {
    let outside = inverted()
    var result = Set<GridPosition<Int>>()
    for p in positions {
      result.insert(p)
      result.formUnion(outside.fourNeighbors(of: p))
    }
    return selecting(result)
  }

  /// 選択領域の収縮
  ///
  /// 選択したマスのうち、上下左右の 4 マスすべてが選択されたものだけを残します。盤面外は未選択として扱います。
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

  /// 始点を含む連結成分
  ///
  /// 選択したマスを上下左右にたどります。始点が盤面外または未選択なら空のレイヤーを返します。
  public func floodFill(from position: GridPosition<Int>) -> Self {
    guard isSelected(position) else { return selecting([]) }
    var visited = Set<GridPosition<Int>>()
    return selecting(component(from: position, visited: &visited))
  }

  /// 四近傍の連結成分への分割
  ///
  /// 左上から行ごとに調べ、新しい成分を見つけた順に返します。斜めに接するだけのマスはつながりません。
  public func connectedComponents() -> [Self] {
    var visited = Set<GridPosition<Int>>()
    var result = [Self]()
    for p in positions where !visited.contains(p) {
      result.append(selecting(component(from: p, visited: &visited)))
    }
    return result
  }
}
