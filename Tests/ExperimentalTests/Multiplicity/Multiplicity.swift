import Algorithms
import AlgorithmsAdvance
import AlgorithmsExtra

// 小さい入力の検算用。多重度も途中の積も Int に収まる範囲で使う。
struct Weighted<Representative> {
  let representative: Representative
  let multiplicity: Int
}

// ABC193 D。引く順番は残し、同じ数字のカードの個体差だけを消す。
func orderedDraws(remaining: [Int: Int]) -> some Sequence<Weighted<[Int]>> {
  let digits = remaining.keys.sorted()
  return product(digits, digits).lazy.compactMap { a, b in
    let first = remaining[a]!
    let second = remaining[b]! - (a == b ? 1 : 0)
    guard first > 0, second > 0 else { return nil }
    return Weighted(representative: [a, b], multiplicity: first * second)
  }
}

// ARC104 E。各位置で 1...limits[i] から選ぶ。等しい値には同じ順位を付ける。
func weightedOrders(limits: [Int]) -> some Sequence<Weighted<[Int]>> {
  partitionLabels(ofCount: limits.count).lazy.flatMap { labels in
    let count = (labels.max() ?? -1) + 1
    return (0..<count).permutations().lazy.compactMap { order -> Weighted<[Int]>? in
      let ranks = labels.map { order[$0] }
      var bounds = Array(repeating: Int.max, count: count)
      for (rank, limit) in zip(ranks, limits) {
        bounds[rank] = min(bounds[rank], limit)
      }
      let ways = increasingAssignments(bounds)
      guard ways > 0 else { return nil }
      return Weighted(representative: ranks, multiplicity: ways)
    }
  }
}

// 各順位の上限で値域を区切る。同じ区間から k 個選べば昇順への割り当ては一意。
private func increasingAssignments(_ bounds: [Int]) -> Int {
  var ways = [1] + Array(repeating: 0, count: bounds.count)
  var start = 0
  for end in Set(bounds).sorted() {
    let width = end - start
    // 大きい順位から更新して、同じ区間を二度使わない。
    for i in bounds.indices.reversed() where ways[i] > 0 {
      var choose = 1
      for j in i..<bounds.count {
        let k = j - i + 1
        guard bounds[j] >= end, k <= width else { break }
        choose = choose * (width - k + 1) / k
        ways[j + 1] += ways[i] * choose
      }
    }
    start = end
  }
  return ways[bounds.count]
}
