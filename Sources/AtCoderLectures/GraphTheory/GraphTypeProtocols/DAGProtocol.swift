/// 有向サイクルを持たないグラフ。適合する型が構築時に非巡回性を保証する。
public protocol DAGProtocol: DirectedGraphProtocol {
  /// 閉路がないため、必ず全頂点の順序を返せる。
  func topologicalOrder() -> [Int]
}
