import CheatCoder
import SwiftGraph
import XCTest

final class EdgeListTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let edges = [(0, 1), (1, 2)]
    XCTAssertEqual(edges.隣接リスト(vertexCount: 3, directed: false), [[1], [0, 2], [1]])
    XCTAssertEqual(edges.連結成分分解(vertexCount: 3).count, 1)
    XCTAssertFalse(edges.閉路判定(vertexCount: 3))
    XCTAssertEqual(edges.橋と関節点(vertexCount: 3).articulationPoints, [1])
  }
}
