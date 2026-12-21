// 保留：確認した用例は ABC309 B のみ。左上から時計回りという順序を他の問題でも使うか、
// SwiftGrid で盤面の操作として扱うかを、次の用例が出た時に検討する。

/// Lists the outer cells clockwise from the top left, visiting each cell once.
func perimeterCoordinates(height: Int, width: Int) -> [(row: Int, column: Int)] {
  guard height > 0, width > 0 else { return [] }
  var cells = (0..<width).map { (0, $0) }
  for i in 1..<height { cells.append((i, width - 1)) }
  if height > 1 {
    for j in (0..<(width - 1)).reversed() { cells.append((height - 1, j)) }
  }
  if width > 1 && height > 2 {
    for i in (1..<(height - 1)).reversed() { cells.append((i, 0)) }
  }
  return cells
}

/// 左上から時計回りに外周の座標を列挙する。1行・1列のときも同じマスは一度だけ返す。
@available(*, deprecated, renamed: "perimeterCoordinates(height:width:)")
func 外周座標(height: Int, width: Int) -> [(row: Int, column: Int)] {
  perimeterCoordinates(height: height, width: width)
}
