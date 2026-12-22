import CheatCoder
import SwiftGraph
import XCTest

final class SuccessorArrayTests: XCTestCase {
  @available(*, deprecated)
  func testAliases() {
    let next = [1, 2, 1]
    XCTAssertEqual(next.閉路上の頂点(), [1, 2])
    XCTAssertEqual(next.閉路列挙(), [[1, 2]])
    XCTAssertEqual(next.遷移先(of: 0, steps: 2), 2)
    XCTAssertEqual(next.到達可能頂点数(), [3, 2, 2])
    XCTAssertEqual(next.軌道(from: 0).prefix, [0])
  }
}
