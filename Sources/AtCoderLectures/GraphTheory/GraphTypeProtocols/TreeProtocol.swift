/// 連結でサイクルのない無向グラフ。
protocol TreeProtocol: UndirectedGraphProtocol {}

extension TreeProtocol where Self: NeighborEnumeration<Int> {
  /// 二頂点を結ぶ唯一のパスを頂点列で返す。
  func path(from start: Int, to goal: Int) -> [Int] { fatalError() }

  /// 最も長いパスを頂点列で一本返す。
  func diameter() -> [Int] { fatalError() }

  /// 他の頂点までの最大距離が最小になる頂点を返す。
  func centers() -> [Int] { fatalError() }

  /// 取り除いた後の各成分の大きさが元の頂点数の半分以下になる頂点を返す。
  func centroids() -> [Int] { fatalError() }
}

extension Tree: TreeProtocol, NeighborEnumeration {
  /// 木の頂点数を返す。
  var vertexCount: Int { fatalError() }
}
