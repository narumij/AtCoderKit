import AlgorithmsExtra
import XCTest

final class CollectLawsTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalid(Int) }
  private typealias Checked = Result<Int, Failure>

  // Optional の成功を候補一つ、失敗を候補なしと読む。
  private func choices<T>(_ value: T?) -> [T] {
    value.map { [$0] } ?? []
  }

  func testMapConcatenatesButCollectRequiresEveryPosition() {
    let parse: (String) -> Int? = { Int($0) }
    for n in 0...6 {
      for xs in ["1", "2", "x"].repeatedPermutations(ofCount: n) {
        let axes = xs.map { choices(parse($0)) }
        XCTAssertEqual(xs.compactMap(parse), axes.flatMap { $0 })
        XCTAssertEqual(choices(xs.compactCollect(parse)), Array(axes.flatCollect()))
        let checked = xs.enumerated().resultCollect { i, x -> Checked in
          guard let value = parse(x) else { return .failure(.invalid(i)) }
          return .success(value)
        }
        XCTAssertEqual(try? checked.get(), xs.compactCollect(parse))
        if let i = xs.firstIndex(of: "x") { XCTAssertEqual(checked, .failure(.invalid(i))) }
      }
    }
  }

  func testFlatCollectEqualsFoldingIndependentChoices() {
    let options = [[], [1], [1, 1], [2, 1]]
    for n in 0...4 {
      for axes in options.repeatedPermutations(ofCount: n) {
        let expected = axes.reduce([[]] as [[Int]]) { prefixes, axis in
          prefixes.flatMap { prefix in axis.map { prefix + [$0] } }
        }
        XCTAssertEqual(Array(axes.flatCollect()), expected)
        XCTAssertEqual(Array(axes.flatSelections { _, axis in axis }), expected)
        XCTAssertEqual(Array(axes.flatReduce([Int]()) { prefix, axis in
          axis.map { prefix + [$0] }
        }), expected)
      }
    }
  }

  func testFinalStatesAgreeButPartialHistoriesSurvivePruning() {
    func step(_ balance: Int, _ delta: Int) -> Int? {
      balance + delta < 0 ? nil : balance + delta
    }
    for n in 0...6 {
      for xs in [-1, 0, 1].repeatedPermutations(ofCount: n) {
        let end = xs.compactReduce(0, step)
        let path = xs.compactReductions(0, step)
        let ends = xs.flatReduce(0) { self.choices(step($0, $1)) }
        let visits = Array(xs.flatReductions(0) { self.choices(step($0, $1)) })
        XCTAssertEqual(choices(end), Array(ends))
        XCTAssertEqual(path, visits.count == n + 1 ? visits : nil)
        let checkedStep: (Int, Int) -> Checked = { balance, delta in
          guard let next = step(balance, delta) else { return .failure(.invalid(delta)) }
          return .success(next)
        }
        XCTAssertEqual(try? xs.resultReduce(0, checkedStep).get(), end)
        XCTAssertEqual(try? xs.resultReductions(0, checkedStep).get(), path)
      }
    }
  }

  func testEqualValuesDoNotImplyEqualConsumption() {
    let direct = AnyIterator(["1", "x", "3"].makeIterator())
    let mapped = AnyIterator(["1", "x", "3"].makeIterator())
    let parse: (String) -> Int? = { Int($0) }
    XCTAssertEqual(direct.compactCollect(parse), mapped.map(parse).compactCollect())
    XCTAssertEqual(direct.next(), "3")
    XCTAssertNil(mapped.next())

    let axes = AnyIterator([[1], [], [3]].makeIterator())
    let product = axes.flatCollect()
    XCTAssertNil(axes.next())
    XCTAssertTrue(Array(product).isEmpty)
  }
}
