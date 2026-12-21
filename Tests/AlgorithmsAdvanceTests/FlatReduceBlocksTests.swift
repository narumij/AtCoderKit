import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class FlatReduceBlocksTests: XCTestCase {
  func testOrderMultiplicityAndPruning() throws {
    let input = [99, 1, 2, 0, 3].dropFirst()
    func step(_ x: Int, _ y: Int) -> [Int] {
      x == 3 ? [] : [x, (x + y) % 4, x]
    }
    let expected = Array(input.lazy.flatReduce(0, step))
    let tree = try XCTUnwrap(input.flatReduceBlocks(0, step, evaluating: { [$0] },
                                                   identity: [], combine: +))
    for i in 0...expected.count {
      for j in i...expected.count {
        XCTAssertEqual(tree.rangeReduction(i..<j), Array(expected[i..<j]))
      }
    }
  }

  func testEmptyInputAndPrunedRoot() throws {
    for input in [[], [1], [1, 2]] {
      let tree = try input.flatReduceBlocks(0, { x, _ in x == 0 ? [1, 1] : [] },
                                            evaluating: { _ in 1 }, identity: 0, combine: +)
      XCTAssertEqual(tree?.prefixReduction(1), input.count < 2 ? 1 : nil)
      if input.count == 2 { XCTAssertNil(tree) }
    }
  }

  func testSharedSubsetSizes() throws {
    var calls = 0
    func step(_ size: Int, _: Int) -> [Int] {
      calls += 1
      return [size, size + 1]
    }
    let tree = try XCTUnwrap((0..<60).flatReduceBlocks(
      0, step, evaluating: { Int128($0) }, identity: 0, combine: +))
    XCTAssertEqual(calls, 1830)
    XCTAssertEqual(tree.count(tree.root), 1 << 60)
    XCTAssertEqual(tree.prefixReduction(1 << 60), Int128(60) << 59)
    XCTAssertEqual(tree.maxRight(from: 0) { $0 <= 1_000_000_000_000_000_000 },
                   36_397_208_481_162_321)
    XCTAssertEqual(calls, 1830)
  }
}
