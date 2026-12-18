@testable import CheatCoder
import AtCoderKit
import XCTest

final class CountingTests: XCTestCase {

  func test_countHelpers() {
    let a = [3, 1, 4, 1, 5]
    XCTAssertEqual(a.count { $0 > 2 }, 3)
    XCTAssertEqual(a.count(1), 2)
    XCTAssertEqual(a.count(9), 0)
  }

  func test_frequenciesMatchGroupedCounts() {
    XCTAssertEqual("banana".frequencies(), ["b": 1, "a": 3, "n": 2])
    XCTAssertEqual([Int]().frequencies(), [:])
    let a = [3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5]
    XCTAssertEqual(a.frequencies(), a.grouped { $0 }.mapValues(\.count))
  }

  func test_palindrome() {
    XCTAssertTrue("level".isPalindrome())
    XCTAssertTrue("".isPalindrome())
    XCTAssertTrue([1, 2, 2, 1].isPalindrome())
    XCTAssertFalse("ab".isPalindrome())
  }
}
