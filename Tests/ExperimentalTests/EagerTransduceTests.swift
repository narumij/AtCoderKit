import Algorithms
import AlgorithmsExtra
import XCTest

// 有限入力で合成を比べる。配列のコピーと探索幅は意図的に最適化しない。
// 最終結果を比較するときは、同じ引数なら同じ候補を返すものとする。
private enum Failure: Error { case rejected }

// 1. Reduce が次の状態を受け取る。分岐版だけ、各段で全枝を実体化する。
private extension Array {
  func eagerFlatReduce<S>(_ initial: S, _ step: (S, Element) -> [S]) -> [S] {
    reduce([initial]) { states, x in states.flatMap { step($0, x) } }
  }

  // 2. Transduce は状態に出力列を添える。4通りの違いはペアの包み方。
  func plainPath<S, V>(_ initial: S, _ step: (S, Element) -> (S, V)) -> (S, [V]) {
    reduce((initial, [V]())) { path, x in
      let (next, value) = step(path.0, x)
      return (next, path.1 + [value])
    }
  }

  func maybePath<S, V>(_ initial: S, _ step: (S, Element) -> (S, V)?) -> (S, [V])? {
    maybeReduce((initial, [V]())) { path, x in
      step(path.0, x).map { next, value in (next, path.1 + [value]) }
    }
  }

  func resultPath<S, V>(
    _ initial: S, _ step: (S, Element) -> Result<(S, V), Failure>
  ) -> Result<(S, [V]), Failure> {
    resultReduce((initial, [V]())) { path, x in
      step(path.0, x).map { next, value in (next, path.1 + [value]) }
    }
  }

  func flatPaths<S, V>(_ initial: S, _ step: (S, Element) -> [(S, V)]) -> [(S, [V])] {
    eagerFlatReduce((initial, [V]())) { path, x in
      step(path.0, x).map { next, value in (next, path.1 + [value]) }
    }
  }

  // 3. Selections では出力列そのものが状態。状態と出力列を二重に持たずに済む。
  func plainPrefix<V>(_ next: ([V], Element) -> V) -> [V] {
    reduce([V]()) { prefix, x in prefix + [next(prefix, x)] }
  }

  func maybePrefix<V>(_ next: ([V], Element) -> V?) -> [V]? {
    maybeReduce([V]()) { prefix, x in next(prefix, x).map { prefix + [$0] } }
  }

  func resultPrefix<V>(_ next: ([V], Element) -> Result<V, Failure>) -> Result<[V], Failure> {
    resultReduce([V]()) { prefix, x in next(prefix, x).map { prefix + [$0] } }
  }

  func flatPrefixes<V>(_ next: ([V], Element) -> [V]) -> [[V]] {
    eagerFlatReduce([V]()) { prefix, x in next(prefix, x).map { prefix + [$0] } }
  }

  // 4. Collect は履歴に依存しない。先に変換すると各入力につき一度だけで済む。
  func eagerFlatCollect<V>(_ transform: (Element) -> [V]) -> [[V]] {
    map(transform).flatPrefixes { _, axis in axis }
  }

  // 5. 全ノードを行きがけ順に出す。葉だけを返す flatPaths とは枝刈り時の結果も異なる。
  func eagerFlatReductions<S>(_ initial: S, _ step: (S, Element) -> [S]) -> [S] {
    var nodes = [S]()
    func visit(_ i: Int, _ state: S) {
      nodes.append(state)
      guard i < count else { return }
      for next in step(state, self[i]) { visit(i + 1, next) }
    }
    visit(0, initial)
    return nodes
  }
}

final class EagerTransduceTests: XCTestCase {
  func testSinglePathAndFailure() {
    for n in 0...5 {
      for xs in [-1, 0, 1].repeatedPermutations(ofCount: n) {
        func pair(_ s: Int, _ x: Int) -> (Int, Bool) { (s + x, s == x) }
        func maybe(_ s: Int, _ x: Int) -> (Int, Bool)? { s + x < 0 ? nil : pair(s, x) }
        func checked(_ s: Int, _ x: Int) -> Result<(Int, Bool), Failure> {
          s + x < 0 ? .failure(.rejected) : .success(pair(s, x))
        }
        let a = xs.plainPath(0, pair)
        let b = xs.transduce(0, pair)
        XCTAssertEqual(a.0, b.state)
        XCTAssertEqual(a.1, b.outputs)
        let c = xs.maybePath(0, maybe)
        let d = xs.maybeTransduce(0, maybe)
        XCTAssertEqual(c?.0, d?.state)
        XCTAssertEqual(c?.1, d?.outputs)
        let e = xs.resultPath(0, checked)
        let f = xs.resultTransduce(0, checked)
        XCTAssertEqual(e.map { $0.0 }, f.map { $0.state })
        XCTAssertEqual(e.map { $0.1 }, f.map { $0.outputs })

        func choose(_ p: [Int], _ x: Int) -> Int { (p.last ?? 0) + x }
        func valid(_ p: [Int], _ x: Int) -> Int? { choose(p, x) < 0 ? nil : choose(p, x) }
        func check(_ p: [Int], _ x: Int) -> Result<Int, Failure> {
          valid(p, x).map { .success($0) } ?? .failure(.rejected)
        }
        XCTAssertEqual(xs.plainPrefix(choose), xs.selections(choose))
        XCTAssertEqual(xs.maybePrefix(valid), xs.maybeSelections(valid))
        XCTAssertEqual(xs.resultPrefix(check), xs.resultSelections(check))
        XCTAssertEqual(xs.plainPrefix { _, x in x }, xs.map { $0 })
        XCTAssertEqual(xs.maybePrefix { _, x in valid([], x) }, xs.maybeCollect { valid([], $0) })
        XCTAssertEqual(xs.resultPrefix { _, x in check([], x) }, xs.resultCollect { check([], $0) })
        XCTAssertEqual([0] + xs.plainPrefix(choose), xs.reductions(0, +))
        XCTAssertEqual(xs.maybePrefix(valid).map { [0] + $0 }, xs.maybeReductions(0) { valid([$0], $1) })
        XCTAssertEqual(xs.resultPrefix(check).map { [0] + $0 }, xs.resultReductions(0) { check([$0], $1) })
      }
    }
  }

  func testCompletePaths() {
    for n in 0...4 {
      for axes in [[], [1], [2, 1], [1, 1]].repeatedPermutations(ofCount: n) {
        func step(_ s: Int, _ axis: [Int]) -> [Int] { axis.map { s + $0 }.filter { $0 <= 4 } }
        func pair(_ s: Int, _ axis: [Int]) -> [(Int, Int)] { step(s, axis).map { ($0, $0 - s) } }
        func next(_ p: [Int], _ axis: [Int]) -> [Int] { step(p.last ?? 0, axis) }
        XCTAssertEqual(axes.flatReduce(0, step), axes.eagerFlatReduce(0, step))
        XCTAssertEqual(axes.flatSelections(next), axes.flatPrefixes(next))
        XCTAssertEqual(axes.flatCollect(), axes.eagerFlatCollect { $0 })
        XCTAssertEqual(axes._flatReductions(0, step), axes.eagerFlatReductions(0, step))
        XCTAssertEqual(axes.eagerFlatReduce(0, step), Array(axes.lazy.flatReduce(0, step)))
        XCTAssertEqual(axes.flatPrefixes(next), Array(axes.lazy.flatSelections(next)))
        XCTAssertEqual(axes.eagerFlatCollect { $0 }, Array(axes.lazy.flatCollect()))
        XCTAssertEqual(axes.eagerFlatReductions(0, step), Array(axes.lazy._flatReductions(0, step)))
        let eager = axes.flatPaths(0, pair)
        let paths = axes.flatTransduce(0, pair)
        XCTAssertEqual(paths.map { $0.state }, eager.map { $0.0 })
        XCTAssertEqual(paths.map { $0.outputs }, eager.map { $0.1 })
        let lazy = Array(axes.lazy.flatTransduce(0, pair))
        XCTAssertEqual(eager.map { $0.0 }, lazy.map { $0.state })
        XCTAssertEqual(eager.map { $0.1 }, lazy.map { $0.outputs })
      }
    }
  }

  func testEvaluationOrder() {
    let xs = [0, 1, 2]
    var calls = [Int]()
    func branch(_ s: Int, _ x: Int) -> [Int] {
      calls.append(s)
      return [2 * s, 2 * s + 1]
    }
    let leaves = xs.flatReduce(1, branch)
    XCTAssertEqual(calls, [1, 2, 3, 4, 5, 6, 7])
    calls = []
    let lazy = xs.lazy.flatReduce(1, branch)
    XCTAssertTrue(calls.isEmpty)
    XCTAssertEqual(Array(lazy), leaves)
    XCTAssertEqual(calls, [1, 2, 4, 5, 3, 6, 7])

    func axis(_ x: Int) -> [Int] {
      calls.append(x)
      return [0, 1]
    }
    calls = []
    let rows = xs.flatSelections { _, x in axis(x) }
    XCTAssertEqual(calls, [0, 1, 1, 2, 2, 2, 2])
    calls = []
    XCTAssertEqual(xs.flatCollect(axis), rows)
    XCTAssertEqual(calls, xs)
    calls = []
    let product = xs.lazy.flatCollect(axis)
    XCTAssertEqual(calls, xs)
    XCTAssertEqual(Array(product), rows)
    XCTAssertEqual(calls, xs)
  }

  func testOverloadsAndDepthLabels() {
    func step(_ x: Int, _ y: Int) -> [Int] { [x + y, x - y] }
    for xs in [[], [1], [1, 2, 3]] {
      XCTAssertEqual(xs._flatReductions(step), Array(xs.lazy._flatReductions(step)))
    }
    func children(_ s: Int, _ depth: Int) -> [Int] {
      depth < 9 ? [s + depth, s - depth] : []
    }
    XCTAssertEqual((7...)._flatReductions(0, children), Array((7...).lazy._flatReductions(0, children)))
    XCTAssertEqual((Int.max...)._flatReductions(1, children), [1])
  }

  func testPrunedPrefixIsStillVisited() {
    let axes = [[1, 2], []]
    XCTAssertEqual(axes.flatPrefixes { _, axis in axis }, [])
    XCTAssertEqual(axes.eagerFlatReductions(0) { _, axis in axis }, [0, 1, 2])
  }
}
