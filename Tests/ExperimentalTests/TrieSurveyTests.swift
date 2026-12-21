import AlgorithmsAdvance
import AlgorithmsExtra
import XCTest

final class TrieSurveyTests: XCTestCase {
  // ARC201 C
  private func coverCounts(_ words: [String]) -> [Int] {
    let mod = 998244353
    var trie = BinaryTrie()
    var terminal = Set<Int>()
    var counts = [(all: 1, good: 0)]
    return words.map { word in
      let path = trie.insertPath(word.utf8.lazy.map { $0 == 65 ? 0 : 1 })
      while counts.count <= path.last! { counts.append((1, 0)) }
      terminal.insert(path.last!)
      for v in path.reversed() {
        let a = trie[v, 0].map { counts[$0] } ?? (all: 1, good: 0)
        let b = trie[v, 1].map { counts[$0] } ?? (all: 1, good: 0)
        let all = a.all * b.all % mod
        let include = terminal.contains(v) ? all : 0
        counts[v] = ((all + include) % mod, (a.good * b.good + include) % mod)
      }
      return counts[0].good
    }
  }

  func testARC201C() {
    XCTAssertEqual(coverCounts(["A","B","BA","BB","AA","AB"]), [0,1,2,5,10,25])
    XCTAssertEqual(coverCounts(["A","B","AABA","AABB","AB","AA","AAA","BB","AAB","BA"]),
                   [0,1,2,4,8,20,41,82,170,425])
    let words = ["BA", "AA", "BB", "AB", "B", "A"]
    let actual = coverCounts(words)
    let leaves = Array(words.prefix(4))
    for i in words.indices {
      let subsets = words[...i].subsetReduce([String]()) { $0 + [$1] }
      let valid = subsets.count { chosen in
        leaves.allSatisfy { leaf in chosen.contains { leaf.hasPrefix($0) } }
      }
      XCTAssertEqual(actual[i], valid)
    }
  }

  // AGC047 B
  private func reachablePairs(_ words: [String]) -> Int {
    var trie = Trie<UInt8>()
    var initials = [Int: UInt32]()
    var answer = 0
    for word in words.sorted(by: { $0.utf8.count < $1.utf8.count }) {
      let bytes = Array(word.utf8)
      let path = trie.insertPath(bytes.dropFirst().reversed())
      var mask: UInt32 = 0
      for (v, c) in zip(path.reversed(), bytes) {
        mask |= 1 << (c - 97)
        answer += (mask & initials[v, default: 0]).nonzeroBitCount
      }
      initials[path.last!, default: 0] |= 1 << (bytes[0] - 97)
    }
    return answer
  }

  func testAGC047B() {
    XCTAssertEqual(reachablePairs(["abcxyx", "cyx", "abc"]), 1)
    XCTAssertEqual(reachablePairs(["b", "a", "abc", "c", "d", "ab"]), 5)
    var words = ["a", "b"]
    for _ in 1..<5 { words = ["a", "b"] + words.flatMap { ["a" + $0, "b" + $0] } }
    func shorten(_ s: String) -> Set<String> {
      guard s.count > 1 else { return [] }
      let a = String(s.dropFirst())
      let b = String(s.prefix(1)) + s.dropFirst(2)
      return shorten(a).union(shorten(b)).union([a, b])
    }
    XCTAssertEqual(reachablePairs(words), words.map { shorten($0).count }.reduce(0, +))
  }
}
