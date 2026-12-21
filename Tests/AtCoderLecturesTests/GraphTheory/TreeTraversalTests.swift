import XCTest

import AtCoderLectures

final class TreeTraversalTests: XCTestCase {
  func testEveryPairAgainstExplicitRootPaths() {
    let tree = RootedTree(root: 2, children: [[1], [], [3, 0], [4, 5], [], []])
    let paths = [[2, 0], [2, 0, 1], [2], [2, 3], [2, 3, 4], [2, 3, 5]]
    for (u, a) in paths.enumerated() {
      for (v, b) in paths.enumerated() {
        let shared = zip(a, b).prefix { $0 == $1 }.count
        XCTAssertEqual(tree.lowestCommonAncestor(u, v), a[shared - 1])
        XCTAssertEqual(tree.distance(from: u, to: v), a.count + b.count - 2 * shared)
        XCTAssertEqual(tree.isAncestor(u, of: v), b.contains(u))
      }
    }
  }

  func testSubtreeRangeSkipsUnrelatedDescendants() {
    final class Probe: RootedTreeProtocol, ChildEnumeration {
      let vertexCount = 5
      let root = 0
      var expanded = [Int]()
      func children(of vertex: Int) -> [Int] {
        expanded.append(vertex)
        return [[1, 2], [3], [4], [], []][vertex]
      }
    }
    let tree = Probe()
    XCTAssertEqual(tree.subtreeRange(of: 1), 1..<3)
    XCTAssertEqual(tree.expanded, [0, 1, 3])
    XCTAssertEqual(tree.subtreeRange(of: 2), 3..<5)
    XCTAssertEqual(tree.subtreeRange(of: 0), 0..<5)
  }

  func testChildOrderAndParentQueries() {
    let t = RootedTree(root: 2, children: [[1], [], [3, 0], [4, 5], [], []])
    XCTAssertEqual(t.preorder(), [2, 3, 4, 5, 0, 1])
    XCTAssertEqual(t.postorder(), [4, 5, 3, 1, 0, 2])
    XCTAssertEqual(t.levelOrder(), [2, 3, 0, 4, 5, 1])
    XCTAssertEqual(t.subtreeRange(of: 3), 1..<4)
    XCTAssertEqual(t.descendantCounts(), [1, 0, 5, 2, 0, 0])
    XCTAssertEqual(t.height(of: 2), 2)
    XCTAssertEqual(t.lowestCommonAncestor(4, 1), 2)
    XCTAssertEqual(t.distance(from: 1, to: 4), 4)
    XCTAssertTrue(t.isAncestor(3, of: 5))
    XCTAssertFalse(t.isAncestor(0, of: 5))
    XCTAssertNil(t.ancestor(of: 1, steps: 3))
    XCTAssertEqual(t.ancestor(of: 1, steps: 0), 1)
  }
  func testTreeProperties() {
    XCTAssertNil(Tree(vertexCount: 3, edges: [(0, 1), (1, 0)]))
    let single = Tree(vertexCount: 1, edges: [])!
    XCTAssertEqual(single.leaves, [0])
    XCTAssertEqual(single.diameter(), [0])
    let t = Tree(from: ParentArray([nil, 0, 1, 2, 3, 4]))!
    XCTAssertEqual(Set(t.centroids()), [2, 3])
    XCTAssertEqual(Set(t.centers()), [2, 3])
    XCTAssertEqual(t.path(from: 5, to: 2), [5, 4, 3, 2])
    XCTAssertEqual(t.diameter().count, 6)
    XCTAssertEqual(t.rooted(at: 4).children(of: 4), [3, 5])
  }
  func testCenterAndCentroid() {
    // 0 に葉を 3 枚と、長さ 3 の枝をつなぐ。
    let tree = Tree(vertexCount: 7, edges: [
      (0, 1), (0, 2), (0, 3), (0, 4), (4, 5), (5, 6),
    ])!
    // 一番遠い頂点までの距離を最小にするなら 4。
    XCTAssertEqual(tree.centers(), [4])
    // 取り除いた後の最大の成分を最小にするなら 0。
    XCTAssertEqual(tree.centroids(), [0])
    XCTAssertEqual(Tree(vertexCount: 1, edges: [])!.centroids(), [0])
  }

  func testBinaryOrder() {
    let tree = BinaryTree(root: 0, left: [1, nil, nil, nil], right: [2, 3, nil, nil])
    XCTAssertEqual(tree.inorder(), [1, 3, 0, 2])
    XCTAssertEqual(tree.preorder(), [0, 1, 3, 2])
  }
  func testLongChain() {
    let n = 50000
    let tree = RootedTree(parents: [nil] + (0..<(n - 1)).map { Optional($0) })
    XCTAssertEqual(tree.postorder().first, n - 1)
    XCTAssertEqual(tree.height(of: 0), n - 1)
    XCTAssertEqual(tree.descendantCounts()[0], n - 1)
  }
}
