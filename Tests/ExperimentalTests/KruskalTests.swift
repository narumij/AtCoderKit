import XCTest

final class KruskalTests: XCTestCase {

  // 頂点 0, 1, 2 の三角形に、辺 2–3 をつないだグラフ。
  private let edges = [
    (u: 0, v: 1, w: 1),
    (u: 1, v: 2, w: 2),
    (u: 0, v: 2, w: 3),
    (u: 2, v: 3, w: 4),
  ]

  func test_ascendingOrderBuildsMinimumSpanningTree() {
    var weights: [Int] = []
    kruskal(
      count: 4,
      edges: edges.sorted { $0.w < $1.w },
      endpoints: { ($0.u, $0.v) }
    ) { edge in
      weights.append(edge.w)
    }

    // 0 と 2 は 0–1–2 でつながったので、重み 3 の辺を飛ばす。
    XCTAssertEqual(weights, [1, 2, 4])
  }

  func test_descendingOrderBuildsMaximumSpanningTree() {
    var weights: [Int] = []
    kruskal(
      count: 4,
      edges: edges.sorted { $0.w > $1.w },
      endpoints: { ($0.u, $0.v) }
    ) { edge in
      weights.append(edge.w)
    }

    XCTAssertEqual(weights, [4, 3, 2])
  }

  func test_disconnectedGraphBuildsForest() {
    let pairs = [(0, 0), (0, 1), (1, 0), (2, 3)]
    var accepted: [Int] = []
    kruskal(count: 4, edges: pairs.indices, endpoints: { pairs[$0] }) { i in
      accepted.append(i)
    }
    XCTAssertEqual(accepted, [1, 3])
  }
}
