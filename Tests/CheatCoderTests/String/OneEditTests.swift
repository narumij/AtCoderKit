import AlgorithmsAdvance
import AtCoderKit
import CheatCoder
import XCTest

final class OneEditTests: XCTestCase {
  func testOneEditAgainstDynamicProgramming() {
    let words = (0...4).flatMap { [0, 1].repeatedPermutations(ofCount: $0) }
    for s in words {
      for t in words {
        XCTAssertEqual(s.isWithinOneEdit(of: t), s.editDistance(to: t) <= 1, "\(s), \(t)")
      }
    }
    XCTAssertTrue("abcd".utf8.isWithinOneEdit(of: "abXcd".utf8))
    XCTAssertFalse("ab".isWithinOneEdit(of: "ba"))
  }
}
