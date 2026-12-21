// 上下左右に一歩ずつ移動する、重みなしのグリッドグラフに対応する。
// g[row][column] は長方形の文字盤面。行・列は 0 始まり。

// MARK: - グリッドグラフの四近傍

extension Array where Element == [Character] {
  /// 盤面内の四近傍を上・左・右・下の順に返す。壁の判定はしない。時間 O(1)。
  public func fourNeighbors(of p: (Int, Int)) -> [(Int, Int)] {
    let (r, c) = p
    return [(r - 1, c), (r, c - 1), (r, c + 1), (r + 1, c)].filter {
      indices.contains($0.0) && self[$0.0].indices.contains($0.1)
    }
  }
}

// MARK: - グリッドグラフの幅優先探索

extension Array where Element == [Character] {
  /// 通行可能なマスを上下左右に進む最短距離を返す。到達不能なら nil。時間 O(HW)。
  public func distances(from start: (Int, Int), isPassable: (Character) -> Bool) -> [[Int?]] {
    distances(fromAnyOf: [start], isPassable: isPassable)
  }

  /// 最寄りの始点からの距離を返す。盤面外や通行不能の始点は無視する。時間 O(HW + 始点数)。
  public func distances(
    fromAnyOf starts: some Sequence<(Int, Int)>, isPassable: (Character) -> Bool
  ) -> [[Int?]] {
    var d = map { [Int?](repeating: nil, count: $0.count) }
    var queue = [(Int, Int)]()
    for (r, c) in starts {
      guard indices.contains(r), self[r].indices.contains(c),
        d[r][c] == nil, isPassable(self[r][c]) else { continue }
      d[r][c] = 0
      queue.append((r, c))
    }
    var head = 0
    while head < queue.count {
      let p = queue[head]
      head += 1
      for (i, j) in fourNeighbors(of: p) where d[i][j] == nil && isPassable(self[i][j]) {
        d[i][j] = d[p.0][p.1]! + 1
        queue.append((i, j))
      }
    }
    return d
  }
}
