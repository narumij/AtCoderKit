import Algorithms
import XCTest

final class PrefixMedianTests: XCTestCase {
  // ARC227 A. 各境界を通過する1の個数が隣接交換の費用になる。
  private func solve(_ a: [Int], _ b: [Int], _ c: [Int]) -> ([Int], Int) {
    let prefixes = zip(a.reductions(0, +), zip(b.reductions(0, +), c.reductions(0, +)))
    var cost = 0
    let medians = prefixes.map { x, pair in
      let (y, z) = pair
      let lo = min(x, y, z)
      let hi = max(x, y, z)
      cost += hi - lo
      return x + y + z - lo - hi
    }
    return (medians.adjacentPairs().map { $1 - $0 }, cost)
  }

  func testAgainstAdjacentSwapDistances() {
    for n in 1...3 {
      let words = Array((Array(repeating: 0, count: n) + Array(repeating: 1, count: n)).uniquePermutations())
      let distances = words.map { word in
        var queue = [word]
        var d = [word: 0]
        var i = 0
        while i < queue.count {
          let v = queue[i]
          i += 1
          for j in 1..<v.count where v[j-1] != v[j] {
            var u = v
            u.swapAt(j-1, j)
            if d[u] == nil {
              d[u] = d[v]! + 1
              queue.append(u)
            }
          }
        }
        return d
      }
      for i in words.indices {
        for j in words.indices {
          for k in words.indices {
            let (word, cost) = solve(words[i], words[j], words[k])
            func total(_ w: [Int]) -> Int {
              distances[i][w]! + distances[j][w]! + distances[k][w]!
            }
            XCTAssertTrue(words.contains(word))
            XCTAssertEqual(cost, total(word))
            XCTAssertEqual(cost, words.map(total).min())
          }
        }
      }
    }
  }
}
