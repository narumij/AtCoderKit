import Algorithms
import AlgorithmsExtra

public struct Trie<Key: Hashable> {
  public init() {}

  public private(set) var children: [[Key: Int]] = [[:]]

  public subscript(_ parent: Int, _ key: Key) -> Int? {
    children[parent][key]
  }

  public mutating func advance(from parent: Int, by key: Key) -> Int {
    if let child = children[parent][key] {
      return child
    }
    let child = children.count
    children[parent][key] = child
    children.append([:])
    return child
  }
}

extension Trie {
  /// 足りない辺を作り、終点だけを返す。空の列なら根（0）を返す。
  public mutating func ensureNode(_ keys: some Sequence<Key>) -> Int {
    keys.reduce(0) { advance(from: $0, by: $1) }
  }

  /// 最初の欠けた辺で nil を返す。終点の存在は語の登録を意味しない。
  public func node(_ keys: some Sequence<Key>) -> Int? {
    keys.maybeReduce(0) { self[$0, $1] }
  }

  /// 足りない辺を作り、根から終点までのノード番号を順に返す。
  public mutating func insertPath(_ keys: some Sequence<Key>) -> [Int] {
    keys.reductions(0) { advance(from: $0, by: $1) }
  }

  /// 根から辺をたどり、途中で辺が欠けたら nil を返す。語の終端かどうかは判定しない。
  public func path(_ keys: some Sequence<Key>) -> [Int]? {
    keys.maybeReductions(0) { self[$0, $1] }
  }
}

extension Trie {
  /// 各ノードを根とする部分木の集計値を、ノード番号で引ける配列で返す。
  /// 同じ終点の値は呼び出し側でまとめ、値のないノードには identity を使う。
  /// 子の順序は不定。combine は結合的かつ可換で、identity を単位元とすること。
  /// 辞書検索・値のコピー・演算が定数時間なら、V ノードで平均 O(V) 時間。
  public func subtreeTotals<Value>(
    _ endings: [Int: Value], identity: Value, combine: (Value, Value) -> Value
  ) -> [Value] {
    var totals = Array(repeating: identity, count: children.count)
    for v in children.indices.reversed() {
      totals[v] = children[v].values.reduce(endings[v] ?? identity) {
        combine($0, totals[$1])
      }
    }
    return totals
  }
}

extension Trie where Key: Comparable {
  /// 登録済みの列を辞書順で検索するため、現在の終端件数と枝の順序を保存する。
  /// 件数は非負で総数は Int に収まること。空列は根の件数に含める。
  /// V ノード、最大分岐数 D で平均 O(V log(D + 2)) 時間、O(V) 追加領域。
  public func sortedPaths(endings: [Int: Int]) -> SortedRankedPaths<Int, Key> {
    let counts = subtreeTotals(endings, identity: 0, combine: +)
    let branches = children.map { edges in
      // この順位表で終端に届く枝だけを辞書順に並べる。
      edges.compactMap { key, child in
        counts[child] > 0 ? (key, child, counts[child]) : nil
      }.sorted { $0.0 < $1.0 }
    }
    return SortedRankedPaths(
      root: 0, endings: { endings[$0] ?? 0 }, branches: { branches[$0] })
  }
}
