@testable import CheatCoder
import AtCoderKit
import XCTest

final class GrundyTests: XCTestCase {

  func test_mex() {
    XCTAssertEqual([Int]().mex(), 0)
    XCTAssertEqual([-1, 1, Int.max].mex(), 0)
    XCTAssertEqual([0, 1, 3, 1].mex(), 2)
    XCTAssertEqual((0..<5).mex(), 5)
  }

  func test_grundyUsesValuesOfReachableStates() {
    let moves = [[], [], [0, 1], [2], [1, 2, 2]]
    XCTAssertEqual(grundy(upTo: 4) { moves[$0] }, [0, 0, 1, 0, 2])
    XCTAssertEqual(grundy(upTo: 0) { 0..<$0 }, [0])
  }

  func test_A34_combinesIndependentPilesByXOR() {
    let x = 1
    let y = 2
    let g = grundy(upTo: 6) { i in
      [i - x, i - y].filter { $0 >= 0 }
    }
    XCTAssertEqual(g, [0, 1, 2, 0, 1, 2, 0])
    XCTAssertEqual([1, 4, 6].map { g[$0] }.xor(), 0)
    XCTAssertNotEqual([1, 5, 6].map { g[$0] }.xor(), 0)
  }

  func test_B34_repeatsEveryFiveStones() {
    let g = grundy(upTo: 100) { i in
      [i - 2, i - 3].filter { $0 >= 0 }
    }
    let period = [0, 0, 1, 1, 2]
    XCTAssertEqual(g, (0...100).map { period[$0 % 5] })
  }
}
