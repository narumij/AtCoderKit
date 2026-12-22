// (claude) 講座: 永続セグメント木 https://info.atcoder.jp/entry/algorithm_lectures/persistent_segment_tree
//
// (claude) 講座との対応（一点更新の版は PersistentSegTree.swift。ここは §4.3 と §4.4）
// (claude) - 木の形と版は PersistentSegTree と同じ。区間の中点で左右に割り、版は根へのポインタ（§4.1）。
// (claude) - ノードの値は ACL の遅延セグメント木と同じ約束で持つ。
// (claude)   value はそのノードの区間の積で、自分の lazy は反映済み。lazy は子にまだ伝えていない作用。
// (claude) - §4.3 区間更新: 講座の 3 手順（根から伝播、区間の O(log N) 個に作用、葉側から計算し直し）を
// (claude)   経路上のノードを複製しながら行う。
// (claude)   伝播は「子を複製し、複製先に遅延値を伝えて、ポインタを張り替える」。
// (claude)   講座の注意どおり、既存のノードへは伝播しない（ほかの版が壊れるため）。
// (claude) - §4.4 同一区間のコピー: 区間を覆う O(log N) 個のノードはコピー元のものをそのまま指す。
// (claude)   境界の経路上のノードだけを新しく作る。
// (claude)   コピー元とコピー先の両方を、上と同じく複製して伝播しながら降りる。
// (claude)   こうすると、指した部分木の値に祖先の遅延値が反映済みになる。
// (claude) - 区間積は講座では扱っていない。ここでは伝播もノードの複製もせず、
// (claude)   根から降りながら祖先の lazy を合成し、区間を覆うノードの値に作用させる。
// (claude)   そのため版を読むだけで済み、prod は mutating にならない。
//
// (claude) メモリ
// (claude) - ノードの置き方と解放は PersistentSegTree と同じ（|Bucket|Node|Node|... の塊、deinit で塊ごと解放）。
// (claude)   コピーでは版をまたいでノードを共有するが、どのノードも同じ木の塊にあるので扱いは変わらない。

import AtCoder

/// 区間作用と区間のコピーのたびに新しい版を作り、過去の版を残す遅延セグメント木。
///
/// 演算は ACL の `LazySegTreeOperator`。区間は半開区間 [l, r)。
/// 区間作用と区間コピーは、どちらも 1 回あたり O(log N) 個のノードを新しく作る。
public struct PersistentLazySegTree<O: LazySegTreeOperator>: ~Copyable {
  public typealias S = O.S
  public typealias F = O.F

  @usableFromInline typealias NodePtr = UnsafeMutablePointer<Node>
  @usableFromInline typealias BucketPtr = UnsafeMutablePointer<Bucket>

  /// 版。講座 §4.1 のとおり根と 1 対 1 に対応する。
  /// `initial`、`apply`、`copy` の戻り値だけが有効で、木が消えた後は使えない。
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
    /// 区間の積。自分の lazy は反映済み。
    @usableFromInline var value: S
    /// 子にまだ伝えていない作用。
    @usableFromInline var lazy: F

    @inlinable
    init(left: NodePtr?, right: NodePtr?, value: S, lazy: F) {
      self.left = left
      self.right = right
      self.value = value
      self.lazy = lazy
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

  /// version の区間 [l, r) の各要素に f を作用させた新しい版を返す。version は変わらない。
  ///
  /// 講座 §4.3。l == r なら version をそのまま返す。
  @inlinable
  public mutating func apply(_ version: Version, _ l: Int, _ r: Int, _ f: F) -> Version {
    precondition(0 <= l && l <= r && r <= count)
    guard l < r else { return version }
    return Version(root: apply(version.root!, 0, count, l, r, f))
  }

  /// destination の区間 [l, r) を source の同じ区間で置き換えた新しい版を返す。
  /// destination も source も変わらない。
  ///
  /// 講座 §4.4。l == r なら destination をそのまま返す。
  @inlinable
  public mutating func copy(_ destination: Version, from source: Version, _ l: Int, _ r: Int) -> Version {
    precondition(0 <= l && l <= r && r <= count)
    guard l < r else { return destination }
    return Version(root: copy(destination.root!, source.root!, 0, count, l, r))
  }

  /// version の区間 [l, r) の積。l == r なら単位元。
  @inlinable
  public func prod(_ version: Version, _ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l <= r && r <= count)
    guard l < r else { return O.e }
    return Self.prod(version.root!, 0, count, l, r, O.id)
  }

  /// version の p 番目。
  @inlinable
  public func get(_ version: Version, _ p: Int) -> S {
    prod(version, p, p + 1)
  }
}

// MARK: - 木の操作

extension PersistentLazySegTree {

  @inlinable
  mutating func build(_ elements: [S], _ l: Int, _ r: Int) -> NodePtr {
    if r - l == 1 { return makeNode(nil, nil, elements[l], O.id) }
    let m = (l + r) / 2
    let left = build(elements, l, m)
    let right = build(elements, m, r)
    return makeNode(left, right, O.op(left.pointee.value, right.pointee.value), O.id)
  }

  /// node を複製し、複製先に f を作用させる。node 自身は変えない。
  @inlinable
  mutating func cloneApplying(_ node: NodePtr, _ f: F) -> NodePtr {
    makeNode(
      node.pointee.left, node.pointee.right,
      O.mapping(f, node.pointee.value), O.composition(f, node.pointee.lazy))
  }

  /// 講座 §4.3 の伝播。node の子を複製し、複製先へ node の遅延値を伝えたものを返す。
  /// node とその子は変えない（既存のノードへは伝播しない）。
  @inlinable
  mutating func pushedChildren(_ node: NodePtr) -> (NodePtr, NodePtr) {
    let f = node.pointee.lazy
    return (cloneApplying(node.pointee.left!, f), cloneApplying(node.pointee.right!, f))
  }

  /// 講座 §4.3 の区間更新。区間の外は元のノードをそのまま指す。
  @inlinable
  mutating func apply(_ node: NodePtr, _ nl: Int, _ nr: Int, _ l: Int, _ r: Int, _ f: F) -> NodePtr {
    if r <= nl || nr <= l { return node }
    // (claude) 区間を表す O(log N) 個のノードに作用させる
    if l <= nl && nr <= r { return cloneApplying(node, f) }
    // (claude) 根から葉の方向へ伝播してから降りる
    let m = (nl + nr) / 2
    let (left, right) = pushedChildren(node)
    let newLeft = apply(left, nl, m, l, r, f)
    let newRight = apply(right, m, nr, l, r, f)
    // (claude) 葉から根の方向へ計算し直す
    return makeNode(newLeft, newRight, O.op(newLeft.pointee.value, newRight.pointee.value), O.id)
  }

  /// 講座 §4.4 の同一区間のコピー。区間を覆うノードはコピー元を、区間の外はコピー先を指す。
  @inlinable
  mutating func copy(
    _ destination: NodePtr, _ source: NodePtr, _ nl: Int, _ nr: Int, _ l: Int, _ r: Int
  ) -> NodePtr {
    if r <= nl || nr <= l { return destination }
    if l <= nl && nr <= r { return source }
    // (claude) 両方の木で伝播してから降りる。指す部分木に祖先の遅延値が反映される
    let m = (nl + nr) / 2
    let (dl, dr) = pushedChildren(destination)
    let (sl, sr) = pushedChildren(source)
    let newLeft = copy(dl, sl, nl, m, l, r)
    let newRight = copy(dr, sr, m, nr, l, r)
    return makeNode(newLeft, newRight, O.op(newLeft.pointee.value, newRight.pointee.value), O.id)
  }

  /// f は祖先の lazy を合成したもの。区間を覆うノードの値に作用させる。
  @inlinable
  static func prod(_ node: NodePtr, _ nl: Int, _ nr: Int, _ l: Int, _ r: Int, _ f: F) -> S {
    if l <= nl && nr <= r { return O.mapping(f, node.pointee.value) }
    let m = (nl + nr) / 2
    let g = O.composition(f, node.pointee.lazy)
    var result = O.e
    if l < m { result = prod(node.pointee.left!, nl, m, l, r, g) }
    if m < r { result = O.op(result, prod(node.pointee.right!, m, nr, l, r, g)) }
    return result
  }
}

// MARK: - 塊

extension PersistentLazySegTree {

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
  mutating func makeNode(_ left: NodePtr?, _ right: NodePtr?, _ value: S, _ lazy: F) -> NodePtr {
    if newest == nil || newest!.pointee.count == newest!.pointee.capacity {
      // (claude) 塊の大きさを全体のノード数に合わせて倍々に増やす
      reserve(Swift.max(16, nodeCount))
    }
    let b = newest!
    let p = Self.nodes(of: b) + b.pointee.count
    p.initialize(to: Node(left: left, right: right, value: value, lazy: lazy))
    b.pointee.count += 1
    _nodeCount += 1
    return p
  }
}
