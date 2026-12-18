@testable import CheatCoder
import XCTest

final class RunLengthEncodingTests: XCTestCase {

  func test_separatedRunsOfTheSameValueStaySeparate() {
    let runs = [1, 1, 3, 2, 2, 1].runLengthEncoded()
    XCTAssertEqual(runs.map { $0.value }, [1, 3, 2, 1])
    XCTAssertEqual(runs.map { $0.count }, [2, 1, 2, 1])
  }

  func test_emptyInput() {
    XCTAssertTrue([Int]().runLengthEncoded().isEmpty)
  }

  func test_singleRunOfCharacters() {
    let runs = "aaa".runLengthEncoded()
    XCTAssertEqual(runs.count, 1)
    XCTAssertEqual(runs.first?.value, "a")
    XCTAssertEqual(runs.first?.count, 3)
  }
}
