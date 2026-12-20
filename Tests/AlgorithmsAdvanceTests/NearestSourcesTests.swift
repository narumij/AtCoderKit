import AlgorithmsAdvance
import XCTest

final class NearestSourcesTests: XCTestCase {
  func testAgainstAllPairsDistances() {
    let arcs = (0..<4).flatMap { v in (0..<4).filter { $0 != v }.map { (v, $0) } }
    for mask in 0..<(1 << arcs.count) {
      var graph = Array(repeating: [Int](), count: 4)
      var d = Array(repeating: Array(repeating: 99, count: 4), count: 4)
      for i in 0..<4 { d[i][i] = 0 }
      for (i, arc) in arcs.enumerated() where mask & (1 << i) != 0 {
        graph[arc.0].append(arc.1)
        d[arc.0][arc.1] = 1
      }
      for m in 0..<4 {
        for i in 0..<4 {
          for j in 0..<4 { d[i][j] = min(d[i][j], d[i][m] + d[m][j]) }
        }
      }
      let sources = [2, 0, 1]
      for k in 1...3 {
        let answer = nearestSources(from: sources, taking: k) { graph[$0] }
        for v in 0..<4 {
          let expected = sources.filter { d[$0][v] < 99 }.sorted { d[$0][v] < d[$1][v] }.prefix(k)
          let visits = answer[v] ?? []
          XCTAssertEqual(visits.map(\.source), Array(expected))
          XCTAssertEqual(visits.map(\.distance), expected.map { d[$0][v] })
          for visit in visits {
            if let u = visit.parent {
              XCTAssertTrue(graph[u].contains(v))
              XCTAssertEqual(answer[u]?.first { $0.source == visit.source }?.distance, visit.distance - 1)
            } else {
              XCTAssertEqual(visit.source, v)
            }
          }
        }
      }
    }
  }

  func testDuplicatePathsDoNotCountAsDifferentSources() {
    let graph = [[2, 2], [3], [2], [2]]
    let visits = nearestSources(from: [0, 0, 1], taking: 2) { graph[$0] }
    XCTAssertEqual(visits[2]?.map(\.source), [0, 1])
    XCTAssertEqual(visits[2]?.map(\.distance), [1, 2])
    XCTAssertTrue(nearestSources(from: [0], taking: 0) { graph[$0] }.isEmpty)
  }

  func testTakingOneMatchesIndependentBreadthFirstIterators() {
    let graph = [[2, 2, 3], [3, 2], [4], [4], [0]]
    let sources = [1, 1, 0]
    let visits = breadthFirst(from: sources) { graph[$0] }
    let nearest = nearestSources(from: sources, taking: 1) { graph[$0] }
    var first = visits.makeIterator()
    XCTAssertEqual(first.next()?.vertex, 1)
    let all = Array(visits)
    XCTAssertEqual(all.map(\.vertex), [1, 0, 3, 2, 4])
    XCTAssertEqual(Array(IteratorSequence(first)).map(\.vertex), [0, 3, 2, 4])
    for visit in all {
      let candidate = nearest[visit.vertex]?.first
      XCTAssertEqual(candidate?.parent, visit.parent)
      XCTAssertEqual(candidate?.source, visit.source)
      XCTAssertEqual(candidate?.distance, visit.distance)
    }
  }

  func testNoWorkForEmptyLimits() {
    let sources = AnyIterator([1, 2].makeIterator())
    let visits = breadthFirst(from: sources, through: -1) { _ -> [Int] in
      XCTFail()
      return []
    }
    XCTAssertTrue(Array(visits).isEmpty)
    XCTAssertTrue(nearestSources(from: sources, taking: 0) { _ -> [Int] in
      XCTFail()
      return []
    }.isEmpty)
    XCTAssertEqual(sources.next(), 1)
  }
}
