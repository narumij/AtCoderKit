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
}
