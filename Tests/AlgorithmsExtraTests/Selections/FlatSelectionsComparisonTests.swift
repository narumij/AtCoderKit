import AlgorithmsExtra
import XCTest

final class FlatSelectionsComparisonTests: XCTestCase {
  // ABC335 B
  func test_matchesSelections() {
    func choices(_ prefix: [Int]) -> ClosedRange<Int> {
      0...(4 - prefix.reduce(0, +))
    }
    for k in 0...4 {
      let expected = selectionsUsingStack(ofCount: k, choices: choices)
      XCTAssertEqual(Array((0..<k).lazy.flatSelections { prefix, _ in choices(prefix) }), Array(expected))
    }
  }

  func test_firstSolutionOnly() {
    var calls = 0
    var pulled = 0
    func choices(_ prefix: [Int]) -> AnyIterator<Int> {
      calls += 1
      var bits = [0, 1].makeIterator()
      return AnyIterator {
        pulled += 1
        return bits.next()
      }
    }
    let rows = (0..<10).lazy.flatSelections { prefix, _ in choices(prefix) }
    XCTAssertEqual(calls, 0)
    let first = Array(rows.prefix(1))
    XCTAssertEqual(first, [Array(repeating: 0, count: 10)])
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)

    calls = 0
    pulled = 0
    XCTAssertEqual(Array(selectionsUsingStack(ofCount: 10, choices: choices).prefix(1)), first)
    XCTAssertEqual(calls, 10)
    XCTAssertEqual(pulled, 10)
  }
}

/// 先頭から選んだ値をもとに次の候補を決め、長さ k の列を深さ優先で返す。
/// 次の候補を空にすると、その先は調べない。
private func selectionsUsingStack<Choices: Sequence>(
  ofCount k: Int,
  choices: @escaping ([Choices.Element]) -> Choices
) -> some Sequence<[Choices.Element]> {
  precondition(k >= 0)
  let start = (prefix: [Choices.Element](), levels: [Choices.Iterator](), done: false)
  return sequence(state: start) { state in
    if state.done { return nil }
    if k == 0 {
      state.done = true
      return []
    }
    if state.levels.isEmpty {
      state.levels.append(choices([]).makeIterator())
    }
    while !state.levels.isEmpty {
      let depth = state.levels.count - 1
      if let value = state.levels[depth].next() {
        state.prefix.append(value)
        if state.prefix.count == k {
          defer { state.prefix.removeLast() }
          return state.prefix
        }
        state.levels.append(choices(state.prefix).makeIterator())
      } else {
        state.levels.removeLast()
        if !state.prefix.isEmpty { state.prefix.removeLast() }
      }
    }
    state.done = true
    return nil
  }
}
