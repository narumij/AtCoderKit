import CheatCoder
import SwiftGraph
import XCTest

final class AdjacencyListTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let g = [[1], [0, 2], [1]]
    XCTAssertEqual(g.最短距離(from: 0), [0, 1, 2])
    XCTAssertEqual(g.最短距離(fromAnyOf: [0, 1]), [0, 0, 1])
    XCTAssertEqual(g.幅優先探索(from: 0, maxDepth: 2), [0, 1, 2])
    XCTAssertEqual(g.幅優先探索の親(from: 0), [nil, 0, 1])
    XCTAssertEqual(g.最短経路数(from: 0, modulus: 1009), [1, 1, 1])
    XCTAssertEqual(g.深さ優先探索(from: 0).order, [0, 1, 2])
    XCTAssertEqual(g.二部グラフ判定()?.count, 1)
    XCTAssertNil(g.奇閉路())
    let dag = [[1], [2], []]
    XCTAssertEqual(dag.トポロジカルソート(), [0, 1, 2])
    XCTAssertEqual(dag.辞書順最小トポロジカルソート(), [0, 1, 2])
    XCTAssertEqual(g.強連結成分分解().map(\.count), [3])
  }
}
