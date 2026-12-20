/// 頂点番号は 0..<vertexCount。隣接先を列挙する場合は出辺の終点を返す。
@usableFromInline
protocol DirectedGraphProtocol: OutgoingAdjacency {}
