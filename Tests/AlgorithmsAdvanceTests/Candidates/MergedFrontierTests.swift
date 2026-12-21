import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class MergedFrontierTests: XCTestCase {
  func testCountsAndReachability() {
    let a = [0, 3, 3, -3]
    let counts = a.frontierReductions(0, unit: 1) { s, x in [s, s + x] }
    let summed = a.frontierReductions([0: 1], merging: +) { s, n, x in [(s, n), (s+x, n)] }
    XCTAssertEqual(Array(summed), Array(counts))
    let reachable = a.frontierReductions([0: true], merging: { $0 || $1 }) { s, b, x in
      [(s, b), (s+x, b)]
    }
    XCTAssertEqual(reachable.map { Set($0.keys) }, counts.map { Set($0.keys) })
  }

  func testEmptyLayerAndNoLookahead() {
    var calls = 0
    let layers = [1, 2].frontierReductions([0: 4], merging: min) { _, _, _ -> [(Int, Int)] in
      calls += 1
      return []
    }
    XCTAssertEqual(Array(layers.prefix(1)), [[0: 4]])
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(layers), [[0: 4], [:], [:]])
    XCTAssertEqual(calls, 1)
  }

  func testMinAndMaxAgainstEveryPath() {
    let weights = [2, -4, 3, 0, 2]
    for merge in [min, max] as [(Int, Int) -> Int] {
      let layers = weights.frontierReductions([0: 0], merging: merge) { s, v, x in
        [(s, v), (1-s, v+x)]
      }
      for (i, layer) in layers.enumerated() {
        let all = weights.prefix(i).lazy.flatReduce((0, 0)) { p, x in
          [(p.0, p.1), (1-p.0, p.1+x)]
        }
        XCTAssertEqual(layer, Dictionary(all, uniquingKeysWith: merge))
      }
    }
  }

  // ARC114 D. 各座標の初期個数に境界の偶奇を加え、最終個数の偶奇を決める。
  func testMovingPieces() {
    func solve(_ pieces: [Int], _ boundaries: [Int]) -> Int? {
      var odd = Set(boundaries)
      for x in pieces { odd.formSymmetricDifference([x]) }
      let required = odd.sorted()
      let a = pieces.sorted()
      let layers = a.indices.frontierReductions([0: 0], merging: min) { j, cost, i in
        // i - j が奇数なら直前のコマと対にする。
        if (i - j) % 2 == 1 { return [(j, cost + a[i] - a[i-1])] }
        var next = [(j, cost)]
        if j < required.count { next.append((j+1, cost + abs(a[i]-required[j]))) }
        return next
      }
      return layers.reduce([Int: Int]()) { _, layer in layer }[required.count]
    }
    XCTAssertEqual(solve([2, -1], [-2, 2]), 4)
    XCTAssertEqual(solve([2, 2], [5, 8]), 9)
    XCTAssertNil(solve([1, 3, 5], [0, 2, 4, 6]))
    XCTAssertEqual(solve([3, 4, 5, 6], [3, 4, 5, 6]), 2)
  }

  func testMergingBeforeANonlinearStepChangesTheAnswer() {
    let layers = [0, 1].frontierReductions([0: 1], merging: +) { state, value, stage in
      stage == 0 ? [(state, value), (state, value)] : [(state, value * value)]
    }
    let paths = [0, 1].lazy.flatReduce(1) { value, stage in
      stage == 0 ? [value, value] : [value * value]
    }
    XCTAssertEqual(layers.reduce([:]) { _, layer in layer }[0], 4)
    XCTAssertEqual(paths.reduce(0, +), 2)
  }
}
