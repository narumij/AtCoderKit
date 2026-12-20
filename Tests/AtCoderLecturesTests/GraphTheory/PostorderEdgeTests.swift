import XCTest
@testable import AtCoderLectures

// 試作。辺の型と行き先の取り出し方は入力側で決める。
private protocol TreeEdges: TreeProtocol {
  associatedtype Edges: Sequence
  func edges(of vertex: Int) -> Edges
  func destination(of edge: Edges.Element) -> Int
}

private extension TreeEdges {
  /// 子から戻るたびに行きの辺を入力時の型のまま渡す。
  /// 各行を一度だけ読む。各辺の列挙・行き先の取得・処理が定数時間なら全体で O(N) 時間。
  func forEachPostorderEdge(from root: Int, _ visit: (Int, Edges.Element) -> Void) {
    var stack: [(vertex: Int, incoming: Edges.Element?, iterator: Edges.Iterator)] = [
      (root, nil, edges(of: root).makeIterator())
    ]
    while !stack.isEmpty {
      let i = stack.count - 1
      if let edge = stack[i].iterator.next() {
        let child = destination(of: edge)
        if i > 0 && child == stack[i - 1].vertex { continue }
        stack.append((child, edge, edges(of: child).makeIterator()))
      } else if let edge = stack.removeLast().incoming {
        visit(stack[i - 1].vertex, edge)
      }
    }
  }
}

private struct Rows: TreeEdges, NeighborEnumeration {
  let rows: [[Int]]
  var vertexCount: Int { rows.count }
  func neighbors(of vertex: Int) -> [Int] { rows[vertex] }
  func edges(of vertex: Int) -> [Int] { neighbors(of: vertex) }
  func destination(of edge: Int) -> Int { edge }
}

private final class LabeledRows: TreeEdges {
  let rows: [[(to: Int, label: String)]]
  var vertexCount: Int { rows.count }
  var reads: [Int]

  init(_ rows: [[(Int, String)]]) {
    self.rows = rows
    reads = Array(repeating: 0, count: rows.count)
  }

  func edges(of vertex: Int) -> [(to: Int, label: String)] {
    reads[vertex] += 1
    return rows[vertex]
  }

  func destination(of edge: (to: Int, label: String)) -> Int { edge.to }
}

// 既存の根付き木の API だけで書く案。postorder() の実装前なので型検査に留める。
private func ranks<T: RootedTreeProtocol & ChildEnumeration>(_ tree: T) -> [Int] {
  var height = Array(repeating: 0, count: tree.vertexCount)
  for v in tree.postorder() {
    height[v] = rank(ofChildren: tree.children(of: v).lazy.map { height[$0] })
  }
  return height
}

// B65。部下がいなければ 0、いれば直属の部下の最高階級より一つ上。
private func rank(ofChildren ranks: some Sequence<Int>) -> Int {
  guard let highest = ranks.max() else { return 0 }
  return highest + 1
}

final class PostorderEdgeTests: XCTestCase {
  // A65 の子孫数と B65 の高さ。頂点番号が親子順に並ぶとは仮定しない。
  private func totals(_ tree: Rows, root: Int) -> (counts: [Int], heights: [Int]) {
    var counts = Array(repeating: 0, count: tree.vertexCount)
    var heights = counts
    tree.forEachPostorderEdge(from: root) { parent, child in
      counts[parent] += counts[child] + 1
      heights[parent] = max(heights[parent], heights[child] + 1)
    }
    return (counts, heights)
  }

  func testAllRootsThroughSixVertices() {
    for n in 2...6 {
      let count = (0..<(n - 2)).reduce(1) { x, _ in x * n }
      for code in 0..<count {
        var k = code
        let digits = (0..<(n - 2)).map { _ -> Int in
          defer { k /= n }
          return k % n
        }
        var rows = Array(repeating: [Int](), count: n)
        for (u, v) in PruferCode.decode(digits) {
          rows[u].append(v)
          rows[v].append(u)
        }
        let tree = Rows(rows: rows)
        for root in 0..<n {
          let result = totals(tree, root: root)
          // 各頂点から根へ向かう経路で、通過した祖先の人数と最大距離を更新する。
          var parent = Array(repeating: -1, count: n)
          parent[root] = root
          var queue = [root]
          for i in 0..<n {
            let v = queue[i]
            for w in rows[v] where parent[w] == -1 {
              parent[w] = v
              queue.append(w)
            }
          }
          var children = Array(repeating: [Int](), count: n)
          for v in 0..<n where v != root { children[parent[v]].append(v) }
          var ranks = Array(repeating: 0, count: n)
          for v in queue.reversed() {
            ranks[v] = rank(ofChildren: children[v].map { ranks[$0] })
          }
          XCTAssertEqual(result.heights, ranks)
          var counts = Array(repeating: 0, count: n)
          var heights = counts
          for start in 0..<n {
            var v = start
            var distance = 0
            while v != root {
              v = parent[v]
              distance += 1
              counts[v] += 1
              heights[v] = max(heights[v], distance)
            }
          }
          XCTAssertEqual(result.counts, counts)
          XCTAssertEqual(result.heights, heights)
        }
      }
    }
  }

  func testEdgeLabelsAndSiblingOrder() {
    // 行きと帰りのラベルは異なる。葉ごとの文字列を子の入力順に連結する。
    let tree = LabeledRows([
      [(2, "a"), (1, "b")], [(0, "B")], [(0, "A"), (3, "c")], [(2, "C")],
    ])
    var text = ["", "", "", ""]
    tree.forEachPostorderEdge(from: 0) { parent, edge in
      text[parent] += edge.label + text[edge.to]
    }
    XCTAssertEqual(text, ["acb", "", "c", ""])
    XCTAssertEqual(tree.reads, [1, 1, 1, 1])
  }

  func testSingleVertexAndLongChain() {
    let single = totals(Rows(rows: [[]]), root: 0)
    XCTAssertEqual(single.counts, [0])
    XCTAssertEqual(single.heights, [0])
    let n = 100_000
    let rows = (0..<n).map { i in [i - 1, i + 1].filter { (0..<n).contains($0) } }
    let result = totals(Rows(rows: rows), root: n - 1)
    XCTAssertEqual(result.counts, Array(0..<n))
    XCTAssertEqual(result.heights, result.counts)
  }
}
