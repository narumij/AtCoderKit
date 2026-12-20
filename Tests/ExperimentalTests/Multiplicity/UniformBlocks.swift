import AlgorithmsExtra

/// 各段の edges[v] は v から選べる次の状態を列挙順に保持する。
/// 全段で同じ非空の状態集合を使い、全入口からの完走数が正で等しい区間に分ける。
/// 返す値は各区間の末尾（上限を含まない）と、入口ごとの共通の経路数。
/// 分割不能または計算途中の Int 桁あふれなら nil。重複した辺は別々に数える。
func uniformBlocks(_ layers: [[[Int]]]) -> [(end: Int, width: Int)]? {
  guard let first = layers.first else { return [] }
  let unit = Array(repeating: 1, count: first.count)
  var counts = unit
  var end = layers.count
  var blocks: [(end: Int, width: Int)] = []
  for i in layers.indices.reversed() {
    guard let next = layers[i].compactCollect({ edges in
      edges.compactReduce(0) { total, v in
        let (sum, overflow) = total.addingReportingOverflow(counts[v])
        return overflow ? nil : sum
      }
    }) else { return nil }
    if let width = next.first, width > 0, next.allSatisfy({ $0 == width }) {
      blocks.append((end, width))
      end = i
      counts = unit
    } else {
      counts = next
    }
  }
  return end == 0 ? blocks.reversed() : nil
}
