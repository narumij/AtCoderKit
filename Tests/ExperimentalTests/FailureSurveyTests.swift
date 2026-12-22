import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class FailureSurveyTests: XCTestCase {
  // AGC032 A。逆順に削除する。行き詰まれば途中の手順も使えない。
  func testLimitedInsertion() {
    func restore(_ target: [Int]) -> [Int]? {
      let undo = target.indices.maybeTransduce(target) { a, _ -> ([Int], Int)? in
        guard let i = a.indices.last(where: { a[$0] == $0 + 1 }) else { return nil }
        var next = a
        let value = next.remove(at: i)
        return (next, value)
      }
      return undo.map { Array($0.outputs.reversed()) }
    }
    func build(_ steps: [Int]) -> [Int] {
      steps.reduce(into: []) { a, j in a.insert(j, at: j - 1) }
    }

    for n in 1...5 {
      let choices = (1...n).map { 1...$0 }
      let reachable = Set(choices.cartesianProduct().map(build))
      for target in (1...n).repeatedPermutations(ofCount: n) {
        let steps = restore(target)
        XCTAssertEqual(steps != nil, reachable.contains(target))
        if let steps { XCTAssertEqual(build(steps), target) }
      }
    }
    // 左から消すと [2] が残り、可能な入力を棄却してしまう。
    XCTAssertEqual(restore([1, 2]), [1, 2])
    XCTAssertNil(restore([2, 2]))
  }

  // ABC265 B。到着後のボーナスで移動中の時間切れは取り消せない。
  func testExplore() {
    func time(_ initial: Int, _ steps: [(Int, Int)]) -> Int? {
      steps.maybeReduce(initial) { t, step in
        let (cost, bonus) = step
        return t > cost ? t - cost + bonus : nil
      }
    }
    XCTAssertNil(time(3, [(3, 100), (1, 0)]))
    XCTAssertEqual(time(4, [(3, 100), (1, 0)]), 100)
  }

  // ABC400 B。部分和を n 倍して 1 を加える。失敗後は乗算しない。
  func testGeometricSeries() {
    func sum(_ n: Int, _ m: Int) -> Int? {
      (0..<m).maybeReduce(1) { s, _ in
        let next = s * n + 1
        return next <= 1_000_000_000 ? next : nil
      }
    }
    XCTAssertEqual(sum(7, 3), 400)
    XCTAssertEqual(sum(999_999_999, 1), 1_000_000_000)
    XCTAssertNil(sum(1_000_000_000, 100))
    XCTAssertEqual(sum(1, 100), 101)
  }

  // ABC379 C。位置 x より前のマスには、x 以降の石を使えない。
  func testSowingStones() {
    func moves(_ n: Int, _ piles: [(x: Int, count: Int)]) -> Int? {
      let sorted = piles.sorted { $0.x < $1.x }
      let start = (stones: 0, moves: n * (n + 1) / 2)
      let end = sorted.maybeReduce(start) { state, pile in
        guard state.stones >= pile.x - 1, state.stones + pile.count <= n else { return nil }
        return (state.stones + pile.count, state.moves - pile.count * pile.x)
      }
      guard let end, end.stones == n else { return nil }
      return end.moves
    }
    for counts in (0...4).repeatedPermutations(ofCount: 4) {
      let piles = counts.indices.filter { counts[$0] > 0 }.map { ($0 + 1, counts[$0]) }
      let stones = piles.flatMap { repeatElement($0.0, count: $0.1) }
      let shifts = zip(1...4, stones).map { $0 - $1 }
      let possible = stones.count == 4 && shifts.allSatisfy { $0 >= 0 }
      XCTAssertEqual(moves(4, Array(piles.reversed())), possible ? shifts.reduce(0, +) : nil)
    }
  }

  // ARC089 C / ABC086 C。各区間の条件は独立していて、引き継ぐ状態がない。
  func testTraveling() {
    func feasible(_ plan: [(t: Int, x: Int, y: Int)]) -> Bool {
      plan.adjacentPairs().allSatisfy { a, b in
        let spare = b.t - a.t - abs(b.x - a.x) - abs(b.y - a.y)
        return spare >= 0 && spare.isMultiple(of: 2)
      }
    }
    XCTAssertTrue(feasible([(0, 0, 0), (3, 1, 2), (6, 1, 1)]))
    XCTAssertFalse(feasible([(0, 0, 0), (1, 0, 0), (4, 0, 0)]))
  }
}
