import AlgorithmsExtra
import XCTest

final class SelectionsFamilyTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalidReference(Int) }

  func testFailureVersusPruning() {
    func depth(_ prefix: [Int], _ parent: Int) -> Int? {
      if parent == -1 { return 0 }
      guard prefix.indices.contains(parent) else { return nil }
      return prefix[parent] + 1
    }
    for n in 0...5 {
      for input in repeatElement([-1, 0, 1, 2], count: n).cartesianProduct() {
        let maybe = input.maybeSelections(depth)
        let checked = input.resultSelections { (prefix: [Int], parent) -> Result<Int, Failure> in
          guard let x = depth(prefix, parent) else { return .failure(.invalidReference(prefix.count)) }
          return .success(x)
        }
        let rows = input.lazy.flatSelections { (prefix: [Int], parent) in
          depth(prefix, parent).map { [$0] } ?? []
        }
        XCTAssertEqual(Array(rows), maybe.map { [$0] } ?? [])
        if let bad = input.indices.first(where: { input[$0] >= $0 }) {
          XCTAssertNil(maybe)
          XCTAssertEqual(checked, .failure(.invalidReference(bad)))
        } else {
          let plain = input.selections { (prefix: [Int], parent) in depth(prefix, parent)! }
          XCTAssertEqual(maybe, plain)
          XCTAssertEqual(checked, .success(plain))
        }
      }
    }
  }

  // 同じ漸化式で親の候補が複数ある場合。異なる親が同じ深さを返すこともある。
  func testParentChoices() {
    let parents = [[-1], [0], [0, 1], [1, 2]]
    let rows = parents.lazy.flatSelections { (prefix: [Int], options) in
      options.map { parent in parent == -1 ? 0 : prefix[parent] + 1 }
    }
    let direct = parents.lazy.flatCollect { $0 }.map { choices in
      choices.selections { (prefix: [Int], parent) in
        parent == -1 ? 0 : prefix[parent] + 1
      }
    }
    XCTAssertEqual(direct, [[0, 1, 1, 2], [0, 1, 1, 2], [0, 1, 2, 2], [0, 1, 2, 3]])
    XCTAssertEqual(Array(rows), direct)
  }

  // 失敗を throw に寄せると、通常版と try? だけで成否を判定できる。
  func testThrowingStep() {
    func checkedDepth(_ prefix: [Int], _ parent: Int) throws -> Int {
      if parent == -1 { return 0 }
      guard prefix.indices.contains(parent) else { throw Failure.invalidReference(prefix.count) }
      return prefix[parent] + 1
    }
    for parents in [[-1, 0, 1], [-1, 2, 1], []] {
      let maybe = parents.maybeSelections { try? checkedDepth($0, $1) }
      XCTAssertEqual(try? parents.selections(checkedDepth), maybe)
      let checked = Result { try parents.selections(checkedDepth) }
      if case .failure(let error) = checked {
        XCTAssertEqual(error as? Failure, .invalidReference(1))
      } else {
        XCTAssertEqual(try? checked.get(), maybe)
      }
    }
  }

  func testStopsAtFailure() {
    let a = AnyIterator([1, 0, 3].makeIterator())
    let b = AnyIterator([1, 0, 3].makeIterator())
    XCTAssertNil(a.maybeSelections { _, x in x == 0 ? nil : x })
    let checked = b.resultSelections { (prefix: [Int], x) -> Result<Int, Failure> in
      x == 0 ? .failure(.invalidReference(prefix.count)) : .success(x)
    }
    XCTAssertEqual(checked, .failure(.invalidReference(1)))
    XCTAssertEqual(a.next(), 3)
    XCTAssertEqual(b.next(), 3)
  }
}
