import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class StateOutputSurveyTests: XCTestCase {
  // ABC362 C。下限からの増分を配り切れたときだけ、各段の出力が解になる。
  func testSumZero() {
    func solve(_ ranges: [ClosedRange<Int>]) -> [Int]? {
      let deficit = -ranges.reduce(0) { $0 + $1.lowerBound }
      guard deficit >= 0 else { return nil }
      let (left, values) = ranges.transduce(deficit) { left, range in
        let add = min(left, range.upperBound - range.lowerBound)
        return (left - add, range.lowerBound + add)
      }
      return left == 0 ? values : nil
    }
    let choices = [-2 ... -1, -1 ... 2, 0 ... 0, 1 ... 2]
    for ranges in choices.repeatedPermutations(ofCount: 4) {
      let possible = ranges.lazy._flatCollect().contains { $0.reduce(0, +) == 0 }
      let solution = solve(ranges)
      XCTAssertEqual(solution != nil, possible)
      if let solution {
        XCTAssertEqual(solution.count, ranges.count)
        XCTAssertTrue(zip(ranges, solution).allSatisfy { $0.contains($1) })
        XCTAssertEqual(solution.reduce(0, +), 0)
      }
    }
  }

  // ABC261 C。辞書の更新前の値がファイル名の接尾辞になる。
  func testNewFolder() {
    let names = ["newfile", "newfile", "newfolder", "newfile", "newfolder"]
    let files = names.transduce([String: Int]()) { counts, name in
      let n = counts[name, default: 0]
      var next = counts
      next[name] = n + 1
      return (next, n == 0 ? name : "\(name)(\(n))")
    }
    XCTAssertEqual(files.outputs, ["newfile", "newfile(1)", "newfolder", "newfile(2)", "newfolder(1)"])
  }

  // ABC290 B。辞退者は枠を消費しない。
  func testQualifiers() {
    let result = "xoxooo".transduce(2) { slots, c -> (Int, Character) in
      guard c == "o", slots > 0 else { return (slots, "x") }
      return (slots - 1, "o")
    }
    XCTAssertEqual(String(result.outputs), "xoxoxx")
  }

  // ABC240 D。ランのスタックと残数を更新し、各段で残数だけを出力する。
  func testStrangeBalls() {
    typealias State = (runs: [(value: Int, count: Int)], size: Int)
    func solve(_ balls: [Int]) -> [Int] {
      balls.transduce(State([], 0)) { previous, x in
        var state = previous
        state.size += 1
        if state.runs.last?.value == x {
          let n = state.runs.removeLast().count + 1
          if n == x { state.size -= n } else { state.runs.append((x, n)) }
        } else {
          state.runs.append((x, 1))
        }
        return (state, state.size)
      }.outputs
    }
    for balls in [2, 3, 4].repeatedPermutations(ofCount: 7) {
      var stack = [Int]()
      let expected = balls.map { x in
        stack.append(x)
        if stack.count >= x && stack.suffix(x).allSatisfy({ $0 == x }) {
          stack.removeLast(x)
        }
        return stack.count
      }
      XCTAssertEqual(solve(balls), expected)
    }
  }

  // ABC133 D。雨量自体が次の状態なので、最後の一辺を除いて履歴を取る。
  func testRain() {
    for rain in [0, 2, 4].repeatedPermutations(ofCount: 5) {
      let dams = rain.indices.map { (rain[$0] + rain[($0 + 1) % rain.count]) / 2 }
      let first = dams.reversed().reduce(0) { $1 - $0 }
      XCTAssertEqual(dams.dropLast().reductions(first) { 2 * $1 - $0 }, rain)
    }
  }

  // ARC036 C。現在の累積値から過去の最小値までと、最大値から現在までの距離。
  // 小さい入力の検算なので剰余を取らず Int で数える。
  func testRandomGenerator() {
    struct Gap: Hashable {
      let up, down: Int
      func adding(_ x: Int) -> Gap {
        Gap(up: max(0, up + x), down: max(0, down - x))
      }
    }
    for s in Array("01?").repeatedPermutations(ofCount: 5) {
      let rows = s.lazy.flatCollect { c in c == "?" ? [-1, 1] : [c == "0" ? -1 : 1] }
      let widths = rows.map { row in
        // 区間和は二つの累積和の差。絶対値の最大は両端の出現順によらない。
        let (low, high) = row.reductions(0, +).minAndMax()!
        return high - low
      }
      for k in 1...s.count {
        let layers = s.frontierReductions(Gap(up: 0, down: 0), unit: 1) { gap, c in
          let steps = c == "?" ? [-1, 1] : [c == "0" ? -1 : 1]
          return steps.map { gap.adding($0) }.filter { $0.up + $0.down <= k }
        }
        let last = layers.reduce([Gap: Int]()) { _, layer in layer }
        XCTAssertEqual(last.values.reduce(0, +), widths.filter { $0 <= k }.count)
      }
    }
  }

  // AGC005 A。最後の長さだけ必要なので、途中の出力を持たない。
  func testSTring() {
    for s in Array("ST").repeatedPermutations(ofCount: 8) {
      let counts = s.reduce(into: (open: 0, unmatched: 0)) { state, c in
        if c == "S" {
          state.open += 1
        } else if state.open > 0 {
          state.open -= 1
        } else {
          state.unmatched += 1
        }
      }
      var remaining = s
      while let i = remaining.indices.dropLast().first(where: {
        remaining[$0] == "S" && remaining[$0 + 1] == "T"
      }) {
        remaining.removeSubrange(i...(i + 1))
      }
      XCTAssertEqual(counts.open + counts.unmatched, remaining.count)
    }
  }
}
