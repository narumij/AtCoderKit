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

extension ParentArrayTests {
  func testAncestorQueriesInForest() {
    let parents: [Int?] = [3, 0, 3, nil, 1, nil, 5, 6]
    let q = parents.ancestorQueries()
    for v in parents.indices {
      let path = parents.pathToRoot(from: v)
      for (k, u) in path.enumerated() { XCTAssertEqual(q.ancestor(v, k), u) }
      XCTAssertNil(q.ancestor(v, path.count))
      for u in parents.indices {
        let other = parents.pathToRoot(from: u)
        let common = path.first { other.contains($0) }
        XCTAssertEqual(q.lca(v, u), common)
        XCTAssertEqual(q.distance(v, u), common.map { path.firstIndex(of: $0)! + other.firstIndex(of: $0)! })
      }
    }
  }

  func testLongAncestorJump() {
    let parents: [Int?] = [nil] + (0..<65536).map { Optional($0) }
    let q = parents.ancestorQueries()
    XCTAssertEqual(q.ancestor(65536, 65536), 0)
    XCTAssertEqual(q.distance(65536, 1), 65535)
    XCTAssertNil(q.ancestor(65536, Int.max))
  }
}
