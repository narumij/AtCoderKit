/// 各頂点からちょうど一本の辺が出るグラフ。
struct FunctionalGraph {
  /// 各頂点から一歩進んだ先を指定する。
  init(_ next: [Int]) { fatalError() }

  /// 一歩進んだ先を返す。
  func successor(of vertex: Int) -> Int { fatalError() }

  /// 非負の指定歩数だけ進んだ先を返す。0 歩なら元の頂点を返す。
  func successor(of vertex: Int, steps: Int) -> Int { fatalError() }

  /// 各サイクルを辺の向きに沿った頂点列で一度ずつ返す。
  func cycles() -> [[Int]] { fatalError() }

  /// 始点からの列をサイクルに入る前と一周分に分ける。
  func orbit(from start: Int) -> (prefix: [Int], cycle: [Int]) { fatalError() }

  /// 初めて到達するまでの歩数を返す。到達不能なら nil を返す。
  func distance(from start: Int, to goal: Int) -> Int? { fatalError() }

  /// 始点自身を含め、訪問できる異なる頂点数を返す。
  func reachableCount(from start: Int) -> Int { fatalError() }
}

// MARK: - 表現からの構築

extension FunctionalGraph {
  /// 各頂点の遷移先をそのまま使う。
  init(from next: SuccessorArray) { fatalError() }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from edges: EdgeList) { fatalError() }

  /// 出次数が 1 でない頂点があれば nil を返す。
  init?(from list: AdjacencyList) { fatalError() }
}
