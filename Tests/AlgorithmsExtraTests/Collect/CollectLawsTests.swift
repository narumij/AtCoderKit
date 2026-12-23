import AlgorithmsExtra
import XCTest

final class CollectLawsTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalid(Int) }
  private typealias Checked = Result<Int, Failure>

  // Optional の成功を候補一つ、失敗を候補なしと読む。
  private func choices<T>(_ value: T?) -> [T] {
    value.map { [$0] } ?? []
  }

  private func inputs<T>(_ options: [T], length: Int) -> [[T]] {
    guard length > 0 else { return [[]] }
    let tails = inputs(options, length: length - 1)
    return options.flatMap { head in tails.map { [head] + $0 } }
  }

  func testMapConcatenatesButCollectRequiresEveryPosition() {
    let parse: (String) -> Int? = { Int($0) }
    for n in 0...6 {
      for xs in inputs(["1", "2", "x"], length: n) {
        let axes = xs.map { choices(parse($0)) }
        XCTAssertEqual(xs.compactMap(parse), axes.flatMap { $0 })
        XCTAssertEqual(choices(xs.maybeCollect(parse)), Array(axes.lazy.flatCollect { $0 }))
        let checked = xs.enumerated().resultCollect { i, x -> Checked in
          guard let value = parse(x) else { return .failure(.invalid(i)) }
          return .success(value)
        }
        XCTAssertEqual(try? checked.get(), xs.maybeCollect(parse))
        if let i = xs.firstIndex(of: "x") { XCTAssertEqual(checked, .failure(.invalid(i))) }
      }
    }
  }

  func testFlatCollectEqualsFoldingIndependentChoices() {
    let options = [[], [1], [1, 1], [2, 1]]
    for n in 0...4 {
      for axes in inputs(options, length: n) {
        let expected = axes.reduce([[]] as [[Int]]) { prefixes, axis in
          prefixes.flatMap { prefix in axis.map { prefix + [$0] } }
        }
        XCTAssertEqual(axes._sequenceA(), expected)
        XCTAssertEqual(Array(axes.lazy._sequenceA()), expected)
        XCTAssertEqual(axes.flatCollect { $0 }, expected)
        XCTAssertEqual(Array(axes.lazy.flatCollect { $0 }), expected)
        XCTAssertEqual(Array(axes.lazy.flatReduce([Int]()) { prefix, axis in
          axis.map { prefix + [$0] }
        }), expected)
      }
    }
  }

  func testPruningDiscardsBothFinalStatesAndPartialHistories() {
    func step(_ balance: Int, _ delta: Int) -> Int? {
      balance + delta < 0 ? nil : balance + delta
    }
    for n in 0...6 {
      for xs in inputs([-1, 0, 1], length: n) {
        let end = xs.maybeReduce(0, step)
        let path = xs.maybeReductions(0, step)
        let ends = xs.lazy.flatReduce(0) { self.choices(step($0, $1)) }
        let paths = xs.flatReductions(0) { self.choices(step($0, $1)) }
        XCTAssertEqual(choices(end), Array(ends))
        XCTAssertEqual(choices(path), paths)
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
    XCTAssertEqual(direct.maybeCollect(parse), mapped.map(parse).maybeCollect { $0 })
    XCTAssertEqual(direct.next(), "3")
    XCTAssertNil(mapped.next())

    let axes = AnyIterator([[1], [], [3]].makeIterator())
    let product = axes.lazy.flatCollect { $0 }
    XCTAssertTrue(Array(product).isEmpty)
    XCTAssertEqual(axes.next(), [3])

    var visited = [Int]()
    let rows = (0..<10).lazy.flatCollect { i in
      visited.append(i)
      return i == 2 ? [] : [i]
    }
    XCTAssertTrue(Array(rows).isEmpty)
    XCTAssertEqual(visited, [0, 1, 2])
  }

  func testLazySequenceAStopsAtEmptyAxis() {
    let input = AnyIterator([[1], [], [3]].makeIterator())
    let rows = input.lazy._sequenceA()
    XCTAssertTrue(Array(rows).isEmpty)
    XCTAssertEqual(input.next(), [3])
  }
}
