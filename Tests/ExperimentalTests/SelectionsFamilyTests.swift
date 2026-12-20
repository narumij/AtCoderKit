import AlgorithmsExtra
import XCTest

// 同名の公開 API と混ぜずに4種類を比べるため、このファイル内だけに閉じる。
private extension Sequence {
  func selections<Value>(_ next: ([Value], Element) throws -> Value) rethrows -> [Value] {
    var prefix = [Value]()
    for x in self {
      let value = try next(prefix, x)
      prefix.append(value)
    }
    return prefix
  }

  func compactSelections<Value>(_ next: ([Value], Element) -> Value?) -> [Value]? {
    var prefix = [Value]()
    for x in self {
      guard let value = next(prefix, x) else { return nil }
      prefix.append(value)
    }
    return prefix
  }

  func resultSelections<Value, Failure: Error>(
    _ next: ([Value], Element) -> Result<Value, Failure>
  ) -> Result<[Value], Failure> {
    var prefix = [Value]()
    for x in self {
      switch next(prefix, x) {
      case .success(let value): prefix.append(value)
      case .failure(let error): return .failure(error)
      }
    }
    return .success(prefix)
  }
}

private extension Collection {
  func flatSelections<Choices: Sequence>(
    _ choices: @escaping ([Choices.Element], Element) -> Choices
  ) -> some Sequence<[Choices.Element]> {
    selections(choices)
  }
}

final class SelectionsFamilyTests: XCTestCase {
  private enum Failure: Error, Equatable { case invalidReference(Int) }

  // 同じ式が、型の指定だけで異なる計算になる。
  func testOverloadContext() {
    let inferred = (0..<2).selections { _, _ in [1, 2] }
    let annotated: [[Int]] = (0..<2).selections { _, _ in [1, 2] }
    XCTAssertEqual(Array(inferred), [[1, 1], [1, 2], [2, 1], [2, 2]])
    XCTAssertEqual(annotated, [[1, 2], [1, 2]])
    XCTAssertEqual(Array((0..<2).flatSelections { _, _ in [1, 2] }), Array(inferred))
  }

  // 親は子より先に現れる。-1 は根。出力した深さを親番号で参照する。
  func testParentDepths() {
    let parents = [-1, 0, 0, 1, 3, 2]
    let depths = parents.selections { (prefix: [Int], parent) in
      parent == -1 ? 0 : prefix[parent] + 1
    }
    let standard = parents.reduce(into: [Int]()) { prefix, parent in
      prefix.append(parent == -1 ? 0 : prefix[parent] + 1)
    }
    XCTAssertEqual(depths, [0, 1, 1, 2, 3, 2])
    XCTAssertEqual(depths, standard)
  }

  // 通常版での自己参照。KMP の prefix function は計算済みの表をたどる。
  func testPrefixFunction() {
    for n in 0...9 {
      for text in [0, 1].repeatedPermutations(ofCount: n) {
        let table = text.indices.selections { (pi: [Int], i) -> Int in
          guard i > 0 else { return 0 }
          var j = pi[i - 1]
          while j > 0 && text[i] != text[j] { j = pi[j - 1] }
          return text[i] == text[j] ? j + 1 : j
        }
        let expected = text.indices.map { i in
          (0...i).reversed().first { k in
            text.prefix(k).elementsEqual(text.prefix(i + 1).suffix(k))
          }!
        }
        XCTAssertEqual(table, expected)
      }
    }
  }

  func testFailureVersusPruning() {
    func depth(_ prefix: [Int], _ parent: Int) -> Int? {
      if parent == -1 { return 0 }
      guard prefix.indices.contains(parent) else { return nil }
      return prefix[parent] + 1
    }
    for n in 0...5 {
      for input in [-1, 0, 1, 2].repeatedPermutations(ofCount: n) {
        let maybe = input.compactSelections(depth)
        let checked = input.resultSelections { (prefix: [Int], parent) -> Result<Int, Failure> in
          guard let x = depth(prefix, parent) else { return .failure(.invalidReference(prefix.count)) }
          return .success(x)
        }
        let rows = input.flatSelections { (prefix: [Int], parent) in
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
    let rows = parents.flatSelections { (prefix: [Int], options) in
      options.map { parent in parent == -1 ? 0 : prefix[parent] + 1 }
    }
    let direct = parents.flatCollect().map { choices in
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
      let maybe = parents.compactSelections { try? checkedDepth($0, $1) }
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
    XCTAssertNil(a.compactSelections { _, x in x == 0 ? nil : x })
    let checked = b.resultSelections { (prefix: [Int], x) -> Result<Int, Failure> in
      x == 0 ? .failure(.invalidReference(prefix.count)) : .success(x)
    }
    XCTAssertEqual(checked, .failure(.invalidReference(1)))
    XCTAssertEqual(a.next(), 3)
    XCTAssertEqual(b.next(), 3)
  }
}
