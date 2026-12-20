import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class InverseTests: XCTestCase {
  // 0...k 個の表を持てば、和の大小に関係なく個数の小さい行から復元できる。
  private func layers(_ items: [Int], through k: Int) -> [[Int: Int]] {
    (0...k).map { size in
      var counts: [Int: Int] = [:]
      for choice in items.combinations(ofCount: size) {
        counts[choice.reduce(0, +), default: 0] += 1
      }
      return counts
    }
  }

  private func removing(_ w: Int, from layers: [[Int: Int]]) -> [[Int: Int]] {
    var result = layers
    for k in result.indices.dropFirst() {
      for (s, count) in result[k - 1] {
        result[k][s + w, default: 0] -= count
        if result[k][s + w] == 0 { result[k][s + w] = nil }
      }
    }
    return result
  }

  func testFixedCardinality() {
    for items in [-1, 0, 1, 2].repeatedPermutations(ofCount: 4) {
      let all = layers(items, through: 3)
      for i in items.indices {
        var rest = items
        let w = rest.remove(at: i)
        XCTAssertEqual(removing(w, from: all), layers(rest, through: 3))
      }
    }
  }

  func testLastRowAloneLosesInformation() {
    let a = [2, 2, 5], b = [1, 4, 4]
    XCTAssertEqual(layers(a + [3], through: 2)[2], layers(b + [3], through: 2)[2])
    XCTAssertNotEqual(layers(a, through: 2)[2], layers(b, through: 2)[2])
  }

  // 重さ w の一種類を 0...limit 個使う。nil は個数無制限。
  // 同種内の個体を区別しない。F(s)-F(s-w) では中間の項が相殺される。
  private func removing(_ w: Int, limit: Int?, from f: [Int]) -> [Int] {
    var g = f
    for s in f.indices where s >= w {
      g[s] -= f[s - w]
      if let limit {
        let shift = (limit + 1) * w
        if s >= shift { g[s] += g[s - shift] }
      }
    }
    return g
  }

  func testBoundedAndUnlimitedCopies() {
    let bound = 12
    for w in 1...4 {
      for limit: Int? in [0, 1, 2, 3, nil] {
        let types = [(2, 2), (w, limit ?? bound / w), (3, 3)]
        func histogram(_ kinds: [(Int, Int)]) -> [Int] {
          var result = Array(repeating: 0, count: bound + 1)
          for counts in kinds.map({ 0...$0.1 }).cartesianProduct() {
            let sum = kinds.indices.reduce(0) { $0 + kinds[$1].0 * counts[$1] }
            if sum <= bound { result[sum] += 1 }
          }
          return result
        }
        XCTAssertEqual(removing(w, limit: limit, from: histogram(types)),
                       histogram([types[0], types[2]]))
      }
    }
  }

  // frontierReductions の最終層だけを使い、任意の位置の一品を外す。
  func testSubsetFrontierAndSlidingWindow() {
    let items = [1, 3, 1, 2, 4, 1, 3, 5]
    let bound = 8
    func table(_ window: ArraySlice<Int>) -> [Int] {
      let layers = window.frontierReductions(0, unit: 1) { s, w in
        s + w <= bound ? [s, s + w] : [s]
      }
      let last = layers.reduce([:]) { _, next in next }
      return (0...bound).map { last[$0, default: 0] }
    }
    for i in items.indices {
      var rest = items
      let w = rest.remove(at: i)
      XCTAssertEqual(removing(w, limit: 1, from: table(items[...])), table(rest[...]))
    }
    for width in 1...items.count {
      var ways = table(items.prefix(width))
      for end in width..<items.count {
        ways = removing(items[end - width], limit: 1, from: ways)
        let w = items[end]
        for s in (w...bound).reversed() { ways[s] += ways[s - w] }
        XCTAssertEqual(ways, table(items[(end - width + 1)...end]))
      }
    }
  }

  func testMergedFrontierCannotAlwaysBeInverted() {
    func history(_ start: Int) -> [[Int: Int]] {
      Array([0, 1].frontierReductions(0, unit: 1) { state, step in
        step == 0 ? [start, start + 2] : [state % 2]
      })
    }
    let a = history(1), b = history(3)
    XCTAssertNotEqual(a[1], b[1])
    XCTAssertEqual(a[2], b[2])
  }
}
