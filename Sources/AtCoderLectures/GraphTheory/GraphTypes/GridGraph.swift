/// マスを頂点とするグラフ。座標は行、列の順で 0 始まり。
package struct GridGraph {
  package let height: Int
  package let width: Int
  private let open: (Int, Int) -> Bool

  /// 盤面を保持し、探索時に通行可否を問い合わせる。
  package init(_ grid: some GridRepresentation) {
    height = grid.height
    width = grid.width
    open = { grid[$0, $1] }
  }

  private func valid(_ cell: SIMD2<Int>) -> Bool {
    (0..<height).contains(cell.x) && (0..<width).contains(cell.y) && open(cell.x, cell.y)
  }
  private func neighbors(_ cell: SIMD2<Int>, diagonal: Bool) -> [SIMD2<Int>] {
    var result = [SIMD2<Int>]()
    for r in -1...1 {
      for c in -1...1 where (r != 0 || c != 0) && (diagonal || r == 0 || c == 0) {
        let p = SIMD2(cell.x + r, cell.y + c)
        if valid(p) { result.append(p) }
      }
    }
    return result
  }

  /// 長方形の盤面で指定した文字以外を通行可能にする。
  package init(_ cells: [[Character]], wall: Character) { self.init(cells) { $0 != wall } }

  /// マスの文字から通行可能かを決める。
  package init(_ cells: [[Character]], isPassable: (Character) -> Bool) {
    let width = cells.first?.count ?? 0
    precondition(cells.allSatisfy { $0.count == width })
    height = cells.count
    self.width = width
    let mask = cells.map { $0.map(isPassable) }
    open = { mask[$0][$1] }
  }

  /// 上下左右のうち盤面内で通れるマスを返す。
  package func fourNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { neighbors(cell, diagonal: false) }

  /// 上下左右と斜めのうち盤面内で通れるマスを返す。
  package func eightNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { neighbors(cell, diagonal: true) }

  /// 上下左右での最小移動回数を返す。到達不能なら nil を返す。
  package func distance(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> Int? {
    guard valid(start), valid(goal) else { return nil }
    return NeighborFunction(fourNeighbors(of:)).distance(from: start, to: goal)
  }

  /// 上下左右での最短経路を両端込みで返す。到達不能なら nil を返す。
  package func shortestPath(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> [SIMD2<Int>]? {
    guard valid(start), valid(goal) else { return nil }
    return NeighborFunction(fourNeighbors(of:)).shortestPath(from: start, to: goal)
  }

  /// 始点から上下左右にたどれるマスを返す。始点が盤面外か通行不能なら空にする。
  package func connectedComponent(containing start: SIMD2<Int>) -> [SIMD2<Int>] {
    guard valid(start) else { return [] }
    return components(CollectionOfOne(start), fourNeighbors(of:))[0]
  }

  /// 上下左右でつながった通行可能なマスをまとめる。
  package func connectedComponents() -> [[SIMD2<Int>]] {
    let cells = (0..<height).lazy.flatMap { r in (0..<width).lazy.map { SIMD2(r, $0) } }
    return components(cells.filter(valid), fourNeighbors(of:))
  }
}
