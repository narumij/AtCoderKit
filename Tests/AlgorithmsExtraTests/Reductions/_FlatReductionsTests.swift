import AtCoderKit
import XCTest

final class _FlatReductionsTests: XCTestCase {

  func test_singleChoiceMatchesReductions() {
    let input = [99, 1, 2, 3].dropFirst()
    let sums = input.lazy._flatReductions(10) { sum, x in CollectionOfOne(sum + x) }
    XCTAssertEqual(Array(sums), input.reductions(10, +))
  }

  func test_depthFirstOrderAndDuplicates() {
    let sums = [1, 2].lazy._flatReductions(0) { sum, x in [sum, sum + x] }
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
  }

  func testEagerDeepPath() {
    let depth = 100_000
    let states = (0..<depth)._flatReductions(0) { state, _ in CollectionOfOne(state + 1) }
    XCTAssertTrue(states.elementsEqual(0...depth))
  }

  func test_fullDepthMatchesFlatReduce() {
    func step(_ prefix: String, _ x: String) -> AnyIterator<String> {
      let choices = prefix == "a" ? [] : [prefix + x, prefix + "-"]
      return AnyIterator(choices.makeIterator())
    }
    let input = ["a", "b", "c"]
    let all = Array(input.lazy._flatReductions("", step))
    XCTAssertEqual(input._flatReductions("", step), all)
    XCTAssertEqual(all, ["", "a", "-", "-b", "-bc", "-b-", "--", "--c", "---"])
    XCTAssertEqual(all.filter { $0.count == input.count }, Array(input.lazy.flatReduce("", step)))
  }

  func test_emptyInputAndOptionalStates() {
    let empty = [Int]().lazy._flatReductions(Int?.none) { _, _ in [Int?]() }
    XCTAssertEqual(Array(empty), [nil])
    let rows = [1].lazy._flatReductions(Int?.none) { _, x in [nil, x] }
    XCTAssertEqual(Array(rows), [nil, nil, 1])
  }

  func test_stopBeforeExpandingMatchOrReadingSiblings() {
    var expanded = [String]()
    var pulled = 0
    let paths = (0..<10).lazy._flatReductions("") { prefix, _ in
      expanded.append(prefix)
      return ["a", "b"].lazy.map { letter in
        pulled += 1
        return prefix + letter
      }
    }
    XCTAssertEqual(Array(paths.prefix(1)), [""])
    XCTAssertTrue(expanded.isEmpty)
    XCTAssertEqual(paths.first { $0.count == 2 }, "aa")
    XCTAssertEqual(expanded, ["", "a"])
    XCTAssertEqual(pulled, 2)
  }

  // ABC396 D — 直接到着する経路と、もう一つの頂点を経由する経路。
  func test_minimumXorAtDifferentDepths() {
    let edges = [[(2, 1), (1, 3)], [(0, 3), (2, 5)], [(0, 1), (1, 5)]]
    typealias Path = (vertex: Int, visited: Int, xor: Int)
    let start: Path = (0, 1, 0)
    let goal = 2
    func step(_ path: Path, _: Int) -> [Path] {
      if path.vertex == goal { return [] }
      return edges[path.vertex].compactMap { vertex, weight in
        let bit = 1 << vertex
        guard path.visited & bit == 0 else { return nil }
        return (vertex, path.visited | bit, path.xor ^ weight)
      }
    }
    let steps = 1..<edges.count
    let all = steps.lazy._flatReductions(start, step)
    let costs = all.lazy.filter { $0.vertex == goal }.map(\.xor)
    XCTAssertEqual(Array(costs), [1, 6])
    XCTAssertEqual(costs.min(), 1)
    XCTAssertEqual(steps.lazy.flatReduce(start, step).map(\.xor), [6])
  }

  func test_deepSingleBranch() {
    let rows = (0..<10_000).lazy._flatReductions(0) { n, _ in CollectionOfOne(n + 1) }
    XCTAssertEqual(rows.reduce(0) { count, _ in count + 1 }, 10_001)
  }

  func test_withoutInitialMatchesReductions() {
    for input in [[Int](), [5], [5, 2, 3]] {
      let sums = input.lazy._flatReductions { x, y in CollectionOfOne(x + y) }
      XCTAssertEqual(Array(sums), input.reductions(+))
    }
  }

  func test_withoutInitialVisitsFirstElementOnce() {
    let input = [99, 1, 2, 3].dropFirst()
    var calls = 0
    let rows = input.lazy._flatReductions { x, y in
      calls += 1
      return [x + y, x - y]
    }
    XCTAssertEqual(Array(rows.prefix(1)), [1])
    XCTAssertEqual(calls, 0)
    XCTAssertEqual(Array(rows), [1, 3, 6, 0, -1, 2, -4])
    XCTAssertEqual(calls, 3)
  }

  func test_nilIsAValidFirstElement() {
    let input: [Int?] = [nil, 2]
    let rows = input.lazy._flatReductions { _, value in [value] }
    XCTAssertEqual(Array(rows), [nil, 2])
  }

  func test_partialRangeVisitsBranchesOfDifferentDepths() {
    var depths: [Int] = []
    let nodes = (0...).lazy._flatReductions(1) { n, depth -> [Int] in
      depths.append(depth)
      return n < 3 ? [2 * n, 2 * n + 1] : []
    }
    XCTAssertEqual(Array(nodes), [1, 2, 4, 5, 3])
    XCTAssertEqual(depths, [0, 1, 2, 2, 1])
  }

  func test_partialRangeStartsAtLowerBoundAndStopsOnDemand() {
    var depths: [Int] = []
    let nodes = (7...).lazy._flatReductions(0) { n, depth in
      depths.append(depth)
      return [n + 1]
    }
    XCTAssertTrue(depths.isEmpty)
    XCTAssertEqual(Array(nodes.prefix(3)), [0, 1, 2])
    XCTAssertEqual(depths, [7, 8])
  }

  private enum Event: Equatable {
    case enter(Int)
    case leave(Int)
  }

  // ABC448 D — 同じ値が兄弟に現れても、現在の経路にだけ注目する。
  func test_leaveRestoresPathBeforeEnteringSibling() {
    let children = [[1, 3], [2], [], []]
    let labels = ["a", "b", "a", "b"]
    let events = (0...).lazy._flatReductions(Event.enter(0)) { event, _ -> [Event] in
      guard case .enter(let v) = event else { return [] }
      return children[v].map(Event.enter) + [.leave(v)]
    }

    var frequencies: [String: Int] = [:]
    var duplicates: [Int] = []
    var order: [Event] = []
    for event in events {
      order.append(event)
      switch event {
      case .enter(let v):
        frequencies[labels[v], default: 0] += 1
        if frequencies.values.contains(where: { $0 > 1 }) { duplicates.append(v) }
      case .leave(let v):
        frequencies[labels[v]]! -= 1
      }
    }
    XCTAssertEqual(order, [
      .enter(0), .enter(1), .enter(2), .leave(2),
      .leave(1), .enter(3), .leave(3), .leave(0),
    ])
    XCTAssertEqual(duplicates, [2])
    XCTAssertEqual(frequencies, ["a": 0, "b": 0])
  }

  // ABC315 E — 0 と 1 がともに 2 に依存する。2 の処理は 1 より先に一度だけ終える。
  func test_sharedPrerequisiteLeavesOnce() {
    let prerequisites = [[1, 2], [2], []]
    var seen: Set<Int> = []
    let events = (0...).lazy._flatReductions(Event.enter(0)) { event, _ -> [Event] in
      guard case .enter(let v) = event, seen.insert(v).inserted else { return [] }
      return prerequisites[v].map(Event.enter) + [.leave(v)]
    }
    XCTAssertEqual(Array(events), [
      .enter(0), .enter(1), .enter(2), .leave(2), .leave(1), .enter(2), .leave(0),
    ])
  }

  func test_stoppingAtChildDoesNotEmitPendingLeaves() {
    var expanded: [Event] = []
    let events = (0...).lazy._flatReductions(Event.enter(0)) { event, _ -> [Event] in
      expanded.append(event)
      guard case .enter(let v) = event else { return [] }
      return [.enter(v + 1), .leave(v)]
    }
    XCTAssertEqual(Array(events.prefix(2)), [.enter(0), .enter(1)])
    XCTAssertEqual(expanded, [.enter(0)])
  }
}
