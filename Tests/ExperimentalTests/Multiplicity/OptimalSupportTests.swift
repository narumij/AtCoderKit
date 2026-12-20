import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class OptimalSupportTests: XCTestCase {
  // nil は解なし。空の選択には費用 0 の解が一つある。
  private struct Support: Equatable {
    let cost: Int
    let required: Set<Int>
    let possible: Set<Int>

    static let empty = Self(cost: 0, required: [], possible: [])

    static func plan(_ index: Int, cost: Int) -> Self {
      Self(cost: cost, required: [index], possible: [index])
    }

    static func best(_ a: Self, _ b: Self) -> Self {
      if a.cost != b.cost { return a.cost < b.cost ? a : b }
      return Self(cost: a.cost, required: a.required.intersection(b.required),
                  possible: a.possible.union(b.possible))
    }

    func followed(by other: Self) -> Self {
      Self(cost: cost + other.cost, required: required.union(other.required),
           possible: possible.union(other.possible))
    }
  }

  private typealias Plan = (cost: Int, skills: [Int])

  private func solve(_ plans: [Plan], target: [Int]) -> Support? {
    let start = Array(repeating: 0, count: target.count)
    let layers = plans.indices.frontierReductions([start: Support.empty], merging: Support.best) {
      skills, current, i in
      let plan = plans[i]
      let next = skills.indices.map { min(target[$0], skills[$0] + plan.skills[$0]) }
      return [(skills, current), (next, current.followed(by: .plan(i, cost: plan.cost)))]
    }
    var last: Support?
    for layer in layers { last = layer[target] }
    return last
  }

  func testRequiredOptionalExcluded() {
    let plans: [Plan] = [(2, [1, 0]), (3, [0, 1]), (3, [0, 1]), (7, [1, 1])]
    XCTAssertEqual(solve(plans, target: [1, 1]), Support(cost: 5, required: [0], possible: [0, 1, 2]))
  }

  func testAgainstEveryOptimalSelection() throws {
    let choices: [Plan] = [(1, [1, 0]), (1, [0, 1]), (2, [1, 1]), (3, [2, 0])]
    for n in 0...5 {
      for plans in choices.repeatedCombinations(ofCount: n) {
        for goal in [[0, 0], [1, 1], [2, 1], [2, 2], [3, 2]] {
          var candidates: [(cost: Int, chosen: Set<Int>)] = []
          for mask in 0..<(1 << n) {
            let chosen = Set(plans.indices.filter { mask & (1 << $0) != 0 })
            guard goal.indices.allSatisfy({ j in
              chosen.reduce(0) { $0 + plans[$1].skills[j] } >= goal[j]
            }) else { continue }
            candidates.append((chosen.reduce(0) { $0 + plans[$1].cost }, chosen))
          }
          let result = solve(plans, target: goal)
          guard let cost = candidates.map(\.cost).min() else {
            XCTAssertNil(result)
            continue
          }
          let winners = candidates.filter { $0.cost == cost }
          let actual = try XCTUnwrap(result)
          XCTAssertEqual(actual.cost, cost)
          for i in plans.indices {
            XCTAssertEqual(actual.required.contains(i), winners.allSatisfy { $0.chosen.contains(i) })
            XCTAssertEqual(actual.possible.contains(i), winners.contains { $0.chosen.contains(i) })
          }
        }
      }
    }
  }

  func testMoreOptimalPathsThanIntCanCount() throws {
    let plans = (0..<70).flatMap { _ in [(1, [1]), (1, [1])] }
    let answer = try XCTUnwrap(solve(plans, target: [70]))
    XCTAssertEqual(answer.cost, 70)
    XCTAssertTrue(answer.required.isEmpty)
    XCTAssertEqual(answer.possible, Set(plans.indices))
  }

  func testSemiringLawsOnSmallSummaries() {
    typealias S = Support
    func add(_ a: S?, _ b: S?) -> S? {
      guard let a, let b else { return a ?? b }
      return S.best(a, b)
    }
    func multiply(_ a: S?, _ b: S?) -> S? {
      guard let a, let b else { return nil }
      return a.followed(by: b)
    }
    let states: [S?] = [nil, .empty, .plan(0, cost: 1), .plan(1, cost: 1),
                        .plan(2, cost: 2), S(cost: 1, required: [], possible: [0, 1])]
    for a in states {
      XCTAssertEqual(add(a, nil), a)
      XCTAssertEqual(add(a, a), a)
      XCTAssertEqual(multiply(a, .empty), a)
      XCTAssertNil(multiply(a, nil))
      for b in states {
        XCTAssertEqual(add(a, b), add(b, a))
        XCTAssertEqual(multiply(a, b), multiply(b, a))
        for c in states {
          XCTAssertEqual(add(add(a, b), c), add(a, add(b, c)))
          XCTAssertEqual(multiply(multiply(a, b), c), multiply(a, multiply(b, c)))
          XCTAssertEqual(multiply(a, add(b, c)), add(multiply(a, b), multiply(a, c)))
        }
      }
    }
  }
}
