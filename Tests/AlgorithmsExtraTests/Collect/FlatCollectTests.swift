import AlgorithmsExtra
import XCTest

final class FlatCollectTests: XCTestCase {
  func testProduct() {
    let xs = [1, 2]
    let choices = { (x: Int) in [x, -x] }
    let rows = Array([1, 2].lazy.flatCollect { (x: Int) in [x, -x] })
    XCTAssertEqual(rows, [[1, 2], [1, -2], [-1, 2], [-1, -2]])
    XCTAssertEqual(rows, Array(xs.map(choices).cartesianProduct()))
    XCTAssertEqual(Array(xs.lazy.flatCollect { [$0, $0] }).count, 4)
    XCTAssertTrue(Array(xs.lazy.flatCollect { $0 == 1 ? [1] : [] }).isEmpty)
  }

  func testIdentityAndEmptyInput() {
    let axes = [[1, 2], [3, 4]]
    XCTAssertEqual(Array(axes.lazy.flatCollect()), Array(axes.lazy.flatCollect { $0 }))
    XCTAssertEqual(Array(axes.lazy.flatCollect()), Array(axes.cartesianProduct()))
    XCTAssertEqual(Array([Int]().lazy.flatCollect { [$0] }), [[]])
  }
}
