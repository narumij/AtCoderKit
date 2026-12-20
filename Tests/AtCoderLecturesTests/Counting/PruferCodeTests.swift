import XCTest

final class PruferCodeTests: XCTestCase {

  /// §3.2 定義どおり、毎回すべての頂点から最小の葉を探す
  private func naiveEncode(_ n: Int, _ edges: [(Int, Int)]) -> [Int] {
    var adjacent = [Set<Int>](repeating: [], count: n)
    for (u, v) in edges {
      adjacent[u].insert(v)
      adjacent[v].insert(u)
    }
    var code: [Int] = []
    for _ in 0..<(n - 2) {
      let u = (0..<n).first { adjacent[$0].count == 1 }!
      let v = adjacent[u].first!
      code.append(v)
      adjacent[u].remove(v)
      adjacent[v].remove(u)
    }
    return code
  }

  /// 辺の向きと順序をそろえた集合。同じ木かどうかの比較に使う
  private func canonical(_ edges: [(Int, Int)]) -> [[Int]] {
    edges.map { [min($0.0, $0.1), max($0.0, $0.1)] }.sorted { $0.lexicographicallyPrecedes($1) }
  }

  /// n 頂点・n - 1 本の辺が木になっているか（連結）
  private func isTree(_ n: Int, _ edges: [(Int, Int)]) -> Bool {
    guard edges.count == n - 1 else { return false }
    var parent = Array(0..<n)
    func find(_ x: Int) -> Int { parent[x] == x ? x : find(parent[x]) }
    for (u, v) in edges {
      let (a, b) = (find(u), find(v))
      if a == b { return false }
      parent[a] = b
    }
    return true
  }

  /// 頂点 i の親を 0 ... i-1 から選ぶ乱択の木。頂点番号はシャッフルする
  private func randomTree(_ n: Int, _ rng: inout Xorshift) -> [(Int, Int)] {
    let label = Array(0..<n).shuffled(using: &rng)
    return (1..<n).map { (label[$0], label[Int.random(in: 0..<$0, using: &rng)]) }
  }

  func test_twoVertices() {
    // N = 2 は空列と辺 (0, 1)
    XCTAssertEqual(PruferCode.encode(vertexCount: 2, edges: [(1, 0)]), [])
    XCTAssertEqual(canonical(PruferCode.decode([])), [[0, 1]])
  }

  func test_encodeMatchesDefinition() {
    var rng = Xorshift(seed: 41)
    for _ in 0..<300 {
      let n = Int.random(in: 2...40, using: &rng)
      let edges = randomTree(n, &rng)
      XCTAssertEqual(PruferCode.encode(vertexCount: n, edges: edges), naiveEncode(n, edges), "n=\(n)")
    }
  }

  func test_allCodesRoundTripAndCountTrees() {
    // 長さ N - 2 の全ての列を復号し、木になること、符号化で戻ることを確かめる。
    // 異なる列から異なる木ができるので、木は N^(N-2) 個（§4.1 Cayley の公式）
    for n in 2...7 {
      var trees = Set<[[Int]]>()
      var code = [Int](repeating: 0, count: n - 2)
      var total = 0
      while true {
        let edges = PruferCode.decode(code)
        XCTAssertTrue(isTree(n, edges), "code=\(code)")
        XCTAssertEqual(PruferCode.encode(vertexCount: n, edges: edges), code)
        // 補題 3: 現れる回数は次数 - 1
        var degree = [Int](repeating: 0, count: n)
        for (u, v) in edges {
          degree[u] += 1
          degree[v] += 1
        }
        for v in 0..<n {
          XCTAssertEqual(code.filter { $0 == v }.count, degree[v] - 1)
        }
        trees.insert(canonical(edges))
        total += 1
        // 次の列（n 進数として 1 増やす）
        var k = 0
        while k < code.count && code[k] == n - 1 {
          code[k] = 0
          k += 1
        }
        if k == code.count { break }
        code[k] += 1
      }
      let cayley = (0..<(n - 2)).reduce(1) { acc, _ in acc * n }
      XCTAssertEqual(total, cayley)
      XCTAssertEqual(trees.count, cayley, "n=\(n)")
    }
  }

  func test_largeRandomTreeRoundTrip() {
    var rng = Xorshift(seed: 42)
    let n = 100_000
    let edges = randomTree(n, &rng)
    let code = PruferCode.encode(vertexCount: n, edges: edges)
    XCTAssertEqual(code.count, n - 2)
    XCTAssertEqual(canonical(PruferCode.decode(code)), canonical(edges))
  }
}
