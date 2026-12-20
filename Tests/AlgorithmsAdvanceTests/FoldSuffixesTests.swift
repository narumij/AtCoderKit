import XCTest
@testable import AlgorithmsAdvance

final class FoldSuffixesTests: XCTestCase {
  func testSharedSuffixesPreserveMultiplicity() throws {
    var visits = 0
    let count = try (0..<60).foldSuffixes(0) { sum, _ in
      visits += 1
      return [sum, sum + 1]
    } finish: { _ in 1 } combine: { $0.reduce(0, +) }
    XCTAssertEqual(count, 1 << 60)
    XCTAssertEqual(visits, 60 * 61 / 2)
  }

  func testDeadEndIsNotALeaf() throws {
    func count(_ input: [Int]) throws -> Int {
      try input.foldSuffixes(0, { _, _ in [Int]() }, finish: { _ in 1 }, combine: { $0.reduce(0, +) })
    }
    XCTAssertEqual(try count([]), 1)
    XCTAssertEqual(try count([1]), 0)
  }
}
