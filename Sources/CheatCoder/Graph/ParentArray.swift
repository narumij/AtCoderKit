import SwiftGraph

public extension Array where Element == Int? {
  /// 各頂点の子を番号順に列挙
  @available(*, deprecated, renamed: "children()")
  func 子一覧() -> [[Int]] {
    children()
  }

  /// 指定した頂点から根までの経路
  @available(*, deprecated, renamed: "pathToRoot(from:)")
  func 根までの経路(from start: Int) -> [Int] {
    pathToRoot(from: start)
  }

  /// 根の深さを 0 とした各頂点の深さ
  @available(*, deprecated, renamed: "depths()")
  func 深さ() -> [Int] {
    depths()
  }

  /// 祖先、最小共通祖先、頂点間距離の問い合わせを準備
  @available(*, deprecated, renamed: "ancestorQueries()")
  func 祖先クエリ() -> (ancestor: (Int, Int) -> Int?, lca: (Int, Int) -> Int?, distance: (Int, Int) -> Int?) {
    ancestorQueries()
  }
}
