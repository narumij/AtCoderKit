import AlgorithmsAdvance
import XCTest

final class RankedPathReductionsTests: XCTestCase {
  func testEveryRangePreservesOrder() {
    let words = ["a", "a", "ab", "c", "ca", "cb", "d"]
    let paths = RankedPathReductions(
      root: words[...], identity: "", combine: +, count: { $0.count },
      aggregate: { $0.joined() },
      children: { [$0.prefix(1), $0.prefix(0), $0.dropFirst(1).prefix(1), $0.dropFirst(2)] }
    )
    for i in 0...words.count {
      XCTAssertEqual(paths.prefixReduction(i), words.prefix(i).joined())
      for j in i...words.count {
        XCTAssertEqual(paths.rangeReduction(i..<j), words[i..<j].joined())
      }
    }
    XCTAssertNil(paths.rangeReduction(-1..<0))
    XCTAssertNil(paths.prefixReduction(-1))
    XCTAssertNil(paths.prefixReduction(8))
  }

  // ABC356 D の小規模な全列挙と、60 桁の探索木での展開数を確認する。
  func testMaskedPopcount() {
    struct Node {
      let bits: Int
      let score: Int
    }
    var expansions = 0
    func paths(_ bits: Int, _ mask: Int) -> RankedPathReductions<Node, Int128> {
      RankedPathReductions(
        root: Node(bits: bits, score: 0), identity: 0, combine: +,
        count: { 1 << $0.bits },
        aggregate: { node in
          let size = 1 << node.bits
          let active = (mask & (size - 1)).nonzeroBitCount
          return Int128(size) * Int128(node.score) + Int128(size / 2) * Int128(active)
        },
        children: { node in
          expansions += 1
          let i = node.bits - 1
          return [Node(bits: i, score: node.score),
                  Node(bits: i, score: node.score + ((mask >> i) & 1))]
        })
    }
    for mask in 0..<32 {
      let tree = paths(5, mask)
      for i in 0...32 {
        for j in i...32 {
          let expected = (i..<j).reduce(0) { $0 + ($1 & mask).nonzeroBitCount }
          XCTAssertEqual(tree.rangeReduction(i..<j), Int128(expected))
        }
      }
    }
    let size = 1 << 60
    let tree = paths(60, size - 1)
    expansions = 0
    XCTAssertEqual(tree.rangeReduction(1..<(size - 1)), Int128(60) * Int128(size / 2) - 60)
    XCTAssertEqual(expansions, 119)
  }
}
