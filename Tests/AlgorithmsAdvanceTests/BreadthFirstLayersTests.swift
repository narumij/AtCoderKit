import AlgorithmsAdvance
import XCTest

final class BreadthFirstLayersTests: XCTestCase {
  // ABC436 D 型で、歩くのとワープするのを別の操作として数える。
  private func teleport(_ graph: [[Int]], _ labels: [Int]) -> [Int: (distance: Int, value: Int)] {
    var exits = Dictionary(grouping: labels.indices.filter { labels[$0] >= 0 }) { labels[$0] }
    return breadthFirstLayers(from: [0: 1], combining: +) { layer, send in
      var entries: [Int: Int] = [:]
      for (v, ways) in layer {
        for w in graph[v] { send(w, ways) }
        if labels[v] >= 0 { entries[labels[v], default: 0] += ways }
      }
      for (label, ways) in entries {
        guard let destinations = exits.removeValue(forKey: label) else { continue }
        for w in destinations { send(w, ways) }
      }
    }
  }

  func testTwoSimultaneousEntrances() {
    let result = teleport([[1, 2], [], [], []], [-1, 0, 0, 0])
    XCTAssertEqual(result[3]?.distance, 2)
    XCTAssertEqual(result[3]?.value, 2)
  }

  func testTeleportAgainstExplicitEdges() {
    let grid = [[1, 3], [0, 2, 4], [1, 5], [0, 4], [1, 3, 5], [2, 4]]
    for var code in 0..<729 {
      let labels = grid.map { _ -> Int in
        defer { code /= 3 }
        return code % 3 - 1
      }
      let result = teleport(grid, labels)
      let paths = ShortestPaths(from: 0, to: 5) { v in
        grid[v] + grid.indices.filter { labels[v] >= 0 && labels[v] == labels[$0] && v != $0 }
      }
      XCTAssertEqual(result[5]?.distance, paths?.distance)
      XCTAssertEqual(result[5]?.value, paths?.count)
    }
  }

  // ABC319 G 型。禁止辺は重複なし。未到達のまま残る頂点には各層で禁止辺がある。
  private func complement(_ banned: [[Int]], modulus: Int) -> [Int: (distance: Int, value: Int)] {
    var pending = Array(banned.indices.dropFirst())
    var excluded = Array(repeating: 0, count: banned.count)
    var lost = excluded
    return breadthFirstLayers(from: [0: 1], combining: { ($0 + $1) % modulus }) { layer, send in
      var total = 0
      for (v, ways) in layer {
        total = (total + ways) % modulus
        for w in banned[v] {
          excluded[w] += 1
          lost[w] = (lost[w] + ways) % modulus
        }
      }
      pending.removeAll { w in
        let reachable = excluded[w] < layer.count
        if reachable { send(w, (total - lost[w] + modulus) % modulus) }
        excluded[w] = 0
        lost[w] = 0
        return reachable
      }
    }
  }

  func testComplementAgainstAllFiveVertexGraphs() {
    let pairs = (0..<5).flatMap { i in ((i + 1)..<5).map { (i, $0) } }
    for mask in 0..<1024 {
      var banned = Array(repeating: [Int](), count: 5)
      var graph = banned
      for (i, pair) in pairs.enumerated() {
        let (v, w) = pair
        if mask & (1 << i) == 0 {
          graph[v].append(w)
          graph[w].append(v)
        } else {
          banned[v].append(w)
          banned[w].append(v)
        }
      }
      let expected = graph.indices.map { goal in ShortestPaths(from: 0, to: goal) { graph[$0] } }
      for modulus in [2, 998244353] {
        let result = complement(banned, modulus: modulus)
        for v in graph.indices {
          XCTAssertEqual(result[v]?.distance, expected[v]?.distance)
          XCTAssertEqual(result[v]?.value, expected[v]?.count.map { $0 % modulus })
        }
      }
    }
  }

  // ABC211 D
  func test_countShortestRoutesModuloPrime() {
    let graph = [[], [2, 3], [4, 1, 3], [2, 1, 4], [2, 3]]
    let visits = breadthFirstLayers(from: [1: 1], combining: { ($0 + $1) % 1_000_000_007 }) {
      layer, send in
      for (city, ways) in layer {
        for next in graph[city] { send(next, ways) }
      }
    }
    XCTAssertEqual(visits[4]?.distance, 2)
    XCTAssertEqual(visits[4]?.value, 2)
  }
}
