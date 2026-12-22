import Algorithms
import XCTest

final class MatrixTests: XCTestCase {
  func testABC237B() {
    let a = Matrix([[1, 2, 3], [4, 5, 6], [7, 8, 9], [10, 11, 12]])
    let b = a.transposed()
    XCTAssertEqual(b, Matrix([[1, 4, 7, 10], [2, 5, 8, 11], [3, 6, 9, 12]]))
    XCTAssertEqual(a.column(1), b.row(1))
    XCTAssertEqual(b.transposed(), a)
  }

  func testABC264C() {
    let a = Matrix([
      [1, 2, 3, 4, 5],
      [6, 7, 8, 9, 10],
      [11, 12, 13, 14, 15],
      [16, 17, 18, 19, 20],
    ])

    func canReduce(to b: Matrix<Int>) -> Bool {
      a.rowIndices.combinations(ofCount: b.rowCount).contains { rows in
        a.columnIndices.combinations(ofCount: b.columnCount).contains { columns in
          a.submatrix(rows: rows, columns: columns) == b
        }
      }
    }

    XCTAssertTrue(canReduce(to: Matrix([[6, 8, 9], [16, 18, 19]])))
    XCTAssertFalse(canReduce(to: Matrix([[6, 8, 9], [16, 18, 20]])))
  }

  func testABC224B() {
    func isMonge(_ a: Matrix<Int>) -> Bool {
      for i in a.rowIndices.dropLast() {
        for j in a.columnIndices.dropLast() {
          if a[i, j] + a[i + 1, j + 1] > a[i + 1, j] + a[i, j + 1] {
            return false
          }
        }
      }
      return true
    }

    var a = Matrix([[2, 1, 4], [3, 1, 3], [6, 4, 1]])
    XCTAssertTrue(isMonge(a))
    a[1, 1] = 10
    XCTAssertFalse(isMonge(a))
  }

  func testSubmatrix() {
    let a = Matrix([[1, 2, 3], [4, 5, 6]])
    XCTAssertEqual(a.submatrix(rows: 0..<2, columns: 1..<3), Matrix([[2, 3], [5, 6]]))
    XCTAssertEqual(a.submatrix(rows: [1, 0], columns: [2, 0]), Matrix([[6, 4], [3, 1]]))
  }

  func testRowsAndColumns() {
    var a = Matrix([[1, 2, 3], [4, 5, 6]])
    let row = a.row(1)
    XCTAssertEqual(row.startIndex, 0)
    XCTAssertEqual(a.column(2), [3, 6])
    XCTAssertEqual(row, [4, 5, 6])
    a[1, 0] = 7
    XCTAssertEqual(row.first, 4)
    XCTAssertEqual(a.row(1), [7, 5, 6])
    XCTAssertEqual(a.column(0), [1, 7])
    XCTAssertEqual(a[0, 2], 3)
  }

  func testFloatingPointScalars() {
    var a = Matrix<Float>([[1.5, 2], [3, 4], [5, 6]])
    a[2, 0] = -0.25
    XCTAssertEqual(a.transposed().row(0), [1.5, 3, -0.25])

    let b = Matrix<Double>([[1.25, 2, 3], [4, 5, 6.5]])
    let c = b.submatrix(rows: [1, 0], columns: [2, 0])
    XCTAssertEqual(c, Matrix([[6.5, 4], [3, 1.25]]))
  }

  func testEmptyDimensions() {
    let a = Matrix<Int>([[], []])
    XCTAssertEqual(a.row(1), [])
    XCTAssertEqual(a.transposed().column(1), [])
    XCTAssertEqual(a.transposed().columnCount, 2)
    XCTAssertEqual(a.transposed().transposed(), a)
    XCTAssertEqual(Matrix<Int>([]).transposed(), Matrix([]))
  }
}
