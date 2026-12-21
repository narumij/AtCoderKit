// 負閉路のない重み付き有向・無向グラフに対応する。無向辺は対称に記録する。
// g[i][j] は頂点 i から j への辺の重み。辺がなければ infinity。

// MARK: - 重み付きグラフの全点対最短距離

extension Array {
  /// ワーシャルフロイド法で全点対の最短距離を返す。時間 O(V³)。
  /// 負閉路のない正方行列を渡す。有限の距離は infinity 未満で、途中の和は Weight に収まること。
  public func allPairsDistances<Weight: AdditiveArithmetic & Comparable>(
    infinity: Weight
  ) -> [[Weight]] where Element == [Weight] {
    allPairsDistances(infinity: infinity) { _, _ in }
  }

  /// 経由点 k を許可するたびに k と更新後の距離行列を渡す。時間 O(V³) に各処理の時間を加える。
  /// 行列の条件は allPairsDistances(infinity:) と同じ。全段階を保存すると空間 O(V³)。
  @discardableResult
  public func allPairsDistances<Weight: AdditiveArithmetic & Comparable>(
    infinity: Weight, afterEach: (Int, [[Weight]]) -> Void
  ) -> [[Weight]] where Element == [Weight] {
    var d = self
    for i in indices { d[i][i] = Swift.min(.zero, d[i][i]) }
    for k in indices {
      let row = d[k]
      for i in indices where i != k && d[i][k] != infinity {
        let toK = d[i][k]
        for j in indices where row[j] != infinity {
          let candidate = toK + row[j]
          if candidate < d[i][j] { d[i][j] = candidate }
        }
      }
      afterEach(k, d)
    }
    return d
  }
}
