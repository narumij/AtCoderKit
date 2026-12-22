// 四近傍・八近傍の重みなしのグリッドグラフに対応する。
// (astra) g[row][column] は長方形の文字盤面。行・列は 0 始まり。

// MARK: - グリッドグラフの近傍

extension Array where Element == [Character] {
  /// 盤面内の四近傍を上・左・右・下の順に返す。壁の判定はしない。時間 O(1)。
  public func fourNeighbors(of p: (Int, Int)) -> [(Int, Int)] {
    let (r, c) = p
    return [(r - 1, c), (r, c - 1), (r, c + 1), (r + 1, c)].filter {
      indices.contains($0.0) && self[$0.0].indices.contains($0.1)
    }
  }
}

extension Array where Element == [Character] {
  /// 盤面内の八近傍を行・列の順に返す。時間 O(1)。
  public func eightNeighbors(of p: (Int, Int)) -> [(Int, Int)] {
    let (r, c) = p
    return [(r - 1, c - 1), (r - 1, c), (r - 1, c + 1),
            (r, c - 1), (r, c + 1),
            (r + 1, c - 1), (r + 1, c), (r + 1, c + 1)].filter {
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

// MARK: - グリッドグラフの連結成分

extension Array where Element == [Character] {
  /// 条件を満たすマスを四近傍（斜めも含める場合は八近傍）で連結成分に分ける。時間 O(HW)。
  public func connectedComponents(
    includingDiagonals: Bool = false, isPassable: (Character) -> Bool
  ) -> [[(Int, Int)]] {
    var remaining = map { $0.map(isPassable) }
    var result = [[(Int, Int)]]()
    for r in indices {
      for c in self[r].indices where remaining[r][c] {
        remaining[r][c] = false
        var cells = [(r, c)]
        var head = 0
        while head < cells.count {
          let p = cells[head]
          head += 1
          let neighbors = includingDiagonals ? eightNeighbors(of: p) : fourNeighbors(of: p)
          for (i, j) in neighbors where remaining[i][j] {
            remaining[i][j] = false
            cells.append((i, j))
          }
        }
        result.append(cells)
      }
    }
    return result
  }
}
