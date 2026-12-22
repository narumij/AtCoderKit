import SwiftGraph

public extension Array where Element == [Int] {
  /// 各頂点までの最小辺数。未到達は nil
  @available(*, deprecated, renamed: "distances(from:)")
  func 最短距離(from start: Int) -> [Int?] {
    distances(from: start)
  }

  /// いずれかの始点からの最小辺数
  @available(*, deprecated, renamed: "distances(fromAnyOf:)")
  func 最短距離(fromAnyOf starts: some Sequence<Int>) -> [Int?] {
    distances(fromAnyOf: starts)
  }

  /// 指定した深さまでの訪問順
  @available(*, deprecated, renamed: "breadthFirstOrder(from:maxDepth:)")
  func 幅優先探索(from start: Int, maxDepth: Int = .max) -> [Int] {
    breadthFirstOrder(from: start, maxDepth: maxDepth)
  }

  /// 始点と未到達の頂点の親は nil
  @available(*, deprecated, renamed: "breadthFirstParents(from:)")
  func 幅優先探索の親(from start: Int) -> [Int?] {
    breadthFirstParents(from: start)
  }

  /// 多重辺を区別した経路数を正の法で割った余り
  @available(*, deprecated, renamed: "shortestPathCounts(from:modulus:)")
  func 最短経路数(from start: Int, modulus: Int) -> [Int] {
    shortestPathCounts(from: start, modulus: modulus)
  }

  /// 訪問順と各部分木の範囲
  @available(*, deprecated, renamed: "depthFirstOrder(from:)")
  func 深さ優先探索(from start: Int) -> (order: [Int], ranges: [Range<Int>?]) {
    depthFirstOrder(from: start)
  }

  /// 無向グラフの成分ごとの二色分け。できなければ nil
  @available(*, deprecated, renamed: "bipartitions()")
  func 二部グラフ判定() -> [(left: [Int], right: [Int])]? {
    bipartitions()
  }

  /// 無向グラフの奇閉路を一つ。なければ nil
  @available(*, deprecated, renamed: "oddCycle()")
  func 奇閉路() -> [Int]? {
    oddCycle()
  }

  /// 有向辺に沿う頂点順。閉路があれば nil
  @available(*, deprecated, renamed: "topologicalOrder()")
  func トポロジカルソート() -> [Int]? {
    topologicalOrder()
  }

  /// 辞書順最小の頂点順。閉路があれば nil
  @available(*, deprecated, renamed: "lexicographicallyFirstTopologicalOrder()")
  func 辞書順最小トポロジカルソート() -> [Int]? {
    lexicographicallyFirstTopologicalOrder()
  }

  /// 有向グラフの強連結成分を ACL で求める
  @available(*, deprecated, renamed: "stronglyConnectedComponents()")
  func 強連結成分分解() -> [[Int]] {
    stronglyConnectedComponents()
  }
}
