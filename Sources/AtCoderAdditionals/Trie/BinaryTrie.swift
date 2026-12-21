import Algorithms
import AlgorithmsExtra

/// 0 と 1 をキーとする Trie。子がない辺は -1 で表す。
public struct BinaryTrie {
  public init() {}

  /// 語の終端として登録したノード番号。経路を作るだけでは追加されない。
  /// 空列は根の 0 で表す。終端を削除しても経路は残る。
  public var _terminals: Set<Int> = []

  public private(set) var _children: [(zero: Int, one: Int)] = [(-1, -1)]

  /// 登録した異なる語の数を返す。
  public var count: Int { _terminals.count }

  /// 登録語が一つもないかを返す。
  public var isEmpty: Bool { _terminals.isEmpty }

  public subscript(_ parent: Int, _ bit: Int) -> Int? {
    precondition(bit == 0 || bit == 1)
    let child = bit == 0 ? _children[parent].zero : _children[parent].one
    return child == -1 ? nil : child
  }

  public mutating func _advance(from parent: Int, by bit: Int) -> Int {
    if let child = self[parent, bit] { return child }
    let child = _children.count
    if bit == 0 {
      _children[parent].zero = child
    } else {
      _children[parent].one = child
    }
    _children.append((-1, -1))
    return child
  }
}

// MARK: - 登録語

extension BinaryTrie {
  /// 語を登録し、終端のノード番号を返す。同じ語を再登録しても終端は一つ。空列なら根を登録する。
  @discardableResult
  public mutating func insert(_ bits: some Sequence<Int>) -> Int {
    let end = _ensureNode(bits)
    _terminals.insert(end)
    return end
  }

  /// 入力と完全に一致する語が登録されているかを返す。
  public func contains(_ bits: some Sequence<Int>) -> Bool {
    node(bits).map(_terminals.contains) ?? false
  }

  /// 完全一致する語の登録を解除した場合に `true` を返す。
  ///
  /// 終端の印だけを取り除く（Lazy delete）。経路が残るため、削除後も同じノード番号を使える。
  /// 不要になったノードのメモリは解放されない。
  @discardableResult
  public mutating func remove(_ bits: some Sequence<Int>) -> Bool {
    guard let end = node(bits) else { return false }
    return _terminals.remove(end) != nil
  }

  /// すべての登録語と経路を削除し、根だけの初期状態に戻す。
  /// 根以外のノード番号は無効になる。
  public mutating func removeAll() {
    self = Self()
  }
}

// MARK: - 経路

extension BinaryTrie {
  /// 足りない辺を作り、終点だけを返す。空の列なら根（0）を返す。
  public mutating func _ensureNode(_ bits: some Sequence<Int>) -> Int {
    bits.reduce(0) { _advance(from: $0, by: $1) }
  }

  /// 最初の欠けた辺で nil を返す。終点の存在は語の登録を意味しない。
  public func node(_ bits: some Sequence<Int>) -> Int? {
    bits.maybeReduce(0) { self[$0, $1] }
  }

  /// 足りない辺を作り、根から終点までのノード番号を順に返す。語は登録しない。
  public mutating func insertPath(_ bits: some Sequence<Int>) -> [Int] {
    bits.reductions(0) { _advance(from: $0, by: $1) }
  }

  /// 根から辺をたどり、途中で辺が欠けたら nil を返す。語の終端かどうかは判定しない。
  public func path(_ bits: some Sequence<Int>) -> [Int]? {
    bits.maybeReductions(0) { self[$0, $1] }
  }
}

// MARK: - 接頭辞検索

extension BinaryTrie {
  /// 入力の接頭辞となる最長の登録語を返す。一致がなければ nil、空列だけが一致すれば [] を返す。
  public func longestPrefix(of input: some Sequence<Int>) -> [Int]? {
    var v = 0
    var word = [Int]()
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

  /// prefix で始まる登録語を完全一致も含めて列挙する。0 を 1 より先にたどる辞書順で返す。
  /// 接頭辞は呼び出し時に一度だけたどる。部分木は結果を取り出すたびに必要な分だけ探索する。
  /// 空の接頭辞なら全登録語が対象。削除後に残った経路も探索する。
  public func matches(withPrefix prefix: some Sequence<Int>) -> some Sequence<[Int]> {
    let match = prefix.maybeTransduce(0) { v, key in
      self[v, key].map { ($0, key) }
    }
    guard let match else { return AnySequence<[Int]>([]) }

    typealias Visit = (id: Int, depth: Int, key: Int?)
    let root = Visit(match.accumulator, match.outputs.count, nil)
    let nodes = (root.depth...).lazy.flatten(tree: root) { node, depth in
      (0...1).lazy.compactMap { bit in
        self[node.id, bit].map { Visit($0, depth, bit) }
      }
    }

    // 兄弟へ移るときは親の長さまで戻し、通った辺のキーだけを足す。
    let words = nodes.lazy.transduce(match.outputs) {
      (prefix: consuming [Int], node: Visit) -> ([Int], [Int]?) in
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

extension BinaryTrie {
  /// 各部分木の値を、自身、0 の子、1 の子の順にまとめてノード番号順に返す。
  /// combine は結合的で、欠けた値に使う identity を単位元とすること。
  /// 辞書検索・値のコピー・演算が定数時間なら、V ノードで平均 O(V) 時間。
  public func subtreeTotals<Value>(
    _ endings: [Int: Value], identity: Value, combine: (Value, Value) -> Value
  ) -> [Value] {
    var totals = Array(repeating: identity, count: _children.count)
    for v in _children.indices.reversed() {
      var value = endings[v] ?? identity
      let (zero, one) = _children[v]
      if zero >= 0 { value = combine(value, totals[zero]) }
      if one >= 0 { value = combine(value, totals[one]) }
      totals[v] = value
    }
    return totals
  }
}

// MARK: - 辞書順の順位検索

extension BinaryTrie {
  /// 現在の終端件数で辞書順の順位を検索する。各分岐では 0 を先に調べる。
  /// 件数は _terminals を参照せず、引数の endings から取得する。
  /// 件数は非負で総数は Int に収まること。V ノードで構築は平均 O(V) 時間。
  public func sortedPaths(endings: [Int: Int]) -> TriePaths<Int> {
    let counts = subtreeTotals(endings, identity: 0, combine: +)
    return TriePaths(counts: counts) { v in
      (0...1).compactMap { bit in
        guard let child = self[v, bit], counts[child] > 0 else { return nil }
        return (bit, child)
      }
    }
  }
}
