import AlgorithmsAdvance
import XCTest

final class PathRankGridTests: XCTestCase {
  // ARC214 D. 右を下より先とした辞書順。上端から右端へ進む最初の経路は0点。
  private func grid(height h: Int, width w: Int) -> [[Int]] {
    var ways = Array(repeating: 1, count: w)
    var score = Array(repeating: Array(repeating: 0, count: w), count: h)
    for r in (0..<h).reversed() {
      if r < h - 1 {
        for c in (0..<(w - 1)).reversed() { ways[c] += ways[c + 1] }
      }
      score[r] = ways
    }
    for r in 0..<h {
      for c in 0..<w {
        // DR と RD の差は、その2歩の合流点から終点への道数。
        score[r][c] = r == 0 || c == w - 1 ? 0 : score[r-1][c+1] + score[r][c+1]
      }
    }
    return score
  }

  func testRectanglesAgainstRankedCombinations() throws {
    for h in 1...7 {
      for w in 1...7 {
        let a = grid(height: h, width: w)
        let ranks = try XCTUnwrap(rankedCombinations(of: h+w-2, taking: w-1))
        var k = 0
        while let steps = ranks.unrank(k) {
          var r = 0, c = 0, sum = a[0][0]
          for t in 0..<(h+w-2) {
            if c < steps.count && steps[c] == t { c += 1 } else { r += 1 }
            sum += a[r][c]
          }
          XCTAssertEqual(sum, k)
          k += 1
        }
        XCTAssertGreaterThan(k, 0)
      }
    }
  }

  func testLargestSquare() {
    let a = grid(height: 13, width: 13)
    XCTAssertTrue(a.joined().allSatisfy { $0 >= 0 })
    var expected = 0
    func visit(_ r: Int, _ c: Int, _ partial: Int) -> Bool {
      let sum = partial + a[r][c]
      if r == 12 && c == 12 {
        defer { expected += 1 }
        return sum == expected
      }
      if c < 12 && !visit(r, c+1, sum) { return false }
      return r == 12 || visit(r+1, c, sum)
    }
    XCTAssertTrue(visit(0, 0, 0))
    XCTAssertEqual(expected, 2_704_156)
  }
}
