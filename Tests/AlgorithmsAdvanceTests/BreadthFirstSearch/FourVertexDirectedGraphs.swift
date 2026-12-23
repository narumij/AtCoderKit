import AlgorithmsExtra

// 各頂点の行き先は、自分以外の頂点の部分集合。4 行の直積で全 4096 通りを列挙する。
func fourVertexDirectedGraphs() -> some Sequence<[[Int]]> {
  let vertices = 0..<4
  return vertices.lazy.flatCollect { v in
    vertices.filter { $0 != v }.reduceSubsets([Int]()) { $0 + [$1] }
  }
}
