import SwiftGraph

public extension Array where Element == (Int, Int) {
  /// 辺の入力順を保った隣接リスト
  @available(*, deprecated, renamed: "adjacencyList(vertexCount:directed:)")
  func 隣接リスト(vertexCount: Int, directed: Bool) -> [[Int]] {
    adjacencyList(vertexCount: vertexCount, directed: directed)
  }

  /// 無向グラフの連結成分。孤立点も含む
  @available(*, deprecated, renamed: "connectedComponents(vertexCount:)")
  func 連結成分分解(vertexCount: Int) -> [[Int]] {
    connectedComponents(vertexCount: vertexCount)
  }

  /// 無向グラフに閉路があるか
  @available(*, deprecated, renamed: "hasUndirectedCycle(vertexCount:)")
  func 閉路判定(vertexCount: Int) -> Bool {
    hasUndirectedCycle(vertexCount: vertexCount)
  }

  /// 橋の辺番号、関節点、各頂点を除いた後の連結成分数
  @available(*, deprecated, renamed: "lowlink(vertexCount:)")
  func 橋と関節点(vertexCount: Int) -> (
    bridges: [Int], articulationPoints: [Int], componentsAfterRemoval: [Int]
  ) {
    lowlink(vertexCount: vertexCount)
  }
}

public extension Array {
  /// 行き先と重みの組を並べた隣接リスト
  @available(*, deprecated, renamed: "adjacencyList(vertexCount:directed:)")
  func 重み付き隣接リスト<Weight>(vertexCount: Int, directed: Bool) -> [[(Int, Weight)]]
  where Element == (Int, Int, Weight) {
    adjacencyList(vertexCount: vertexCount, directed: directed)
  }

  /// 無向グラフの最小全域木の総重みと辺番号。非連結なら nil
  @available(*, deprecated, renamed: "minimumSpanningTree(vertexCount:)")
  func クラスカル法<Weight: AdditiveArithmetic & Comparable>(vertexCount: Int) -> (
    weight: Weight, edges: [Int])?
  where Element == (Int, Int, Weight) {
    minimumSpanningTree(vertexCount: vertexCount)
  }

  /// 負辺を許す最短距離。下限がない頂点は unbounded が true
  @available(*, deprecated, renamed: "bellmanFord(vertexCount:from:)")
  func ベルマンフォード法<Weight: AdditiveArithmetic & Comparable>(vertexCount: Int, from start: Int) -> (
    distances: [Weight?], unbounded: [Bool]
  )
  where Element == (Int, Int, Weight) {
    bellmanFord(vertexCount: vertexCount, from: start)
  }
}
