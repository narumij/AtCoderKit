import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class FlatReduceBlocksTests: XCTestCase {
  func testSingleBranchPropagatesBothLeafAndDeadEnd() throws {
    for stop in [50, 100] {
      let tree = try (0..<100).flatReduceBlocks(0, { state, i in
        i == stop ? [] : [state + 1]
      }, evaluating: { $0 }, identity: 0, combine: +)
      XCTAssertEqual(tree?.prefixReduction(1), stop == 100 ? 100 : nil)
    }
  }

  func testRepeatedConcatenationsKeepOrderAndMultiplicity() throws {
    var joins = 0
    let tree = try XCTUnwrap([0, 1].flatReduceBlocks(0, { v, depth in
      if depth == 0 { return [1, 2, 3] }
      return v == 3 ? [5, 4] : [4, 5]
    }, evaluating: { String($0) }, identity: "", combine: {
      joins += 1
      return $0 + $1
    }))
    // 45 と 54 を一度ずつ作り、三つの列を二回でつなぐ。
    XCTAssertEqual(joins, 4)
    XCTAssertEqual(tree.rangeReduction(0..<6), "454554")
    XCTAssertEqual(tree.rangeReduction(1..<5), "5455")
  }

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
