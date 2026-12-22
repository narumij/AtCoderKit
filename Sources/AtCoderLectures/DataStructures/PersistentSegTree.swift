// (claude) 講座: 永続セグメント木 https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree
//
// (claude) 講座との対応
// (claude) - §4.1 ポインタを利用したセグメント木: 各ノードは左右の子へのポインタを持ち、葉が A の要素を持つ。
// (claude)   内側のノードは子の積も持つ。木の形は講座では決めていないので、区間の中点で左右に割る。
// (claude) - 版と根は 1 対 1（§4.1）。Version は根へのポインタだけを持つ。
// (claude) - §4.2 要素の更新: 根から葉への経路上のノードを複製して書き換え、新しい根を新しい版にする。
// (claude)   経路外のノードは前の版と共有する。一回の更新で増えるノードは O(log N) 個。
// (claude) - §4.3 区間更新と §4.4 同一区間のコピーは遅延伝播が要るので、別の型 PersistentLazySegTree にある。
// (claude) - 【問題 4】の区間 k 番目（S_r と S_{l-1} の差を使う方法）は、テストの
// (claude)   test_rangeKthSmallestByTwoVersions で小さな列に対して確かめている。
//
// (claude) メモリ（講座はノードの確保方法を決めていない）
// (claude) - ノードの置き方は swift-ac-library の DynamicSegTree と同じ。
// (claude)   |Bucket|Node|Node|... の塊にノードを追記し、塊を増やしても既存のノードは動かない。
// (claude)   場所が変わらないので、子へのリンクも版の根もポインタで持てる。
// (claude) - ノードは版どうしで共有されるので個別には消さず、deinit で塊ごと解放する。

import AtCoder

/// 一点更新のたびに新しい版を作り、過去の版を残すセグメント木。
///
/// 演算は ACL の `SegTreeOperator`（結合的な op と単位元 e）。区間は半開区間 [l, r)。
/// 一点更新は根からの経路上の O(log N) 個だけを新しく作り、ほかのノードは前の版と共有する。
public struct PersistentSegTree<O: SegTreeOperator>: ~Copyable {
  public typealias S = O.S

  @usableFromInline typealias NodePtr = UnsafeMutablePointer<Node>
  @usableFromInline typealias BucketPtr = UnsafeMutablePointer<Bucket>

  /// 版。講座 §4.1 のとおり根と 1 対 1 に対応する。
  /// `initial` と `set` の戻り値だけが有効で、木が消えた後は使えない。
  public struct Version: Hashable {
    @usableFromInline let root: NodePtr?

    @inlinable
    init(root: NodePtr?) {
      self.root = root
    }
  }

  @usableFromInline
  struct Node: ~Copyable {
    @usableFromInline var left: NodePtr?
    @usableFromInline var right: NodePtr?
    @usableFromInline var value: S

    @inlinable
    init(left: NodePtr?, right: NodePtr?, value: S) {
      self.left = left
      self.right = right
      self.value = value
    }
  }

  /// 塊の先頭に置くヘッダ。直後（アライメント調整後）にノードが capacity 個並ぶ。
  @usableFromInline
  struct Bucket: ~Copyable {
    /// 一つ前に作った塊。
    @usableFromInline var next: BucketPtr?
    @usableFromInline let capacity: Int
    @usableFromInline var count: Int

    @inlinable
    init(next: BucketPtr?, capacity: Int, count: Int) {
      self.next = next
      self.capacity = capacity
      self.count = count
    }
  }

  /// 列の長さ。
  public let count: Int
  /// 作ったノードの総数。
  @inlinable public var nodeCount: Int { _nodeCount }
  @usableFromInline var _nodeCount: Int
  /// 元の列の版。
  @inlinable public var initial: Version { _initial }
  @usableFromInline var _initial: Version
  /// 最後に作った塊。古い塊へ next でたどれる。
  @usableFromInline var newest: BucketPtr?

  @inlinable
  public init(_ elements: [S]) {
    count = elements.count
    _nodeCount = 0
    newest = nil
    _initial = Version(root: nil)
    if count > 0 {
      reserve(2 * count - 1)
      _initial = Version(root: build(elements, 0, count))
    }
  }

  deinit {
    var bucket = newest
    while let b = bucket {
      bucket = b.pointee.next
      Self.nodes(of: b).deinitialize(count: b.pointee.count)
      b.deinitialize(count: 1)
      UnsafeMutableRawPointer(b).deallocate()
    }
  }

  /// version の p 番目を x にした新しい版を返す。version は変わらない。
  ///
  /// 講座 §4.2。根から葉への経路上のノードだけを複製する。
  @inlinable
  public mutating func set(_ version: Version, _ p: Int, _ x: S) -> Version {
    precondition(0 <= p && p < count)
    return Version(root: update(version.root!, 0, count, p, x))
  }

  /// version の p 番目。
  @inlinable
  public func get(_ version: Version, _ p: Int) -> S {
    precondition(0 <= p && p < count)
    var node = version.root!
    var (l, r) = (0, count)
    while r - l > 1 {
      let m = (l + r) / 2
      if p < m {
        node = node.pointee.left!
        r = m
      } else {
        node = node.pointee.right!
        l = m
      }
    }
    return node.pointee.value
  }

  /// version の区間 [l, r) の積。l == r なら単位元。
  @inlinable
  public func prod(_ version: Version, _ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l <= r && r <= count)
    guard l < r else { return O.e }
    return Self.prod(version.root!, 0, count, l, r)
  }
}

// MARK: - 木の操作

extension PersistentSegTree {

  @inlinable
  mutating func build(_ elements: [S], _ l: Int, _ r: Int) -> NodePtr {
    if r - l == 1 { return makeNode(nil, nil, elements[l]) }
    let m = (l + r) / 2
    let left = build(elements, l, m)
    let right = build(elements, m, r)
    return makeNode(left, right, O.op(left.pointee.value, right.pointee.value))
  }

  /// 講座 §4.2 の複製。経路上のノードは新しく作り、反対側の子は元のノードをそのまま指す。
  @inlinable
  mutating func update(_ node: NodePtr, _ l: Int, _ r: Int, _ p: Int, _ x: S) -> NodePtr {
    if r - l == 1 { return makeNode(nil, nil, x) }
    let m = (l + r) / 2
    var (left, right) = (node.pointee.left!, node.pointee.right!)
    if p < m { left = update(left, l, m, p, x) } else { right = update(right, m, r, p, x) }
    return makeNode(left, right, O.op(left.pointee.value, right.pointee.value))
  }

  @inlinable
  static func prod(_ node: NodePtr, _ nl: Int, _ nr: Int, _ l: Int, _ r: Int) -> S {
    if l <= nl && nr <= r { return node.pointee.value }
    let m = (nl + nr) / 2
    var result = O.e
    if l < m { result = prod(node.pointee.left!, nl, m, l, r) }
    if m < r { result = O.op(result, prod(node.pointee.right!, m, nr, l, r)) }
    return result
  }
}

// MARK: - 塊

extension PersistentSegTree {

  /// 塊の先頭から最初のノードまでのバイト数。
  @inlinable
  static var nodeOffset: Int {
    let a = MemoryLayout<Node>.alignment
    return (MemoryLayout<Bucket>.stride + a - 1) & ~(a - 1)
  }

  @inlinable
  static func nodes(of b: BucketPtr) -> NodePtr {
    UnsafeMutableRawPointer(b).advanced(by: nodeOffset).assumingMemoryBound(to: Node.self)
  }

  /// ノード capacity 個分の空きがある塊を新しく作る。
  @inlinable
  mutating func reserve(_ capacity: Int) {
    let bytes = Self.nodeOffset + MemoryLayout<Node>.stride * capacity
    let alignment = Swift.max(MemoryLayout<Bucket>.alignment, MemoryLayout<Node>.alignment)
    let raw = UnsafeMutableRawPointer.allocate(byteCount: bytes, alignment: alignment)
    let b = raw.bindMemory(to: Bucket.self, capacity: 1)
    b.initialize(to: Bucket(next: newest, capacity: capacity, count: 0))
    newest = b
  }

  @inlinable
  mutating func makeNode(_ left: NodePtr?, _ right: NodePtr?, _ value: S) -> NodePtr {
    if newest == nil || newest!.pointee.count == newest!.pointee.capacity {
      // (claude) 塊の大きさを全体のノード数に合わせて倍々に増やす
      reserve(Swift.max(16, nodeCount))
    }
    let b = newest!
    let p = Self.nodes(of: b) + b.pointee.count
    p.initialize(to: Node(left: left, right: right, value: value))
    b.pointee.count += 1
    _nodeCount += 1
    return p
  }
}
