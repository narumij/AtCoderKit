// n と m は呼び出し側で読み取る。頂点番号の変換は実問題への適用時に検討する。

/// 各行に両端の頂点番号がある入力から構築する表現。
protocol EdgePairInput: GraphRepresentation {}

extension EdgeList: EdgePairInput {}
extension AdjacencyList: EdgePairInput {}
extension AdjacencyMatrix: EdgePairInput {}

extension UndirectedGraph where Representation: EdgePairInput {
  /// n 頂点の無向グラフを、各辺を一度ずつ記した m 行から読み込む。
  static func stdin(_ n: Int, _ m: Int) -> Self { fatalError() }
}

extension DirectedGraph where Representation: EdgePairInput {
  /// n 頂点の有向グラフを、始点と終点を記した m 行から読み込む。
  static func stdin(_ n: Int, _ m: Int) -> Self { fatalError() }
}

/// 各行に両端の頂点番号と重みがある入力から構築する表現。
protocol WeightedEdgeInput: WeightedGraphRepresentation {}

extension WeightedEdgeList: WeightedEdgeInput {}
extension WeightedAdjacencyList: WeightedEdgeInput {}

// 重み付き隣接行列は多重辺の扱いが未定。最小値や最後の重みを暗黙に選ばない。
extension WeightedGraph where Representation: WeightedEdgeInput {
  /// n 頂点の無向グラフを、両端と重みを一辺につき一度記した m 行から読み込む。
  static func stdin(_ n: Int, _ m: Int) -> Self { fatalError() }
}

extension WeightedDirectedGraph where Representation: WeightedEdgeInput {
  /// n 頂点の有向グラフを、始点、終点、重みを記した m 行から読み込む。
  static func stdin(_ n: Int, _ m: Int) -> Self { fatalError() }
}
