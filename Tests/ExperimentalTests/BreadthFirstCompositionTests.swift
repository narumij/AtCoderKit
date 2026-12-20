import AlgorithmsAdvance
import XCTest

final class BreadthFirstCompositionTests: XCTestCase {
  // ABC348 D。外側の一歩は薬の使用、内側の一歩は隣のマスへの移動。
  private func reachable(_ graph: [[Int]], _ energy: [Int]) -> Bool {
    let goal = graph.count - 1
    let stops = breadthFirst(from: [0]) { v in
      breadthFirst(from: [v], through: energy[v]) { graph[$0] }.compactMap { visit in
        let w = visit.vertex
        return w == goal || energy[w] > 0 ? w : nil
      }
    }
    return stops.contains { $0.vertex == goal }
  }

  // 比較用に、薬を使うか見送るかを毎回分岐させる。
  private func exhaustive(_ graph: [[Int]], _ energy: [Int]) -> Bool {
    struct State: Hashable {
      let v: Int
      let remaining: Int
      let used: Int
    }
    var stack = [State(v: 0, remaining: 0, used: 0)]
    var seen = Set<State>()
    while let s = stack.popLast() {
      if s.v == graph.count - 1 { return true }
      guard seen.insert(s).inserted else { continue }
      let bit = 1 << s.v
      if energy[s.v] > 0 && s.used & bit == 0 {
        stack.append(State(v: s.v, remaining: energy[s.v], used: s.used | bit))
      }
      if s.remaining > 0 {
        for w in graph[s.v] {
          stack.append(State(v: w, remaining: s.remaining - 1, used: s.used))
        }
      }
    }
    return false
  }

  func testMedicinesOnTwoByThreeGrid() {
    // 0 が始点、5 が終点。途中の 4 マスは壁、空き、薬 1〜3 のいずれか。
    let grid = [[1, 3], [0, 2, 4], [1, 5], [0, 4], [1, 3, 5], [2, 4]]
    for layout in 0..<625 {
      var code = layout
      var energy = [0]
      for _ in 0..<4 {
        energy.append(code % 5 - 1)
        code /= 5
      }
      energy.append(0)
      let graph = grid.map { row in row.filter { energy[$0] >= 0 } }
      for initial in 0...3 {
        energy[0] = initial
        XCTAssertEqual(reachable(graph, energy), exhaustive(graph, energy), "\(energy)")
      }
    }
  }

  // ABC305 E。仮想始点から各警備員へ最大体力と本人の体力の差だけ払う。
  func testGuardsWithDifferentRadii() {
    let graph = [[1], [0, 2], [1, 3], [2, 4], [3, 5], [4]]
    for a in 0...5 {
      for b in 0...5 {
        let h = max(a, b)
        let d = dijkstra(count: 7, from: 6, initial: 0, infinity: Int.max) { v, cost, relax in
          if v == 6 {
            relax(0, h - a)
            relax(2, h - b)
          } else {
            for w in graph[v] { relax(w, cost + 1) }
          }
        }
        let covered = graph.indices.filter { d[$0] <= h }
        XCTAssertEqual(covered, graph.indices.filter { $0 <= a || abs($0 - 2) <= b })
      }
    }
  }
}
