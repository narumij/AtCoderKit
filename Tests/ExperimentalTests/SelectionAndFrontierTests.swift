import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SelectionAndFrontierTests: XCTestCase {
  // ABC274 C。分裂 i の子は 2i と 2i + 1。
  func testAmeba() {
    let parents = [1, 2, 3, 5]
    let depths = (1...(2 * parents.count + 1)).reduce(into: [Int]()) { prefix, id in
      prefix.append(id == 1 ? 0 : prefix[parents[id / 2 - 1] - 1] + 1)
    }
    XCTAssertEqual(depths, [0, 1, 1, 2, 2, 2, 2, 3, 3])
  }

  // ABC309 E。親から引き継げる残り世代数と自身の保険を比較する。
  func testFamilyAndInsurance() {
    let parent = [0, 1, 2, 1, 3, 3, 3]
    var own = Array(repeating: -1, count: parent.count)
    for (x, y) in [(1, 1), (1, 2), (4, 3)] {
      own[x - 1] = max(own[x - 1], y)
    }
    let remaining = parent.indices.reduce(into: [Int]()) { prefix, i in
      let inherited = i == 0 ? -1 : prefix[parent[i] - 1] - 1
      prefix.append(max(own[i], inherited))
    }
    XCTAssertEqual(remaining, [2, 1, 0, 3, -1, -1, -1])
    XCTAssertEqual(remaining.count { $0 >= 0 }, 4)
  }

  // ARC060 A / ABC044 C。平均との差が 0 のカードも、採否は別々に数える。
  func testCards() {
    for n in 0...6 {
      for cards in [-1, 0, 1].repeatedPermutations(ofCount: n) {
        let layers = cards.frontierReductions(0, unit: 1) { sum, x in [sum, sum + x] }
        let counts = layers.reduce([:]) { _, layer in layer }
        let ways = counts[0, default: 0] - 1
        XCTAssertEqual(ways, cards.reduceSubsets(0, +).count { $0 == 0 } - 1)
      }
    }
  }

  // ABC312 D。小さい入力に限って Int で全列挙と比較する。
  func testBrackets() {
    func step(_ balance: Int, _ c: Character) -> [Int] {
      var next = [Int]()
      if c != ")" { next.append(balance + 1) }
      if c != "(", balance > 0 { next.append(balance - 1) }
      return next
    }
    for n in 0...6 {
      for s in Array("()?").repeatedPermutations(ofCount: n) {
        let layers = s.frontierReductions(0, unit: 1, step)
        let ways = layers.reduce([:]) { _, layer in layer }[0, default: 0]
        let count = s.lazy.flatReduce(0, step).count { $0 == 0 }
        XCTAssertEqual(ways, count)
      }
    }
  }

  // AGC040 A。左右の連続長を求めるだけなら reductions で足りる。
  func testInequalities() {
    let signs = "<>>"
    let left = signs.reductions(0) { $1 == "<" ? $0 + 1 : 0 }
    let right = signs.reversed().reductions(0) { $1 == ">" ? $0 + 1 : 0 }
    XCTAssertEqual(zip(left, right.reversed()).map { max($0, $1) }.reduce(0, +), 3)
  }
}
