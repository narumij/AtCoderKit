/// 各頂点から出る辺がちょうど一本の有向グラフ。
@usableFromInline
protocol FunctionalGraphProtocol: DirectedGraphProtocol, SuccessorLookup {}
