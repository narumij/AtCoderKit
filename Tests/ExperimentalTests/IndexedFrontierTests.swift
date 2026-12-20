import XCTest

final class IndexedFrontierTests: XCTestCase {
  func testUnreachableAndZero() {
    var calls = 0
    let layers = [1, 0, 2].frontierReductions([0, nil, nil], merging: min) { i, x, d, emit in
      calls += 1
      if i+d < 3 {
        emit(i+d, x+1)
        emit(i+d, x)
      }
    }
    XCTAssertEqual(Array(layers.prefix(1)), [[0, nil, nil]])
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(layers), [[0,nil,nil], [nil,0,nil], [nil,0,nil], [nil,nil,nil]])
    XCTAssertEqual(calls, 3)
  }

  func testMergesAgainstDictionary() {
    let input = [1, 2, 0, 3, 1]
    let indexed = input.frontierReductions([1,nil,nil,nil], merging: +) { s, n, d, emit in
      emit(s, n)
      emit((s+d)%4, n)
    }
    let sparse = input.frontierReductions([0: 1], merging: +) { s, n, d in
      [(s,n), ((s+d)%4,n)]
    }
    XCTAssertEqual(Array(indexed), sparse.map { layer in (0..<4).map { layer[$0] } })
  }
}
