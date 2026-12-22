/// 行列
///
/// 行番号・列番号はともに 0 始まり。左上の成分は `a[0, 0]`
struct Matrix<Scalar> {

  // 列優先（column-major）
  private var elements: [Scalar]
  let rowCount: Int
  let columnCount: Int

  var rowIndices: Range<Int> { 0..<rowCount }
  var columnIndices: Range<Int> { 0..<columnCount }

  init(_ rows: [[Scalar]]) {
    let width = rows.first?.count ?? 0
    assert(rows.allSatisfy { $0.count == width })
    var elements = [Scalar]()
    elements.reserveCapacity(rows.count * width)
    for j in 0..<width {
      for row in rows { elements.append(row[j]) }
    }
    self.init(elements: elements, rowCount: rows.count, columnCount: width)
  }

  private init(elements: [Scalar], rowCount: Int, columnCount: Int) {
    self.elements = elements
    self.rowCount = rowCount
    self.columnCount = columnCount
  }

  private func index(_ i: Int, _ j: Int) -> Int {
    precondition(rowIndices.contains(i) && columnIndices.contains(j))
    return j * rowCount + i
  }

  /// 行列の成分
  subscript(_ i: Int, _ j: Int) -> Scalar {
    get { elements[index(i, j)] }
    set { elements[index(i, j)] = newValue }
  }

  /// 第 i 行
  func row(_ i: Int) -> [Scalar] {
    precondition(rowIndices.contains(i))
    return columnIndices.map { self[i, $0] }
  }

  /// 第 j 列
  func column(_ j: Int) -> [Scalar] {
    precondition(columnIndices.contains(j))
    let start = j * rowCount
    return Array(elements[start..<(start + rowCount)])
  }

  /// 転置行列
  func transposed() -> Self {
    var result = [Scalar]()
    result.reserveCapacity(elements.count)
    for i in rowIndices {
      for j in columnIndices { result.append(self[i, j]) }
    }
    return Self(elements: result, rowCount: columnCount, columnCount: rowCount)
  }

  /// 部分行列
  ///
  /// 指定した順に行と列を抜き出す。連続する範囲と飛び飛びの添字の両方に対応
  ///
  ///     a.submatrix(rows: 1..<3, columns: 2..<5)
  ///     a.submatrix(rows: [1, 3], columns: [0, 2, 3])
  func submatrix(rows: some Sequence<Int>, columns: some Collection<Int>) -> Self {
    let indices = Array(rows)
    var result = [Scalar]()
    result.reserveCapacity(indices.count * columns.count)
    for j in columns {
      for i in indices { result.append(self[i, j]) }
    }
    return Self(elements: result, rowCount: indices.count, columnCount: columns.count)
  }
}

extension Matrix: Equatable where Scalar: Equatable {}
