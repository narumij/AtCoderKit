extension FunctionalGraphProtocol {
  /// 始点自身を含め、訪問できる異なる頂点数を返す。
  @inlinable
  public func reachableCount(from start: Int) -> Int {
    var seen = Set<Int>()
    var v = start
    while seen.insert(v).inserted { v = successor(of: v) }
    return seen.count
  }
}

extension FunctionalGraphProtocol where Self: NeighborEnumeration<Int> {
  /// 各頂点から到達できる頂点数を、自分自身を含めて返す。
  /// 各遷移を定数時間でたどれる場合、全始点を合わせて時間計算量は O(V)。
  @inlinable
  public func reachableCounts() -> [Int] {
    var counts = [Int](repeating: 0, count: vertexCount)
    forEachSCC { group in
      // (astra) 閉路なら遷移先も同じ成分にあり、まだ 0。閉路の手前なら遷移先は集計済み。
      let count = group.count + counts[successor(of: group[group.startIndex])]
      for v in group { counts[v] = count }
    }
    return counts
  }
}

extension SuccessorLookup {
  /// 各サイクルを辺の向きに沿った頂点列で一度ずつ返す。
  ///
  /// - Complexity: 遷移先を定数時間で取得できるとき、時間・追加領域ともに O(V)。
  @inlinable
  public func cycles() -> [[Int]] {
    var owner = [Int](repeating: -1, count: vertexCount)
    var result: [[Int]] = []

    for start in 0..<vertexCount where owner[start] == -1 {
      var v = start
      while owner[v] == -1 {
        owner[v] = start
        v = successor(of: v)
      }

      // (astra) 今回の探索で訪れた頂点に戻った場合だけ、新しい閉路がある。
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
}
