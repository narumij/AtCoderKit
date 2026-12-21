import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ChoiceAlgebraTests: XCTestCase {
  private func counts(_ values: some Sequence<Int>) -> [Int: Int] {
    Dictionary(grouping: values, by: { $0 }).mapValues(\.count)
  }

  // 選択肢が独立なら先に列挙できる。集計は入力順のままにする。
  func testIndependentChoicesAndOrder() {
    for n in 0...4 {
      for axes in [[], [1], [1, 1], [2, 1]].repeatedPermutations(ofCount: n) {
        func append(_ x: Int, _ y: Int) -> Int { x * 10 + y }
        let rows = Array(axes.cartesianProduct())
        XCTAssertEqual(Array(axes.lazy.flatSelections { _, axis in axis }), rows)
        let expected = rows.map { $0.reduce(0, append) }
        XCTAssertEqual(axes.productReduce(0, append), expected)
        XCTAssertEqual(Array(axes.lazy.flatReduce(0) { x, axis in axis.map { append(x, $0) } }), expected)
        let swapped = axes.reversed().cartesianProduct().map { $0.reversed().reduce(0, append) }
        XCTAssertEqual(counts(swapped), counts(expected))
      }
    }
    let axes = [[1, 2], [3, 4]]
    let a = axes.productReduce(0) { 10 * $0 + $1 }
    let b = axes.reversed().productReduce(0) { 10 * $0 + $1 }
    XCTAssertNotEqual(counts(a), counts(b))
  }

  func testSubsetAndProductDifferOnlyInIterationOrder() {
    for n in 0...6 {
      for input in [1, 2, 3].repeatedPermutations(ofCount: n) {
        let masks = input.subsetReduce(0) { $0 * 10 + $1 }
        let choices = input.map { [Int?.none, $0] }
        let rows = choices.productReduce(0) { s, x in x.map { 10 * s + $0 } ?? s }
        let dfs = Array(input.lazy.flatReduce(0) { s, x in [s, 10 * s + x] })
        XCTAssertEqual(rows, dfs)
        for i in rows.indices {
          let reversedBits = (0..<n).reduce(0) { 2 * $0 + ((i >> $1) & 1) }
          XCTAssertEqual(rows[i], masks[reversedBits])
        }
        let layers = input.frontierReductions(0, unit: 1) { s, x in [s, 10 * s + x] }
        XCTAssertEqual(layers.reduce([:]) { _, layer in layer }, counts(masks))
      }
    }
  }

  // 途中で候補が変わる例。独立な直積に置き換えると選べない組も生まれる。
  func testDependentChoiceLosesInformationWhenDecoupled() {
    let input = [0, 1]
    let pairs = input.lazy.flatSelections { (prefix: [Int], _) in
      prefix.isEmpty ? [1, 2] : [prefix[0]]
    }
    XCTAssertEqual(Array(pairs), [[1, 1], [2, 2]])
    XCTAssertEqual(Array([[1, 2], [1, 2]].cartesianProduct()).count, 4)
  }

  // 有限の純粋な遷移。各段を一つの遷移へまとめても結果順と重複を保つ。
  func testCompositionAndIdentity() {
    typealias Step = (Int) -> [Int]
    func then(_ f: @escaping Step, _ g: @escaping Step) -> Step {
      { x in f(x).flatMap(g) }
    }
    let unit: Step = { [$0] }
    let steps: [Step] = [unit, { [$0, $0 + 1, $0] }, { $0 == 0 ? [] : [2 * $0] }, { [$0 - 1] }]
    for x in -2...2 {
      for f in steps {
        XCTAssertEqual(then(unit, f)(x), f(x))
        XCTAssertEqual(then(f, unit)(x), f(x))
      }
      for (f, g, h) in product(steps, steps, steps) {
        let actual = Array([f, g, h].lazy.flatReduce(x) { value, step in step(value) })
        XCTAssertEqual(actual, then(then(f, g), h)(x))
        XCTAssertEqual(actual, then(f, then(g, h))(x))
      }
    }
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
