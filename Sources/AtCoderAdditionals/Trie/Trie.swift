import Algorithms
import AlgorithmsExtra

public struct Trie<Key: Hashable> {
  public init() {}

  /// 語の終端として登録したノード番号。経路を作るだけでは追加されない。
  /// 空列は根の 0 で表す。終端を削除しても経路は残る。
  public var _terminals: Set<Int> = []

  public private(set) var _children: [[Key: Int]] = [[:]]

  /// 登録した異なる語の数を返す。
  public var count: Int { _terminals.count }

  /// 登録語が一つもないかを返す。
  public var isEmpty: Bool { _terminals.isEmpty }

  public subscript(_ parent: Int, _ key: Key) -> Int? {
    _children[parent][key]
  }

  public mutating func _advance(from parent: Int, by key: Key) -> Int {
    if let child = _children[parent][key] {
      return child
    }
    let child = _children.count
    _children[parent][key] = child
    _children.append([:])
    return child
  }
}

// MARK: - 登録語

extension Trie {
  /// 語を登録し、終端のノード番号を返す。同じ語を再登録しても終端は一つ。空列なら根を登録する。
  @discardableResult
  public mutating func insert(_ keys: some Sequence<Key>) -> Int {
    let end = _ensureNode(keys)
    _terminals.insert(end)
    return end
  }

  /// 入力と完全に一致する語が登録されているかを返す。
  public func contains(_ keys: some Sequence<Key>) -> Bool {
    node(keys).map(_terminals.contains) ?? false
  }

  /// 完全一致する語の登録を解除した場合に `true` を返す。
  ///
  /// 終端の印だけを取り除く（Lazy delete）。経路が残るため、削除後も同じノード番号を使える。
  /// 不要になったノードのメモリは解放されない。
  @discardableResult
  public mutating func remove(_ keys: some Sequence<Key>) -> Bool {
    guard let end = node(keys) else { return false }
    return _terminals.remove(end) != nil
  }

  /// すべての登録語と経路を削除し、根だけの初期状態に戻す。
  /// 根以外のノード番号は無効になる。
  public mutating func removeAll() {
    self = Self()
  }
}

// MARK: - 経路

extension Trie {
  /// 足りない辺を作り、終点だけを返す。空の列なら根（0）を返す。
  public mutating func _ensureNode(_ keys: some Sequence<Key>) -> Int {
    keys.reduce(0) { _advance(from: $0, by: $1) }
  }

  /// 最初の欠けた辺で nil を返す。終点の存在は語の登録を意味しない。
  public func node(_ keys: some Sequence<Key>) -> Int? {
    keys.maybeReduce(0) { self[$0, $1] }
  }

  /// 足りない辺を作り、根から終点までのノード番号を順に返す。語は登録しない。
  public mutating func insertPath(_ keys: some Sequence<Key>) -> [Int] {
    keys.reductions(0) { _advance(from: $0, by: $1) }
  }

  /// 根から辺をたどり、途中で辺が欠けたら nil を返す。語の終端かどうかは判定しない。
  public func path(_ keys: some Sequence<Key>) -> [Int]? {
    keys.maybeReductions(0) { self[$0, $1] }
  }
}

// MARK: - 接頭辞検索

extension Trie {
  /// 入力の接頭辞となる最長の登録語を返す。一致がなければ nil、空列だけが一致すれば [] を返す。
  public func longestPrefix(of input: some Sequence<Key>) -> [Key]? {
    var v = 0
    var word = [Key]()
    var length: Int? = _terminals.contains(0) ? 0 : nil
    for key in input {
      guard let child = self[v, key] else { break }
      v = child
      word.append(key)
      if _terminals.contains(v) { length = word.count }
    }
    guard let length else { return nil }
    word.removeLast(word.count - length)
    return word
  }

  /// prefix で始まる登録語を完全一致も含めて列挙する。順序は未指定。
  /// 接頭辞は呼び出し時に一度だけたどる。部分木は結果を取り出すたびに必要な分だけ探索する。
  /// 空の接頭辞なら全登録語が対象。削除後に残った経路も探索する。
  public func matches(withPrefix prefix: some Sequence<Key>) -> some Sequence<[Key]> {
    let match = prefix.maybeTransduce(0) { v, key in
      self[v, key].map { ($0, key) }
    }
    guard let match else { return AnySequence<[Key]>([]) }

    typealias Visit = (id: Int, depth: Int, key: Key?)
    let root = Visit(match.accumulator, match.outputs.count, nil)
    let nodes = (root.depth...).lazy.flatten(tree: root) { node, depth in
      _children[node.id].lazy.map { key, child in
        Visit(child, depth, key)
      }
    }

    // 兄弟へ移るときは親の長さまで戻し、通った辺のキーだけを足す。
    let words = nodes.lazy.transduce(match.outputs) {
      (prefix: consuming [Key], node: Visit) -> ([Key], [Key]?) in
      var word = consume prefix
      if let key = node.key {
        word.removeLast(word.count - node.depth)
        word.append(key)
      }
      return (word, _terminals.contains(node.id) ? word : nil)
    }
    return AnySequence(words.compacted())
  }
}

// MARK: - 部分木の集計

extension Trie {
  /// 各ノードを根とする部分木の集計値を、ノード番号で引ける配列で返す。
  /// 同じ終点の値は呼び出し側でまとめ、値のないノードには identity を使う。
  /// 子の順序は不定。combine は結合的かつ可換で、identity を単位元とすること。
  /// 辞書検索・値のコピー・演算が定数時間なら、V ノードで平均 O(V) 時間。
  public func subtreeTotals<Value>(
    _ endings: [Int: Value], identity: Value, combine: (Value, Value) -> Value
  ) -> [Value] {
    var totals = Array(repeating: identity, count: _children.count)
    for v in _children.indices.reversed() {
      totals[v] = _children[v].values.reduce(endings[v] ?? identity) {
        combine($0, totals[$1])
      }
    }
    return totals
  }
}

// MARK: - 辞書順の順位検索

extension Trie where Key: Comparable {
  /// 登録済みの列を辞書順で検索するため、現在の終端件数と枝の順序を保存する。
  /// 件数は _terminals を参照せず、引数の endings から取得する。
  /// 件数は非負で総数は Int に収まること。空列は根の件数に含める。
  /// V ノード、最大分岐数 D で平均 O(V log(D + 2)) 時間、O(V) 追加領域。
  public func sortedPaths(endings: [Int: Int]) -> TriePaths<Key> {
    let counts = subtreeTotals(endings, identity: 0, combine: +)
    return TriePaths(counts: counts) { v in
      _children[v].compactMap { key, child in
        counts[child] > 0 ? (key, child) : nil
      }.sorted { $0.0 < $1.0 }
    }
  }
}
