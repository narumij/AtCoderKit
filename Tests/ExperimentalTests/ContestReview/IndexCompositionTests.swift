import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// output[i] = input[source[i]] を繰り返す。上位ビットから読めば中間表を保存せずに済む。
private func sources(_ source: [Int], times k: Int) -> [Int] {
  precondition(k >= 0)
  let bits = Int.bitWidth - k.leadingZeroBitCount
  return (0..<bits).reversed().reduce(Array(source.indices)) { p, bit in
    let odd = (k >> bit) & 1 == 1
    return p.map { j in odd ? source[p[j]] : p[j] }
  }
}

private func swapped(_ n: Int, _ left: some Sequence<Int>) -> [Int] {
  left.reduce(into: Array(0..<n)) { $0.swapAt($1, $1 + 1) }
}

final class IndexCompositionTests: XCTestCase {
  // ABC367 E。関数が全単射でない場合も含める。
  func testManyToOne() {
    for source in (0..<4).repeatedPermutations(ofCount: 4) {
      let a = [9, 2, 7, 3]
      var expected = a
      for k in 0...12 {
        XCTAssertEqual(sources(source, times: k).map { a[$0] }, expected)
        expected = source.map { expected[$0] }
      }
    }
    XCTAssertEqual(sources([1, 2, 0], times: Int.max), [1, 2, 0])
  }

  // ABC013 D。求めたいのは各出発点の行き先なので横線を下から読む。
  func testLadders() {
    for bars in (0..<3).repeatedPermutations(ofCount: 4) {
      let destinations = swapped(4, bars.reversed())
      for k in 0...7 {
        var expected = Array(0..<4)
        for _ in 0..<k {
          for b in bars {
            expected = expected.map { $0 == b ? b + 1 : ($0 == b + 1 ? b : $0) }
          }
        }
        XCTAssertEqual(sources(destinations, times: k), expected)
      }
    }
  }

  // AGC006 C。期待座標の隣接差は、ジャンプする点の左右で入れ替わる。
  func testRabbitExercise() {
    let x = [0, 1, 4, 9, 16]
    let gaps = x.adjacentPairs().map { $1 - $0 }
    for jumps in (1...3).repeatedPermutations(ofCount: 2) {
      let step = swapped(gaps.count, jumps.map { $0 - 1 })
      for k in 0...3 {
        let result = sources(step, times: k).map { gaps[$0] }.reductions(x[0], +)
        // 各ジャンプの左右を全列挙して平均と比較する。
        let outcomes = Array(repeating: jumps, count: k).joined().lazy.flatReduce(x) { a, i in
          [i - 1, i + 1].map { neighbor in
            var b = a
            b[i] = 2 * a[neighbor] - a[i]
            return b
          }
        }
        let sums = outcomes.reduce(Array(repeating: 0, count: x.count)) { zip($0, $1).map(+) }
        XCTAssertEqual(sums, result.map { $0 * (1 << (k * jumps.count)) })
      }
    }
  }
}
