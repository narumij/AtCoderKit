import AlgorithmsExtra
import XCTest

final class SelectionsTests: XCTestCase {
  func testArrayOutputIsOneValue() {
    let values = (0..<2).selections { _, _ in [1, 2] }
    let rows = (0..<2).lazy.flatSelections { _, _ in [1, 2] }
    XCTAssertEqual(values, [[1, 2], [1, 2]])
    XCTAssertEqual(Array(rows), [[1, 1], [1, 2], [2, 1], [2, 2]])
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
      for text in repeatElement([0, 1], count: n).cartesianProduct() {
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

  func testMatchesEagerSelectionsAndSingleChoiceFlatSelections() {
    func next(_ prefix: [Int], _ parent: Int) -> Int {
      parent == -1 ? 0 : prefix[parent] + 1
    }
    for parents in [[], [-1], [-1, 0, 0, 1, 3, 2]] {
      let expected = parents.selections(next)
      let values = parents.lazy.selections(next)
      XCTAssertEqual(Array(values), expected)
      XCTAssertEqual(Array(parents.lazy.flatSelections { [next($0, $1)] }), [expected])
    }
  }

  func testBothFormsMatchReductionWithOptionalSelections() {
    func next(_ prefix: [Int?], _ x: Int) -> Int? {
      x == 0 ? nil : prefix.count + x
    }
    for n in 0...6 {
      for input in repeatElement([0, 1], count: n).cartesianProduct() {
        let expected = input.reduce([Int?]()) { prefix, x in prefix + [next(prefix, x)] }
        XCTAssertEqual(input.selections(next), expected)
        XCTAssertEqual(Array(input.lazy.selections(next)), expected)
      }
    }
  }

  func testNoReadAheadOnInfiniteInput() {
    var reads = 0
    let values = (1...).lazy.selections { (prefix: [Int], x) in
      reads += 1
      return (prefix.last ?? 0) + x
    }
    XCTAssertEqual(reads, 0)
    XCTAssertEqual(Array(values.prefix(4)), [1, 3, 6, 10])
    XCTAssertEqual(reads, 4)
  }

  func testIndependentPrefixes() {
    let values = (0..<100_000).lazy.selections { (prefix: [Int], _) in prefix.count }
    var a = values.makeIterator()
    var b = values.makeIterator()
    XCTAssertEqual(a.next(), 0)
    XCTAssertEqual(a.next(), 1)
    XCTAssertEqual(b.next(), 0)
    XCTAssertEqual(values.reduce(0, +), 4_999_950_000)
  }
}
