import XCTest

/// この位置から始まる列の値をどう求めるか。
private enum LazyReduceStep<Value> {
  /// 残りを読まずに、この位置の値を確定する。
  case done(Value)
  /// 残りの結果をそのまま使う。待ち合わせは不要。
  case rest
  /// 残りの結果が得られたら、演算を一度適用する。
  case apply((Value) -> Value)
}

private extension LazySequenceProtocol {
  /// 入力を左から読み、保留した演算を右から適用する。
  /// x - rest() は .apply { x - $0 } と書く。
  /// 読んだ要素数を n とすると、各演算が定数時間なら時間 O(n)。
  /// 呼び出しの深さは一定。補助記憶は .apply の件数に比例する。
  func reduce<Value>(
    _ initial: @autoclosure () -> Value,
    _ step: (Element) -> LazyReduceStep<Value>
  ) -> Value {
    var pending: [(Value) -> Value] = []
    var iterator = makeIterator()
    let base: Value
    scan: while true {
      guard let element = iterator.next() else {
        base = initial()
        break
      }
      switch step(element) {
      case .done(let value):
        base = value
        break scan
      case .rest:
        continue
      case .apply(let operation):
        pending.append(operation)
      }
    }
    return pending.reversed().reduce(base) { value, operation in operation(value) }
  }
}

final class LazyReduceTests: XCTestCase {
  func testGrouping() {
    XCTAssertEqual([1, 2, 3].lazy.reduce(0, -), -6)
    XCTAssertEqual([1, 2, 3].lazy.reduce(0) { sum, x in sum + x }, 6)
    // 1 - (2 - (3 - 0))
    let difference = [1, 2, 3].lazy.reduce(0) { x in .apply { x - $0 } }
    XCTAssertEqual(difference, 2)
  }

  func testInfiniteInputStopsAtMatch() {
    var read = [Int]()
    let found = (1...).lazy.map { n in
      read.append(n)
      return n
    }.reduce(false) { n in
      n == 3 ? .done(true) : .rest
    }
    XCTAssertTrue(found)
    XCTAssertEqual(read, [1, 2, 3])
  }

  func testSinglePassLeavesSuffixUnread() {
    let input = AnyIterator([2, 3, 0, 5].makeIterator())
    let product = input.lazy.reduce(1) { n in n == 0 ? .done(0) : .apply { n * $0 } }
    XCTAssertEqual(product, 0)
    XCTAssertEqual(input.next(), 5)
  }

  func testRepeatedDemandSharesEvenNil() {
    var calls = 0
    func end() -> Int? { calls += 1; return nil }
    let value = [1, 2].lazy.reduce(end()) { _ in
      .apply { rest in rest ?? rest }
    }
    XCTAssertNil(value)
    XCTAssertEqual(calls, 1)
  }

  func testSeedIsOnlyNeededAtEnd() {
    var calls = 0
    func seed() -> Int { calls += 1; return 0 }
    XCTAssertEqual([1].lazy.reduce(seed()) { .done($0) }, 1)
    XCTAssertEqual(calls, 0)
    XCTAssertEqual([Int]().lazy.reduce(seed()) { .done($0) }, 0)
    XCTAssertEqual(calls, 1)
  }

  func testDeepFullTraversal() {
    let total = (1...100_000).lazy.reduce(0) { n in .apply { n + $0 } }
    XCTAssertEqual(total, 5_000_050_000)
  }

  func testDeepShortCircuitStillAppliesEarlierOperations() {
    var iterator = (1...).makeIterator()
    let source = AnyIterator { iterator.next() }
    let value = source.lazy.reduce(0) { n in
      n == 100_001 ? .done(7) : .apply { $0 + 1 }
    }
    XCTAssertEqual(value, 100_007)
    XCTAssertEqual(iterator.next(), 100_002)
  }

  func testTailOnlyOnInfiniteInput() {
    let value = (1...).lazy.reduce(0) { n in n == 1_000_000 ? .done(n) : .rest }
    XCTAssertEqual(value, 1_000_000)
  }
}
