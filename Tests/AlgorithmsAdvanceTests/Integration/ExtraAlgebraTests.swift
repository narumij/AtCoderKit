import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class ExtraAlgebraTests: XCTestCase {
  // 集計後に余りを取る操作を各遷移へ移す。順序、重複、空の選択も保存する。
  func testFoldFusion() {
    func append(_ x: Int, _ y: Int) -> Int { 10 * x + y }
    func mod(_ x: Int) -> Int { x % 7 }
    func step(_ x: Int, _ y: Int) -> Int { mod(append(x, y)) }
    for n in 0...4 {
      for xs in [1, 2, 8].repeatedPermutations(ofCount: n) {
        let axes = xs.map { [$0, 3] }
        XCTAssertEqual(axes.reduceProduct(9, append).map(mod), axes.reduceProduct(2, step))
        XCTAssertEqual(xs.reduceSubsets(9, append).map(mod), xs.reduceSubsets(2, step))
        for k in 0...(n + 1) {
          XCTAssertEqual(xs.reduceCombinations(ofCount: k, 9, append).map(mod),
                         Array(xs.reduceCombinations(ofCount: k, 2, step)))
          XCTAssertEqual(xs.reducePermutations(ofCount: k, 9, append).map(mod),
                         Array(xs.reducePermutations(ofCount: k, 2, step)))
          XCTAssertEqual(xs.reduceUniquePermutations(ofCount: k, 9, append).map(mod),
                         Array(xs.reduceUniquePermutations(ofCount: k, 2, step)))
        }
      }
    }
    // 状態の変換と入力の変換は異なる。入力側で 1 と 8 を同一視すると経路が消える。
    XCTAssertEqual(Array([1, 8].reduceUniquePermutations(0, step)), [4, 4])
    XCTAssertEqual(Array([1, 8].map(mod).reduceUniquePermutations(0, step)), [4])
  }

  // 同じ深さを集め直すと、DFS の途中経過は各段の直積と同じ順になる。
  func testDepthProjection() {
    for n in 0...4 {
      for axes in [[], [1], [2, 1], [1, 1]].repeatedPermutations(ofCount: n) {
        let nodes = Array(axes.lazy.flatten(tree: [Int]()) { path, axis in axis.map { path + [$0] } })
        let layers = Array(axes.productReductions([Int]()) { $0 + [$1] })
        XCTAssertEqual(layers.count, n + 1)
        for depth in 0...n {
          XCTAssertEqual(nodes.filter { $0.count == depth }, layers[depth])
        }
        XCTAssertEqual(layers[n], Array(axes._sequenceA()))
      }
    }
  }

  // 色名を初出順の番号に置き換え、各分割に戻せる彩色の個数も検査する。
  func testLabelQuotient() {
    func canonical(_ word: [Int]) -> [Int] {
      var names: [Int: Int] = [:]
      return word.map { x in
        if let i = names[x] { return i }
        let i = names.count
        names[x] = i
        return i
      }
    }
    for n in 0...5 {
      for m in 0...4 {
        let words = (0..<m).repeatedPermutations(ofCount: n)
        let groups = Dictionary(grouping: words, by: canonical)
        let labels = partitionLabels(ofCount: n).filter { ($0.max() ?? -1) < m }
        XCTAssertEqual(Set(labels), Set(groups.keys))
        XCTAssertEqual(labels.count, groups.count)
        for row in labels {
          let k = Set(row).count
          XCTAssertEqual(groups[row]?.count, (0..<k).reduce(1) { $0 * (m - $1) })
        }
      }
    }
  }

  // 位置の再利用と並び順の区別を独立に切り替える。値が重なっても位置で判定する。
  func testPositionSquare() {
    for n in 0...4 {
      let xs = (0..<n).map { $0 % 2 }
      for k in 0...4 {
        let axes = Array(repeating: Array(xs.indices), count: k)
        let rows = Array(axes._sequenceA())
        func values(_ indices: [Int]) -> [Int] { indices.map { xs[$0] } }
        let ordered = rows.filter { $0 == $0.sorted() }
        let distinct = rows.filter { Set($0).count == k }
        let both = ordered.filter { Set($0).count == k }
        XCTAssertEqual(both, distinct.filter { $0 == $0.sorted() })
        XCTAssertEqual(rows.map(values), Array(xs.repeatedPermutations(ofCount: k)))
        XCTAssertEqual(ordered.map(values), Array(xs.repeatedCombinations(ofCount: k)))
        let permutations = xs.reducePermutations(ofCount: k, [Int]()) { $0 + [$1] }
        let combinations = xs.reduceCombinations(ofCount: k, [Int]()) { $0 + [$1] }
        XCTAssertEqual(distinct.map(values), Array(permutations))
        XCTAssertEqual(both.map(values), Array(combinations))
      }
    }
  }

  func testBranchingFoldSplit() {
    func next(_ x: Int, _ y: Int) -> [Int] {
      x == y ? [] : [x + y, x - y]
    }
    for n in 0...5 {
      for xs in [-1, 0, 1].repeatedPermutations(ofCount: n) {
        let expected = Array(xs.lazy.flatReduce(0, next))
        for i in 0...n {
          let left = xs.prefix(i).lazy.flatReduce(0, next)
          let joined = left.flatMap { xs.dropFirst(i).lazy.flatReduce($0, next) }
          XCTAssertEqual(Array(joined), expected)
        }
      }
    }
  }

  // 同じ値のどの位置を使ったかを戻す。全長なら倍率は一定、部分順列では語ごとに違う。
  func testRestorePositionMultiplicity() {
    for n in 0...5 {
      for xs in [0, 1, 2].repeatedCombinations(ofCount: n) {
        for k in 0...n {
          let words = xs.reducePermutations(ofCount: k, [Int]()) { $0 + [$1] }
          let counts = Dictionary(grouping: words, by: { $0 }).mapValues { $0.count }
          let unique = xs.reduceUniquePermutations(ofCount: k, [Int]()) { $0 + [$1] }
          var restored: [[Int]: Int] = [:]
          for word in unique {
            var remaining = Dictionary(grouping: xs, by: { $0 }).mapValues { $0.count }
            var ways = 1
            for x in word {
              ways *= remaining[x]!
              remaining[x]! -= 1
            }
            restored[word] = ways
          }
          XCTAssertEqual(restored, counts)
          if k == n { XCTAssertEqual(Set(restored.values).count, 1) }
        }
      }
    }
    let pairs = [1, 1, 1, 2].reducePermutations(ofCount: 2, 0) { 10 * $0 + $1 }
    XCTAssertEqual(Dictionary(grouping: pairs, by: { $0 }).mapValues { $0.count },
                   [11: 6, 12: 3, 21: 3])
  }
}
