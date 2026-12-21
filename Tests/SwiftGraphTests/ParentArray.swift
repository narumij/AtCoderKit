import SwiftGraph
import XCTest

final class ParentArrayTests: XCTestCase {
  func testParents() {
    let parent = [2, 0, nil, 2]
    XCTAssertEqual(parent.children(), [[1], [], [0, 3], []])
    XCTAssertEqual(parent.pathToRoot(from: 1), [1, 0, 2])
    XCTAssertEqual(parent.depths(), [1, 2, 0, 1])
  }
}
