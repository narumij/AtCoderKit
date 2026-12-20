import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class UniformBlocksTests: XCTestCase {
  typealias Layer = [[Int]]

  // 全ての切り方について、各区間の経路を入口ごとに直接列挙する。
  private func validCuts(_ layers: [Layer]) -> [[Int]] {
    if layers.isEmpty { return [[]] }
    var cuts = [[Int]]()
    func split(_ start: Int, _ ends: [Int]) {
      if start == layers.count { cuts.append(ends); return }
      for end in (start + 1)...layers.count {
        let widths = layers[start].indices.map { v in
          layers[start..<end].reduce([v]) { nodes, edges in nodes.flatMap { edges[$0] } }.count
        }
        if widths[0] > 0 && Set(widths).count == 1 { split(end, ends + [end]) }
      }
    }
    split(0, [])
    return cuts
  }

  func testEveryPositiveCutIsFound() {
    let rows = [[], [0], [1], [0, 1]]
    let matrices = Array(rows.repeatedPermutations(ofCount: 2))
    for n in 0...3 {
      for layers in matrices.repeatedPermutations(ofCount: n) {
        let cuts = validCuts(layers)
        let blocks = uniformBlocks(layers)
        let finest = Set(cuts.joined()).sorted()
        XCTAssertEqual(blocks?.map { $0.end }, cuts.isEmpty ? nil : finest)
        if let blocks {
          XCTAssertTrue(cuts.contains(finest))
          XCTAssertEqual(cuts.count, 1 << max(0, blocks.count - 1))
          let paths = layers.reduce([0]) { nodes, edges in nodes.flatMap { edges[$0] } }
          XCTAssertEqual(blocks.map { $0.width }.reduce(1, *), paths.count)
        }
      }
    }
  }

  func testFirstUniformPrefixCanLeaveAnUnequalSuffix() {
    let a = [[0, 1], [0, 1]]
    let b = [[0], [0, 1]]
    XCTAssertEqual(uniformBlocks([a])?.first?.width, 2)
    XCTAssertNil(uniformBlocks([b]))
    XCTAssertEqual(uniformBlocks([a, b])?.map { $0.width }, [3])
    XCTAssertNil(uniformBlocks([b, a]))
  }

  func testRestoreWalksInDepthFirstOrder() throws {
    // 0 — 1 — 2。どの入口でも2歩で2通り。終点が同じでも途中の頂点が違う。
    let line = [[1], [0, 2], [1]]
    for pairs in 0...5 {
      let layers = Array(repeating: line, count: 2 * pairs)
      let blocks = try XCTUnwrap(uniformBlocks(layers))
      XCTAssertEqual(blocks.map { $0.width }, Array(repeating: 2, count: pairs))
      for start in line.indices {
        let expected = layers.selections { (path: [Int], edges) in edges[path.last ?? start] }
        for (rank, path) in expected.enumerated() {
          let digits = try XCTUnwrap(unrankProduct(blocks.map { $0.width }, at: rank))
          var restored = [Int]()
          for digit in digits {
            let v = restored.last ?? start
            let options = line[v].flatMap { w in line[w].map { [w, $0] } }
            restored += options[digit]
          }
          XCTAssertEqual(restored, path)
        }
      }
    }
  }

  func testEmptyAndOverflow() {
    XCTAssertNil(uniformBlocks([[[], []]]))
    XCTAssertEqual(uniformBlocks([[[0, 0], [1, 1]]])?.first?.width, 2)
    XCTAssertNil(uniformBlocks(Array(repeating: [[0, 0], [1]], count: Int.bitWidth)))
    let blocks = uniformBlocks(Array(repeating: [[0, 0], [1, 1]], count: Int.bitWidth))
    XCTAssertEqual(blocks?.count, Int.bitWidth)
  }
}
