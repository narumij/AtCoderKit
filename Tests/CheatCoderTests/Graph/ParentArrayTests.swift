import CheatCoder
import SwiftGraph
import XCTest

final class ParentArrayTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let parents: [Int?] = [nil, 0, 0]
    XCTAssertEqual(parents.子一覧(), [[1, 2], [], []])
    XCTAssertEqual(parents.根までの経路(from: 1), [1, 0])
    XCTAssertEqual(parents.深さ(), [0, 1, 1])
    XCTAssertEqual(parents.祖先クエリ().lca(1, 2), 0)
  }
}
