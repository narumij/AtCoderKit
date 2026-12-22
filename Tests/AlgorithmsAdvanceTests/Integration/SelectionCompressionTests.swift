import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class SelectionCompressionTests: XCTestCase {
  // 使用済みの組は 0..<used。既存の組への枝は同じ状態に合流し、枝番号は組番号に一致する。
  private func next(_ used: Int, _ i: Int) -> [Int] {
    Array(repeating: used, count: used) + [used + 1]
  }

  func testPartitionHistoryCountAndRank() throws {
    for n in 0...7 {
      let steps = 0..<n
      let rows = Array(partitionLabels(ofCount: n))
      // 以前の実装は出力履歴から毎段、次の組番号を計算していた。
      let histories = steps.lazy.flatReduce([Int]()) { prefix, _ in
        (0...((prefix.max() ?? -1) + 1)).map { prefix + [$0] }
      }
      XCTAssertEqual(Array(histories), rows)
      let counts = steps.frontierReductions(0, unit: 1, next)
      .reduce([:]) { _, layer in layer }
      let groups = Dictionary(grouping: rows) { ($0.max() ?? -1) + 1 }
      XCTAssertEqual(counts, groups.mapValues { $0.count })
      for (k, subset) in groups {
        let paths = try XCTUnwrap(steps.rankedChoices(0, next) { $0 == k })
        for (rank, labels) in subset.enumerated() {
          XCTAssertEqual(paths.unrank(rank), labels)
          XCTAssertEqual(paths.firstRank(of: labels), rank)
        }
        XCTAssertNil(paths.unrank(subset.count))
      }
    }
  }

  // 残り r 人を現在 k 組の続きに置く方法は、既存 k 通りと新規 1 通りに分かれる。
  // 全列挙せず、復元結果より辞書順で前にある列の数を独立に計算する。
  func testRankAboveMachineSizedTotal() throws {
    let n = 26
    var ways = Array(repeating: Array(repeating: UInt128(1), count: n + 1), count: n + 1)
    for r in 1...n {
      for k in 0...(n - r) {
        ways[r][k] = UInt128(k) * ways[r - 1][k] + ways[r - 1][k + 1]
      }
    }
    let counts = (0..<n).frontierReductions(0, unit: UInt128(1), next)
    .reduce([:]) { _, layer in layer }
    XCTAssertEqual(counts.values.reduce(0, +), ways[n][0])
    XCTAssertEqual(ways[n][0], 49_631_246_523_618_756_274)
    let paths = try XCTUnwrap((0..<n).rankedChoices(0, next) { _ in true })
    for rank in [0, 1, 42, Int.max] {
      let labels = try XCTUnwrap(paths.unrank(rank))
      XCTAssertEqual(paths.firstRank(of: labels), rank)
      XCTAssertEqual(labels.count, n)
      var k = 0
      var before: UInt128 = 0
      for (i, label) in labels.enumerated() {
        XCTAssertTrue((0...k).contains(label))
        before += UInt128(label) * ways[n - i - 1][k]
        if label == k { k += 1 }
      }
      XCTAssertEqual(before, UInt128(rank))
    }
  }

  func testVisibleHistoryCannotDistinguishIdenticalChoices() {
    // 出力は同じ 7 でも、次の状態は違う。
    let paths = (0..<2).lazy.flatTransduce(0) { state, i in
      i == 0 ? [(1, 7), (2, 7)] : [(state, state)]
    }
    XCTAssertEqual(paths.map { $0.outputs }, [[7, 1], [7, 2]])
    // 1 手目の重複を維持すると、同じ履歴には同じ候補しか返せない。
    let replay = (0..<2).lazy.flatReduce([Int]()) { prefix, _ in
      (prefix.isEmpty ? [7, 7] : [1, 2]).map { prefix + [$0] }
    }
    XCTAssertEqual(Array(replay), [[7, 1], [7, 2], [7, 1], [7, 2]])
    // 最終結果だけ合わせるなら、分岐を先送りできる。
    let delayed = (0..<2).lazy.flatReduce([Int]()) { prefix, _ in
      (prefix.isEmpty ? [7] : [1, 2]).map { prefix + [$0] }
    }
    XCTAssertEqual(Array(delayed), paths.map { $0.outputs })
  }
}
