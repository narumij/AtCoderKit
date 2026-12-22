import CheatCoder
import SwiftGraph
import XCTest

final class AdjacencyMatrixTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let matrix = [[0, 1, 7], [Int.max, 0, 2], [Int.max, Int.max, 0]]
    XCTAssertEqual(matrix.ワーシャルフロイド法(infinity: Int.max)[0][2], 3)
    XCTAssertEqual(Array(matrix.ワーシャルフロイド法の各段階(infinity: Int.max)).count, 4)
  }
}
