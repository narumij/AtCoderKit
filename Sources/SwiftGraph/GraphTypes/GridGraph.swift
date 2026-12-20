/// マスを頂点とするグラフ。座標は行、列の順で 0 始まり。
struct GridGraph {
  /// 長方形の盤面で指定した文字以外を通行可能にする。
  init(_ cells: [[Character]], wall: Character) { fatalError() }

  /// マスの文字から通行可能かを決める。
  init(_ cells: [[Character]], isPassable: (Character) -> Bool) { fatalError() }

  /// 盤面の行数を返す。
  var height: Int { fatalError() }

  /// 盤面の列数を返す。
  var width: Int { fatalError() }

  /// 上下左右のうち盤面内で通れるマスを返す。
  func fourNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { fatalError() }

  /// 上下左右と斜めのうち盤面内で通れるマスを返す。
  func eightNeighbors(of cell: SIMD2<Int>) -> [SIMD2<Int>] { fatalError() }

  /// 上下左右での最小移動回数を返す。到達不能なら nil を返す。
  func distance(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> Int? { fatalError() }

  /// 上下左右での最短経路を両端込みで返す。到達不能なら nil を返す。
  func shortestPath(from start: SIMD2<Int>, to goal: SIMD2<Int>) -> [SIMD2<Int>]? { fatalError() }

  /// 上下左右でつながった通行可能なマスをまとめる。
  func connectedComponents() -> [[SIMD2<Int>]] { fatalError() }
}
