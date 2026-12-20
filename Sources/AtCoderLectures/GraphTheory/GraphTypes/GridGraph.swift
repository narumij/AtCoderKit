/// マスを頂点とするグラフ。座標は行、列の順で 0 始まり。
struct GridGraph {
  private let open: [[Bool]]
  private func valid(_ cell: SIMD2<Int>) -> Bool {
    open.indices.contains(cell.x) && open[cell.x].indices.contains(cell.y) && open[cell.x][cell.y]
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
  init(_ cells: [[Character]], wall: Character) { self.init(cells) { $0 != wall } }

  /// マスの文字から通行可能かを決める。
  init(_ cells: [[Character]], isPassable: (Character) -> Bool) {
    let width = cells.first?.count ?? 0
    precondition(cells.allSatisfy { $0.count == width })
    open = cells.map { $0.map(isPassable) }
  }

  /// 盤面の行数を返す。
  var height: Int { open.count }

  /// 盤面の列数を返す。
  var width: Int { open.first?.count ?? 0 }

  /// 上下左右のうち盤面内で通れるマスを返す。
  func fourNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { neighbors(cell, diagonal: false) }

  /// 上下左右と斜めのうち盤面内で通れるマスを返す。
  func eightNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { neighbors(cell, diagonal: true) }

  /// 上下左右での最小移動回数を返す。到達不能なら nil を返す。
  func distance(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> Int? {
    guard valid(start), valid(goal) else { return nil }
    return NeighborFunction(fourNeighbors(of:)).distance(from: start, to: goal)
  }

  /// 上下左右での最短経路を両端込みで返す。到達不能なら nil を返す。
  func shortestPath(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> [SIMD2<Int>]? {
    guard valid(start), valid(goal) else { return nil }
    return NeighborFunction(fourNeighbors(of:)).shortestPath(from: start, to: goal)
  }

  /// 上下左右でつながった通行可能なマスをまとめる。
  func connectedComponents() -> [[SIMD2<Int>]] {
    let cells = (0..<height).lazy.flatMap { r in (0..<width).lazy.map { SIMD2(r, $0) } }
    return components(cells.filter(valid), fourNeighbors(of:))
  }
}
