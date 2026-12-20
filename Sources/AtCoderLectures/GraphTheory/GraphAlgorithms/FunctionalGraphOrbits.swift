extension FunctionalGraphProtocol {
  /// 始点自身を含め、訪問できる異なる頂点数を返す。
  func reachableCount(from start: Int) -> Int { fatalError() }

  /// 各サイクルを辺の向きに沿った頂点列で一度ずつ返す。
  ///
  /// - Complexity: 遷移先を定数時間で取得できるとき、時間・追加領域ともに O(V)。
  func cycles() -> [[Int]] {
    var owner = [Int](repeating: -1, count: vertexCount)
    var result: [[Int]] = []

    for start in 0..<vertexCount where owner[start] == -1 {
      var v = start
      while owner[v] == -1 {
        owner[v] = start
        v = successor(of: v)
      }

      // 今回の探索で訪れた頂点に戻った場合だけ、新しい閉路がある。
      guard owner[v] == start else { continue }
      let first = v
      var cycle: [Int] = []
      repeat {
        cycle.append(v)
        v = successor(of: v)
      } while v != first
      result.append(cycle)
    }
    return result
  }

  /// 始点からの列をサイクルに入る前と一周分に分ける。
  func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) { fatalError() }
}
