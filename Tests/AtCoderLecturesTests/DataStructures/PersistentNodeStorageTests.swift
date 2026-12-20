@testable import AtCoderLectures
import XCTest

final class PersistentNodeStorageTests: XCTestCase {
  private struct Node: ~Copyable {
    let value: SIMD4<Int32>
    let token: NSObject
  }

  func testPointersSurviveGrowthAndReleaseWithStorage() {
    weak var firstToken: NSObject?
    do {
      var storage = PersistentNodeStorage<Node>(capacity: 1)
      let first = storage.append(Node(value: .zero, token: NSObject()))
      firstToken = first.pointee.token
      for i in 1...100 {
        let p = storage.append(Node(value: .init(repeating: Int32(i)), token: NSObject()))
        XCTAssertEqual(Int(bitPattern: p) % MemoryLayout<Node>.alignment, 0)
      }
      XCTAssertEqual(storage.count, 101)
      XCTAssertNotNil(firstToken)
      XCTAssertTrue(first.pointee.token === firstToken)
      XCTAssertEqual(first.pointee.value, .zero)
    }
    XCTAssertNil(firstToken)
  }
}
