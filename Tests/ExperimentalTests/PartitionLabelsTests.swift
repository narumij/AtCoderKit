import AlgorithmsExtra
import XCTest

final class PartitionLabelsTests: XCTestCase {
  func test_noRelabelings() {
    XCTAssertEqual(Array(partitionLabels(ofCount: 0)), [[]])
    XCTAssertEqual(Array(partitionLabels(ofCount: 3)), [
      [0, 0, 0], [0, 0, 1], [0, 1, 0], [0, 1, 1], [0, 1, 2],
    ])
    let counts = (0...6).map { n in partitionLabels(ofCount: n).reduce(0) { c, _ in c + 1 } }
    XCTAssertEqual(counts, [1, 1, 2, 5, 15, 52, 203])
  }

  // ABC390 D — 小さい例で、各組の和を XOR した値を調べる。
  func test_stoneXor() {
    let stones = [1, 2, 3]
    var values = Set<Int>()
    for labels in partitionLabels(ofCount: stones.count) {
      var sums = Array(repeating: 0, count: stones.count)
      for i in stones.indices {
        sums[labels[i]] += stones[i]
      }
      values.insert(sums.reduce(0, ^))
    }
    XCTAssertEqual(values, [0, 4, 6])
  }

  // ABC310 D — 4 人を 2 組に分ける。0 番と 1 番は同じ組にできない。
  func test_teams() {
    let teams = partitionLabels(ofCount: 4).filter { labels in
      labels.max() == 1 && labels[0] != labels[1]
    }
    XCTAssertEqual(teams.count, 4)

    // 同じ条件で、組数と相性を選択中に調べる場合。
    let pruned = (0..<4).selections { (labels: [Int], _) in
      let used = (labels.max() ?? -1) + 1
      let remaining = 4 - labels.count
      if used + remaining == 2 { return [used] }
      return (0...min(used, 1)).filter { group in
        labels.count != 1 || labels[0] != group
      }
    }
    XCTAssertEqual(Array(pruned), teams)
  }
}
