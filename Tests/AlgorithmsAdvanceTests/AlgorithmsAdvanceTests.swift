import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class AlgorithmsAdvanceTests: XCTestCase {
  func testCountAndRecoverWithTheSameTransition() throws {
    let weights = [3, 7, 2, 5]
    func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }
    let all = weights.lazy.flatReduce(0, step).filter { $0 == 10 }
    let layers = weights.frontierReductions(0, unit: 1, step)
    XCTAssertEqual(Array(layers).last?[10], all.count)
    XCTAssertEqual(try weights.flatReduceChoices(0, step, at: 0) { $0 == 10 }, [1, 0, 1, 1])
    XCTAssertEqual(try weights.flatReduceChoices(0, step, at: 1) { $0 == 10 }, [1, 1, 0, 0])
    XCTAssertNil(try weights.flatReduceChoices(0, step, at: all.count) { $0 == 10 })
  }
}
