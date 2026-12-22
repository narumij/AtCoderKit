import AlgorithmsExtra
import XCTest

final class ResultSelectionsTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalid(Int) }

  func testParents() {
    func depth(_ prefix: [Int], _ parent: Int) -> Result<Int, Failure> {
      if parent == -1 { return .success(0) }
      guard prefix.indices.contains(parent) else { return .failure(.invalid(prefix.count)) }
      return .success(prefix[parent] + 1)
    }
    XCTAssertEqual([Int]().resultSelections(depth), .success([]))
    XCTAssertEqual([-1, 0, 1, 0].resultSelections(depth), .success([0, 1, 2, 1]))
    let input = AnyIterator([-1, 2, 0].makeIterator())
    XCTAssertEqual(input.resultSelections(depth), .failure(.invalid(1)))
    XCTAssertEqual(input.next(), 0)
  }
}
