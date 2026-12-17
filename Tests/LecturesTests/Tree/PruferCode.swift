// 講座: Prüfer code https://info.atcoder.jp/entry/algorithm_lectures/prufer_code
//
// 講座との対応
// - 頂点は 0 ... N-1。N >= 2 の木と、各要素が 0 ... N-1 の長さ N - 2 の列が一対一に対応する（§3.3 定理 2）。
// - §3.2 定義 1（符号化）: 番号が最小の葉 u を選び、u の唯一の隣接頂点を記録して u を消す。これを N - 2 回。
// - §3.4（復号）: 頂点 v が列に現れる回数は deg(v) - 1（補題 3）。
//   i = 0, ..., N-3 について、残りの列 p_i, ... に現れない未処理の最小の頂点 u と p_i を結ぶ。最後に残る 2 頂点を結ぶ。
// - §3.6 は優先度付きキューで O(N log N) の実装を示し、O(N) にもできると述べている。
//   ここは講座が挙げる提出例（https://yukicoder.me/submissions/1195726）の O(N) 版に合わせた。
//   最小の葉を指す ptr は単調に進む。u を消して新しく葉になった v が ptr より小さければ、v が次の最小の葉。
//   そうでなければ ptr を次の葉まで進める。
// - N = 2 なら列は空で、木は辺 (0, 1) だけ。
//
// 木は辺の列で受け渡しする。隣接リストは符号化の中だけで作る。

enum PruferCode {

  /// §3.2 符号化。頂点数 n の木（辺 n - 1 本）の Prüfer code。n >= 2。
  static func encode(vertexCount n: Int, edges: [(Int, Int)]) -> [Int] {
    precondition(n >= 2 && edges.count == n - 1)
    var graph = [[Int]](repeating: [], count: n)
    for (u, v) in edges {
      graph[u].append(v)
      graph[v].append(u)
    }
    // deg[v] は残っている木での次数。消した頂点は 0
    var deg = graph.map(\.count)

    var ptr = 0
    while deg[ptr] != 1 { ptr += 1 }
    var u = ptr  // 現在の最小の葉

    var code: [Int] = []
    code.reserveCapacity(n - 2)
    for _ in 0..<(n - 2) {
      // u の唯一の隣接頂点（まだ消していないもの）
      let v = graph[u].first { deg[$0] > 0 }!
      code.append(v)
      deg[u] = 0
      deg[v] -= 1
      if deg[v] == 1 && v < ptr {
        // v が新しく葉になり、ptr より小さいので次の最小の葉
        u = v
      } else {
        ptr += 1
        while ptr < n && deg[ptr] != 1 { ptr += 1 }
        u = ptr
      }
    }
    return code
  }

  /// §3.4 復号。Prüfer code から木の辺（n - 1 本）を復元する。頂点数は code.count + 2。
  static func decode(_ code: [Int]) -> [(Int, Int)] {
    let n = code.count + 2
    precondition(code.allSatisfy { 0 <= $0 && $0 < n })
    // cnt[v] は残りの列に v が現れる回数（補題 3 により、残りの木での次数 - 1）。処理済みは -1
    var cnt = [Int](repeating: 0, count: n)
    for v in code { cnt[v] += 1 }

    var ptr = 0
    while cnt[ptr] != 0 { ptr += 1 }
    var u = ptr  // 残りの列に現れない、未処理の最小の頂点

    var edges: [(Int, Int)] = []
    edges.reserveCapacity(n - 1)
    for v in code {
      edges.append((u, v))
      cnt[u] = -1
      cnt[v] -= 1
      if cnt[v] == 0 && v < ptr {
        u = v
      } else {
        ptr += 1
        while ptr < n && cnt[ptr] != 0 { ptr += 1 }
        u = ptr
      }
    }
    // 最後に残る 2 頂点を結ぶ
    let rest = (0..<n).filter { cnt[$0] >= 0 }
    edges.append((rest[0], rest[1]))
    return edges
  }
}
