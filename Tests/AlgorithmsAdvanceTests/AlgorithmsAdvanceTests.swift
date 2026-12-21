import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class AlgorithmsAdvanceTests: XCTestCase {
  func testCountAndRecoverWithTheSameTransition() throws {
    let weights = [3, 7, 2, 5]
    func step(_ sum: Int, _ weight: Int) -> [Int] { [sum, sum + weight] }
    let count = weights.lazy.flatReduce(0, step).count { $0 == 10 }
    let layers = weights.frontierReductions(0, unit: 1, step)
    XCTAssertEqual(layers.reduce([:]) { _, layer in layer }[10], count)
    XCTAssertEqual(try weights.flatReduceChoices(0, step, at: 0) { $0 == 10 }, [1, 0, 1, 1])
    XCTAssertEqual(try weights.flatReduceChoices(0, step, at: 1) { $0 == 10 }, [1, 1, 0, 0])
    XCTAssertNil(try weights.flatReduceChoices(0, step, at: count) { $0 == 10 })
  }
}
