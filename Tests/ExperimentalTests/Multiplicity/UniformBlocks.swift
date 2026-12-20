import AlgorithmsAdvance
import AlgorithmsExtra

/// 各段の edges[v] は v から選べる次の状態を列挙順に保持する。
/// 全段で同じ非空の状態集合を使い、全入口からの完走数が正で等しい区間に分ける。
/// 返す値は各区間の末尾（上限を含まない）と、入口ごとの共通の経路数。
/// 分割不能または計算途中の Int 桁あふれなら nil。重複した辺は別々に数える。
func uniformBlocks(_ layers: [[[Int]]]) -> [(end: Int, width: Int)]? {
  partitionUniformBlocks(layers) { _, _ in }
}

private func partitionUniformBlocks(
  _ layers: [[[Int]]], record: (Int, [Int]) -> Void
) -> [(end: Int, width: Int)]? {
  guard let first = layers.first else { return [] }
  let unit = Array(repeating: 1, count: first.count)
  var counts = unit
  var end = layers.count
  var blocks: [(end: Int, width: Int)] = []
  for i in layers.indices.reversed() {
    record(i, counts)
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

/// 各段で選んだ辺の添字を返す。同じ行き先への辺も区別する。
/// 区間内の各件数が Int に収まれば、全区間の件数の積は求めずに済む。
func unrankUniformPath(_ layers: [[[Int]]], from start: Int, at rank: Int) -> [Int]? {
  guard rank >= 0 else { return nil }
  if let first = layers.first, !first.indices.contains(start) { return nil }
  var suffixes = Array(repeating: [Int](), count: layers.count)
  guard let blocks = partitionUniformBlocks(layers, record: { suffixes[$0] = $1 }),
        let digits = unrankProduct(blocks.map { $0.width }, at: rank)
  else { return nil }
  var node = start
  var choices = [Int]()
  for (block, digit) in zip(blocks, digits) {
    var rest = digit
    while choices.count < block.end {
      let i = choices.count
      let edges = layers[i][node]
      guard let index = edges.indices.first(where: { index in
        let count = suffixes[i][edges[index]]
        if rest < count { return true }
        rest -= count
        return false
      }) else { return nil }
      choices.append(index)
      node = edges[index]
    }
  }
  return choices
}
