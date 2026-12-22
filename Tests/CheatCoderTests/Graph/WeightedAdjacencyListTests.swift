import CheatCoder
import SwiftGraph
import XCTest

final class WeightedAdjacencyListTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let weightedEdges = [(0, 1, 1), (1, 2, 2), (0, 2, 7)]
    let weighted = weightedEdges.重み付き隣接リスト(vertexCount: 3, directed: false)
    XCTAssertEqual(weightedEdges.クラスカル法(vertexCount: 3)?.weight, 3)
    XCTAssertEqual(weightedEdges.ベルマンフォード法(vertexCount: 3, from: 0).distances, [0, 1, 3])
    XCTAssertEqual(weighted.ダイクストラ法(from: 0).path(to: 2), [0, 1, 2])
    XCTAssertEqual(weighted.最短距離(from: 0), [0, 1, 3])
  }
}
