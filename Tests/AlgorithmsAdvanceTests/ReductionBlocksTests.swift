import AlgorithmsAdvance
import XCTest

final class ReductionBlocksTests: XCTestCase {
  // ABC450 E の連結順。X = "ab", Y = "b" に含まれる a を数える。
  func testFibonacciWord() {
    var blocks = ReductionBlocks<Int>(identity: 0, combine: +)
    let a = blocks.leaf(1)
    let b = blocks.leaf(0)
    var x = blocks.concatenate(a, b)
    var y = b
    var first = "ab"
    var second = "b"
    for i in 3...88 {
      (x, y) = (y, blocks.concatenate(y, x))
      if i <= 10 { (first, second) = (second, second + first) }
    }
    let tree = blocks.reductions(at: y)
    let letters = Array(second)
    for l in 0...letters.count {
      for r in l...letters.count {
        XCTAssertEqual(tree.rangeReduction(l..<r), letters[l..<r].filter { $0 == "a" }.count)
      }
    }
    XCTAssertGreaterThan(tree.count(y), 1_000_000_000_000_000_000)
    XCTAssertEqual(tree.aggregate(y), 420196140727489673)
  }

  // 各部分集合の要素数をビットマスク順に並べる。残り桁数と確定した 1 の数で列を共有する。
  func testSubsetSizes() {
    var blocks = ReductionBlocks<Int128>(identity: 0, combine: +)
    var row = (0...60).map { blocks.leaf(Int128($0)) }
    while row.count > 1 {
      row = zip(row, row.dropFirst()).map { blocks.concatenate($0, $1) }
    }
    let tree = blocks.reductions(at: row[0])
    XCTAssertEqual(row[0] + 1, 1891)
    XCTAssertEqual(tree.prefixReduction(1 << 60), Int128(60) << 59)
    let limit: Int128 = 1_000_000_000_000_000_000
    let r = 36_397_208_481_162_321
    XCTAssertEqual(tree.maxRight(from: 0) { $0 <= limit }, r)
    XCTAssertEqual(tree.prefixReduction(r), limit - 24)
    XCTAssertEqual(tree.prefixReduction(r + 1), limit + 1)
  }
}
