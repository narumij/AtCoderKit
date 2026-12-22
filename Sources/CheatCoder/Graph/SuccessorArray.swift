import SwiftGraph

public extension Array where Element == Int {
  /// 閉路上の頂点を番号順に列挙
  @available(*, deprecated, renamed: "cycleVertices()")
  func 閉路上の頂点() -> [Int] {
    cycleVertices()
  }

  /// 各閉路を最小番号の頂点から遷移順に列挙
  @available(*, deprecated, renamed: "cycles()")
  func 閉路列挙() -> [[Int]] {
    cycles()
  }

  /// 指定回数だけ進んだ頂点
  @available(*, deprecated, renamed: "successor(of:steps:)")
  func 遷移先(of start: Int, steps: Int) -> Int {
    successor(of: start, steps: steps)
  }

  /// 各頂点から自身を含めて到達できる頂点数
  @available(*, deprecated, renamed: "reachableCounts()")
  func 到達可能頂点数() -> [Int] {
    reachableCounts()
  }

  /// 閉路に入る前の列と閉路の一周分
  @available(*, deprecated, renamed: "orbit(from:)")
  func 軌道(from start: Int) -> (prefix: [Int], cycle: [Int]) {
    orbit(from: start)
  }
}
