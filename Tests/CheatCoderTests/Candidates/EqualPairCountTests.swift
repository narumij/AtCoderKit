import AlgorithmsAdvance
import AlgorithmsExtra
import Algorithms
import XCTest

final class EqualPairCountTests: XCTestCase {
  func testSinglePass() {
    var iterator = [1, 2, 1, 1, 2].makeIterator()
    XCTAssertEqual(AnyIterator { iterator.next() }.equalPairCount(), 4)
    XCTAssertEqual([Int]().equalPairCount(), 0)
    XCTAssertEqual(repeatElement(0, count: 200_001).equalPairCount(), 20_000_100_000)
  }

  // AGC023 A と ARC119 C
  func testPrefixPairs() {
    for n in 0...7 {
      for a in [1, 2].repeatedPermutations(ofCount: n) {
        let signed = a.enumerated().map { $0.offset.isMultiple(of: 2) ? $0.element : -$0.element }
        for values in [signed, a.map { $0 == 1 ? -1 : 1 }] {
          var expected = 0
          for i in values.indices {
            for j in i..<n where values[i...j].reduce(0, +) == 0 { expected += 1 }
          }
          XCTAssertEqual(values.lazy.reductions(0, +).equalPairCount(), expected)
        }
      }
    }
  }

  // ARC104 B
  func testDNA() {
    let delta: [Character: SIMD2<Int>] = ["A": [1,0], "T": [-1,0], "C": [0,1], "G": [0,-1]]
    for s in ["", "AT", "ATCG", "AATTCCGG", "TACGAT"] {
      let states = s.lazy.reductions(SIMD2<Int>.zero) { $0 &+ delta[$1]! }
      let a = Array(s)
      var expected = 0
      for i in a.indices {
        for j in i..<a.count {
          let part = a[i...j]
          if part.count(where: { $0 == "A" }) == part.count(where: { $0 == "T" }),
             part.count(where: { $0 == "C" }) == part.count(where: { $0 == "G" }) {
            expected += 1
          }
        }
      }
      XCTAssertEqual(states.equalPairCount(), expected)
    }
  }
}
