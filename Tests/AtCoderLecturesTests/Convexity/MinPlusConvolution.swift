// 講座: 凸数列の min-plus 畳み込み https://info.atcoder.jp/entry/algorithm_lectures/min_plus_convolution
//
// 講座との対応
// - §3 定義 1: A = (A_0, ..., A_N) が下に凸 ⟺ 階差 A_{i+1} - A_i が広義単調増加。
// - §4.1 定義 2: C_k = min_{i+j=k} (A_i + B_j)。C の長さは (N + 1) + (M + 1) - 1。
// - §4.2 定理 3: A、B がともに下に凸なら O(N + M)。
//     C_0 = A_0 + B_0、C の階差は A の階差と B の階差を昇順にマージしたもの。
//   講座 §4.3 の実装例 1（https://judge.yosupo.jp/submission/347758）と同じく、
//   階差の列を作ってマージし、C_0 から累積する。
// - 講座は凸 × 任意の場合を扱っていない（今後の予定とされている）ので、ここにも入れていない。

/// 下に凸な数列 a と b の min-plus 畳み込み。c[k] = min_{i+j=k} (a[i] + b[j])。
///
/// a、b は空でなく、どちらも下に凸であること。結果は長さ a.count + b.count - 1 で、下に凸。
func minPlusConvolutionConvex<T: AdditiveArithmetic & Comparable>(_ a: [T], _ b: [T]) -> [T] {
  precondition(!a.isEmpty && !b.isEmpty)
  // 階差の列。凸なので昇順に並んでいる
  let da = zip(a.dropFirst(), a).map { $0 - $1 }
  let db = zip(b.dropFirst(), b).map { $0 - $1 }
  // 二つの昇順の列をマージする
  var dc: [T] = []
  dc.reserveCapacity(da.count + db.count)
  var (i, j) = (0, 0)
  while i < da.count || j < db.count {
    if j == db.count || (i < da.count && da[i] < db[j]) {
      dc.append(da[i])
      i += 1
    } else {
      dc.append(db[j])
      j += 1
    }
  }
  // C_0 = A_0 + B_0 から、マージした階差を累積する
  var c = [a[0] + b[0]]
  c.reserveCapacity(dc.count + 1)
  for d in dc {
    c.append(c[c.count - 1] + d)
  }
  return c
}
