import Algorithms
import AlgorithmsExtra

/// Trie の各部分木が辞書順で占める順位範囲を保存する。順位は 0 始まり。
/// 同じ列は連続して並び、接頭辞はその子孫より先に並ぶ。
public struct TriePaths<Key: Comparable> {
  typealias Branch = (key: Key, child: Int)
  let branches: [[Branch]]
  private let ranges: [Range<Int>]

  // (astra) 親の番号は必ず子より小さい。終点を持つ枝だけをキーの昇順で受け取る。
  init(counts: [Int], children: (Int) -> [Branch]) {
    var ranges = Array(repeating: 0..<0, count: counts.count)
    ranges[0] = 0..<counts[0]
    branches = counts.indices.map { v in
      let edges = children(v)
      // (astra) 後ろから詰めると、先頭にこのノード自身で終わる列の分が残る。
      var end = ranges[v].upperBound
      for (_, child) in edges.reversed() {
        ranges[child] = (end - counts[child])..<end
        end -= counts[child]
      }
      return edges
    }
    self.ranges = ranges
  }

  /// 重複を含む登録件数を返す。
  public var totalCount: Int { ranges[0].count }

  private func terminalEnd(_ v: Int) -> Int {
    guard let first = branches[v].first else { return ranges[v].upperBound }
    return ranges[first.child].lowerBound
  }

  private func locate(_ path: some Sequence<Key>) -> (start: Int, node: Int?) {
    var start = 0
    let node = path.maybeReduce(0) { v, key in
      let edges = branches[v]
      let i = edges.partitioningIndex { $0.key >= key }
      guard i < edges.count else {
        start = ranges[v].upperBound
        return nil
      }
      start = ranges[edges[i].child].lowerBound
      return edges[i].key == key ? edges[i].child : nil
    }
    return (start, node)
  }

  /// 完全一致する列の順位範囲を返す。登録がなければ nil を返す。
  public func rank(_ path: some Sequence<Key>) -> Range<Int>? {
    let (start, node) = locate(path)
    guard let node else { return nil }
    let end = terminalEnd(node)
    return start < end ? start..<end : nil
  }

  /// 指定した順位の列を復元する。範囲外なら nil を返す。
  public func unrank(_ index: Int) -> [Key]? {
    guard ranges[0].contains(index) else { return nil }
    var path = [Key]()
    var v = 0
    while index >= terminalEnd(v) {
      let edges = branches[v]
      let i = edges.partitioningIndex { ranges[$0.child].upperBound > index }
      path.append(edges[i].key)
      v = edges[i].child
    }
    return path
  }

  /// 指定した列より小さい列の件数を返す。
  public func bisectLeft(_ path: some Sequence<Key>) -> Int {
    locate(path).start
  }

  /// 指定した列以下の列の件数を返す。
  public func bisectRight(_ path: some Sequence<Key>) -> Int {
    let (start, node) = locate(path)
    return node.map(terminalEnd) ?? start
  }

  /// 接頭辞が一致する順位範囲を返す。一致しなければ挿入位置の空範囲を返す。
  public func prefixRange(_ prefix: some Sequence<Key>) -> Range<Int> {
    let (start, node) = locate(prefix)
    return node.map { ranges[$0] } ?? (start..<start)
  }
}
