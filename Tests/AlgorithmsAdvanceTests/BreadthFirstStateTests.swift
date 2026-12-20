import AlgorithmsAdvance
import XCTest

final class BreadthFirstStateTests: XCTestCase {
  // ABC387 D 型。S.. / ..# / ..G では中央に入った向きで次の一手が変わる。
  func testAlternatingAxes() {
    struct State: Hashable {
      let cell: Int
      let horizontal: Bool
    }
    let starts = [true, false].map { State(cell: 0, horizontal: $0) }
    func moves(_ v: State) -> [State] {
      let d = v.horizontal ? 1 : 3
      return [v.cell - d, v.cell + d].compactMap { w in
        guard (0..<9).contains(w), w != 5 else { return nil }
        guard !v.horizontal || w / 3 == v.cell / 3 else { return nil }
        return State(cell: w, horizontal: !v.horizontal)
      }
    }
    let visits = breadthFirst(from: starts, neighbors: moves)
    let center = visits.filter { $0.vertex.cell == 4 && $0.distance == 2 }
    XCTAssertEqual(center.map { $0.vertex.horizontal }, [true, false])
    let goal = visits.first { $0.vertex.cell == 8 }
    XCTAssertEqual(goal?.distance, 4)
    XCTAssertEqual(goal?.source, starts[1])
    XCTAssertEqual(goal?.parent?.cell, 7)
  }

  // 同じ頂点に最短で届く始点が複数ある場合、先着した一つだけを返す。
  func testSourceOrderBreaksTies() {
    let graph = [[2], [2], [3], []]
    for sources in [[0, 1], [1, 0]] {
      let visits = breadthFirst(from: sources) { graph[$0] }
      let goal = visits.first { $0.vertex == 3 }
      XCTAssertEqual(goal?.source, sources[0])
      XCTAssertEqual(goal?.distance, 2)
    }
  }
}
