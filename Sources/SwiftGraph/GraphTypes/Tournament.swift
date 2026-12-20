/// 異なる二頂点の各組に一方向だけ辺があるトーナメント。
struct Tournament {
  /// 勝者から敗者への辺を指定する。過不足や重複があれば nil を返す。
  init?(vertexCount: Int, edges: [(Int, Int)]) { fatalError() }

  /// 頂点 u から v への辺があるかを返す。
  func beats(_ u: Int, _ v: Int) -> Bool { fatalError() }

  /// 指定した頂点の勝数を返す。
  func wins(of vertex: Int) -> Int { fatalError() }

  /// すべての頂点を一度ずつ通る有向パスを一本返す。
  func hamiltonianPath() -> [Int] { fatalError() }
}

// MARK: - 表現からの構築

extension Tournament {
  /// ループがある場合や、異なる二頂点の間の辺がちょうど一本でない場合は nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// ループがある場合や、異なる二頂点の間の辺がちょうど一本でない場合は nil を返す。
  init?(from matrix: AdjacencyMatrix) { fatalError() }
}
