import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

// 同じ状態で先頭が一致すれば続きも一意に決まる場合だけ、同点を先頭で比較できる。
private struct Answer {
  let length: Int
  let head: Int
  let tail: Int?
}

private func restore(_ answers: [Answer]) -> [Int] {
  guard let last = answers.indices.last else { return [] }
  return sequence(first: last) { answers[$0].tail }.map { answers[$0].head }
}

final class LexicographicRecoveryTests: XCTestCase {
  // ARC032 C。仕事番号は 0 始まり。開始が遅い順に、採用・不採用を比較する。
  private func schedule(_ jobs: [Range<Int>]) -> [Int] {
    let order = jobs.indices.sorted { jobs[$0].lowerBound > jobs[$1].lowerBound }
    let answers = order.reduce(into: [Answer]()) { solved, id in
      let count = order.partitioningIndex { jobs[$0].lowerBound < jobs[id].upperBound }
      let tail = count == 0 ? nil : count - 1
      let take = Answer(length: 1 + (tail.map { solved[$0].length } ?? 0), head: id, tail: tail)
      if let skip = solved.last,
        skip.length > take.length || (skip.length == take.length && skip.head < id)
      {
        solved.append(skip)
      } else {
        solved.append(take)
      }
    }
    return restore(answers)
  }

  func testScheduleAgainstAllSubsets() {
    let intervals = [0..<1, 0..<2, 1..<2, 1..<3, 2..<3]
    for jobs in intervals.repeatedPermutations(ofCount: 4) {
      let valid = jobs.indices.combinations(ofCount: 0...).compactMap { ids -> [Int]? in
        let order = ids.sorted { jobs[$0].lowerBound < jobs[$1].lowerBound }
        return order.adjacentPairs().allSatisfy {
          jobs[$0].upperBound <= jobs[$1].lowerBound
        } ? order : nil
      }
      let expected = valid.min {
        $0.count == $1.count ? $0.lexicographicallyPrecedes($1) : $0.count > $1.count
      }
      XCTAssertEqual(schedule(jobs), expected)
    }
    XCTAssertEqual(schedule([]), [])
  }

  // ARC081 E。後ろから長さ i の接尾辞を作り、各文字の最初の出現の後に残る長さを記録。
  private func missing(_ input: [Int], alphabet: Int) -> [Int] {
    var after = [Int?](repeating: nil, count: alphabet)
    let answers = (0...input.count).reduce(into: [Answer]()) { solved, i in
      if i > 0 { after[input[input.count - i]] = i - 1 }
      var best: Answer?
      for c in after.indices {
        let length = 1 + (after[c].map { solved[$0].length } ?? 0)
        if length < (best?.length ?? Int.max) {
          best = Answer(length: length, head: c, tail: after[c])
        }
      }
      solved.append(best!)
    }
    return restore(answers)
  }

  func testMissingAgainstAllSubsequences() {
    for n in 0...7 {
      for input in [0, 1].repeatedPermutations(ofCount: n) {
        let present = Set(input.combinations(ofCount: 0...))
        let expected = (1...(n + 1)).lazy.flatMap {
          [0, 1].repeatedPermutations(ofCount: $0)
        }.first { !present.contains($0) }
        XCTAssertEqual(missing(input, alphabet: 2), expected)
      }
    }
    XCTAssertEqual(missing(Array(0..<26), alphabet: 26), [0, 0])
  }

  // ABC417 E。隣接列は昇順。兄弟を列挙する時点でなく、実際に進む瞬間に親を確定する。
  private func firstPath(_ graph: [[Int]], from start: Int, to goal: Int) -> [Int]? {
    var parent = [Int?](repeating: nil, count: graph.count)
    let visits = (0...).lazy.flatten(tree: start) { v, _ in
      graph[v].lazy.filter { w in
        guard w != start, parent[w] == nil else { return false }
        parent[w] = v
        return true
      }
    }
    guard visits.contains(goal) else { return nil }
    return sequence(first: goal) { parent[$0] }.reversed()
  }

  func testSimplePathsOnEveryFiveVertexGraph() {
    let pairs = Array((0..<5).combinations(ofCount: 2))
    for edges in pairs.combinations(ofCount: 0...) {
      var graph = Array(repeating: [Int](), count: 5)
      for pair in edges {
        graph[pair[0]].append(pair[1])
        graph[pair[1]].append(pair[0])
      }
      for goal in 0..<5 {
        var paths = [[Int]]()
        func visit(_ path: [Int]) {
          let v = path.last!
          if v == goal { paths.append(path); return }
          for w in graph[v] where !path.contains(w) { visit(path + [w]) }
        }
        visit([0])
        let expected = paths.min { $0.lexicographicallyPrecedes($1) }
        XCTAssertEqual(firstPath(graph, from: 0, to: goal), expected)
      }
    }
  }
}
