import AlgorithmsExtra
import XCTest

final class CollectTests: XCTestCase {
  func testMatchesMapIncludingNilOutputs() {
    let words = ["12", "x", "34"]
    XCTAssertEqual(words.collect { Int($0) }, words.map { Int($0) })
  }

  func testStopsAtFirstError() {
    enum Failure: Error { case stop }
    let input = AnyIterator([1, 2, 3].makeIterator())
    XCTAssertThrowsError(try input.collect { x in
      if x == 2 { throw Failure.stop }
      return x
    })
    XCTAssertEqual(input.next(), 3)
  }

  func testLazyCollectTransformsOnDemand() {
    var calls = 0
    let values = [1, 2, 3].lazy.collect { x in
      calls += 1
      return x * 2
    }
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(values.first, 2)
    XCTAssertEqual(calls, 1)
  }
}
