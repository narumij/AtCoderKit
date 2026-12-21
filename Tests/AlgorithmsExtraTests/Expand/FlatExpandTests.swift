import Algorithms
import AlgorithmsExtra
import XCTest

final class FlatExpandTests: XCTestCase {

  func test_eagerMatchesLazyAndAcceptsNonEscapingStep() {
    func expand(_ visits: inout [Int]) -> [Int] {
      [1, 2].flatExpand(preorder: 0) { node, x in
        visits.append(node)
        return [node + x, node - x]
      }
    }
    var visits = [Int]()
    let expected = [1, 2].lazy.flatExpand(preorder: 0) { n, x in [n + x, n - x] }
    XCTAssertEqual(expand(&visits), Array(expected))
    XCTAssertEqual(visits, [0, 1, -1])
    XCTAssertEqual([Int]().flatExpand(preorder: 5) { _, _ in [0] }, [5])
  }

  func test_eagerPartialRangeStopsAtLeaves() {
    let nodes = (7...).flatExpand(preorder: 0) { n, depth in n == 0 ? [depth, -depth] : [] }
    XCTAssertEqual(nodes, [0, 7, -7])
  }

  func test_expansionMatchesExplicitStack() {
    for depth in 0...7 {
      let levels = (1...8).prefix(depth)
      for mask in 0..<16 {
        func children(_ node: Int, _ level: Int) -> [Int] {
          mask & (1 << (node % 4)) == 0 ? [node + 1, node + level] : []
        }
        let expected = levels.stackFlatExpand(preorder: 0, children)
        XCTAssertEqual(Array(levels.lazy.stackFlatExpand(preorder: 0, children)), expected)
        XCTAssertEqual(levels.flatExpand(preorder: 0, children), expected)
        XCTAssertEqual(Array(levels.lazy.flatExpand(preorder: 0, children)), expected)
      }
    }
  }

  func test_eagerReadsEachSiblingOnlyAfterThePreviousSubtree() {
    var pulled = [Int]()
    let levels = [99, 1, 2].dropFirst()
    let nodes = levels.flatExpand(preorder: 0) { node, level in
      let children = node == 0 ? [1, 2] : [node * 10 + level]
      return AnyIterator(children.lazy.map { child in
        pulled.append(child)
        return child
      }.makeIterator())
    }
    XCTAssertEqual(nodes, [0, 1, 12, 2, 22])
    XCTAssertEqual(pulled, [1, 12, 2, 22])
  }

  func test_eagerOptionalNodes() {
    let optional = [1].flatExpand(preorder: Int?.none) { _, x in [nil, x] }
    XCTAssertEqual(optional, [nil, nil, 1])
  }

  #if !FLAT_EXPAND_COMPOSITION
  func test_eagerStackDeepSingleBranch() {
    let nodes = (0..<100_000).flatExpand(preorder: 0) { n, _ in CollectionOfOne(n + 1) }
    XCTAssertEqual(nodes, Array(0...100_000))
  }
  #endif

  func test_singleChoiceMatchesReductions() {
    let input = [99, 1, 2, 3].dropFirst()
    let sums = input.lazy.flatExpand(preorder: 10) { sum, x in CollectionOfOne(sum + x) }
    XCTAssertEqual(Array(sums), input.reductions(10, +))
  }

  func test_depthFirstOrderAndDuplicates() {
    let sums = [1, 2].lazy.flatExpand(preorder: 0) { sum, x in [sum, sum + x] }
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
    XCTAssertEqual(Array(sums), [0, 0, 0, 2, 1, 1, 3])
  }

  func test_fullDepthMatchesFlatReduce() {
    func step(_ prefix: String, _ x: String) -> AnyIterator<String> {
      let choices = prefix == "a" ? [] : [prefix + x, prefix + "-"]
      return AnyIterator(choices.makeIterator())
    }
    let input = ["a", "b", "c"]
    let all = Array(input.lazy.flatExpand(preorder: "", step))
    XCTAssertEqual(all, ["", "a", "-", "-b", "-bc", "-b-", "--", "--c", "---"])
    XCTAssertEqual(all.filter { $0.count == input.count }, Array(input.lazy.flatReduce("", step)))
  }

  func test_emptyInputAndOptionalStates() {
    let empty = [Int]().lazy.flatExpand(preorder: Int?.none) { _, _ in [Int?]() }
    XCTAssertEqual(Array(empty), [nil])
    let rows = [1].lazy.flatExpand(preorder: Int?.none) { _, x in [nil, x] }
    XCTAssertEqual(Array(rows), [nil, nil, 1])
  }

  func test_interleavedIteratorsKeepSeparateBranches() {
    let nodes = [1, 2].lazy.flatExpand(preorder: 0) { n, x in [n + x, n - x] }
    var a = nodes.makeIterator()
    var b = nodes.makeIterator()
    XCTAssertEqual(a.next(), 0)
    XCTAssertEqual(a.next(), 1)
    XCTAssertEqual(b.next(), 0)
    XCTAssertEqual(a.next(), 3)
    XCTAssertEqual(b.next(), 1)
    XCTAssertEqual(a.next(), -1)
    XCTAssertEqual(b.next(), 3)
  }

  func test_stopBeforeExpandingMatchOrReadingSiblings() {
    var expanded = [String]()
    var pulled = 0
    let paths = (0..<10).lazy.flatExpand(preorder: "") { prefix, _ in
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
    let all = steps.lazy.flatExpand(preorder: start, step)
    let costs = all.lazy.filter { $0.vertex == goal }.map(\.xor)
    XCTAssertEqual(Array(costs), [1, 6])
    XCTAssertEqual(costs.min(), 1)
    XCTAssertEqual(steps.lazy.flatReduce(start, step).map(\.xor), [6])
  }

  #if !FLAT_EXPAND_COMPOSITION
  func test_lazyStackDeepSingleBranch() {
    let rows = (0..<100_000).lazy.flatExpand(preorder: 0) { n, _ in CollectionOfOne(n + 1) }
    XCTAssertEqual(rows.reduce(0) { count, _ in count + 1 }, 100_001)
  }
  #endif

  func test_partialRangeVisitsBranchesOfDifferentDepths() {
    var depths: [Int] = []
    let nodes = (0...).lazy.flatExpand(preorder: 1) { n, depth -> [Int] in
      depths.append(depth)
      return n < 3 ? [2 * n, 2 * n + 1] : []
    }
    XCTAssertEqual(Array(nodes), [1, 2, 4, 5, 3])
    XCTAssertEqual(depths, [0, 1, 2, 2, 1])
  }

  func test_partialRangeStartsAtLowerBoundAndStopsOnDemand() {
    var depths: [Int] = []
    let nodes = (7...).lazy.flatExpand(preorder: 0) { n, depth in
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
    let events = (0...).lazy.flatExpand(preorder: Event.enter(0)) { event, _ -> [Event] in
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
    let events = (0...).lazy.flatExpand(preorder: Event.enter(0)) { event, _ -> [Event] in
      guard case .enter(let v) = event, seen.insert(v).inserted else { return [] }
      return prerequisites[v].map(Event.enter) + [.leave(v)]
    }
    XCTAssertEqual(Array(events), [
      .enter(0), .enter(1), .enter(2), .leave(2), .leave(1), .enter(2), .leave(0),
    ])
  }

  func test_stoppingAtChildDoesNotEmitPendingLeaves() {
    var expanded: [Event] = []
    let events = (0...).lazy.flatExpand(preorder: Event.enter(0)) { event, _ -> [Event] in
      expanded.append(event)
      guard case .enter(let v) = event else { return [] }
      return [.enter(v + 1), .leave(v)]
    }
    XCTAssertEqual(Array(events.prefix(2)), [.enter(0), .enter(1)])
    XCTAssertEqual(expanded, [.enter(0)])
  }
}

// Explicit stack for measurements and deep traversal tests only.
private extension Collection {
  func stackFlatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: (Node, Element) -> Children
  ) -> [Node] where Children.Element == Node {
    var nodes = [initial]
    guard startIndex != endIndex else { return nodes }

    let children = step(initial, self[startIndex])
    var stack = [(next: index(after: startIndex), children: children.makeIterator())]
    while let top = stack.indices.last {
      guard let child = stack[top].children.next() else {
        stack.removeLast()
        continue
      }
      nodes.append(child)
      let i = stack[top].next
      if i != endIndex {
        stack.append((index(after: i), step(child, self[i]).makeIterator()))
      }
    }
    return nodes
  }
}

// Explicit stack for measurements and deep traversal tests only.
private extension LazyCollectionProtocol {
  func stackFlatExpand<Node, Children: Sequence>(
    preorder initial: Node,
    _ step: @escaping (Node, Element) -> Children
  ) -> some Sequence<Node> where Children.Element == Node {
    typealias Visit = (value: Node, index: Index)
    typealias Frame = (index: Index, children: Children.Iterator)
    return sequence(state: (previous: Visit?.none, stack: [Frame]())) { traversal -> Node? in
      guard let parent = traversal.previous else {
        traversal.previous = (initial, startIndex)
        return .some(initial)
      }

      // Expand only when the caller asks for another visit.
      if parent.index != endIndex {
        let children = step(parent.value, self[parent.index])
        traversal.stack.append((index(after: parent.index), children.makeIterator()))
      }

      while let top = traversal.stack.indices.last {
        if let child = traversal.stack[top].children.next() {
          traversal.previous = (child, traversal.stack[top].index)
          return .some(child)
        }
        traversal.stack.removeLast()
      }
      return nil
    }
  }
}
