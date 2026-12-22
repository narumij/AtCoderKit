import AcFoundation

// (astra) 入力は既定で 1 始まり。0 始まりなら indexBase: 0 を指定する。
// (astra) n, m と探索の始点・終点は呼び出し側で扱う。
private func readEdges(_ n: Int, _ m: Int, _ base: Int) -> EdgeList {
  EdgeList(vertexCount: n, edges: (0..<m).map { _ in (Int.stdin - base, Int.stdin - base) })
}
extension UndirectedGraph where Representation: EdgePairInput {
  /// 各辺を一度ずつ記した無向グラフを読み込む。
  public static func stdin(_ n: Int, _ m: Int, indexBase: Int = 1) -> Self {
    Representation.undirected(readEdges(n, m, indexBase))
  }
}
extension DirectedGraph where Representation: EdgePairInput {
  /// 各行を始点、終点の順に読み込む。
  public static func stdin(_ n: Int, _ m: Int, indexBase: Int = 1) -> Self {
    Representation.directed(readEdges(n, m, indexBase))
  }
}

public protocol WeightedEdgeInput: WeightedGraphRepresentation
where Weight: Comparable & AdditiveArithmetic & IOReader.Numeric {
  static func undirected(_ edges: WeightedEdgeList<Weight>) -> WeightedGraph<Self>
  static func directed(_ edges: WeightedEdgeList<Weight>) -> WeightedDirectedGraph<Self>
}
extension WeightedEdgeList: WeightedEdgeInput
where Weight: Comparable & AdditiveArithmetic & IOReader.Numeric {
  public static func undirected(_ edges: WeightedEdgeList<Weight>) -> WeightedGraph<Self> {
    .init(from: edges)
  }
  public static func directed(_ edges: WeightedEdgeList<Weight>) -> WeightedDirectedGraph<Self> {
    .init(from: edges)
  }
}
extension WeightedAdjacencyList: WeightedEdgeInput
where Weight: Comparable & AdditiveArithmetic & IOReader.Numeric {
  public static func undirected(_ edges: WeightedEdgeList<Weight>) -> WeightedGraph<Self> {
    .init(input: edges)
  }
  public static func directed(_ edges: WeightedEdgeList<Weight>) -> WeightedDirectedGraph<Self> {
    .init(from: edges.adjacency(directed: true))
  }
}
private func readWeightedEdges<W: IOReader.Numeric>(_ n: Int, _ m: Int, _ base: Int)
  -> WeightedEdgeList<W>
{
  WeightedEdgeList(
    vertexCount: n, edges: (0..<m).map { _ in (Int.stdin - base, Int.stdin - base, W.stdin) })
}
extension WeightedGraph where Representation: WeightedEdgeInput {
  /// 各行を両端と重みの順に読み込む。
  public static func stdin(_ n: Int, _ m: Int, indexBase: Int = 1) -> Self {
    Representation.undirected(readWeightedEdges(n, m, indexBase))
  }
}
extension WeightedDirectedGraph where Representation: WeightedEdgeInput {
  /// 各行を始点、終点、重みの順に読み込む。
  public static func stdin(_ n: Int, _ m: Int, indexBase: Int = 1) -> Self {
    Representation.directed(readWeightedEdges(n, m, indexBase))
  }
}
