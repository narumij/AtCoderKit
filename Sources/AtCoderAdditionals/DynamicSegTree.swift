import AtCoder

/// A sparse segment tree for point updates and range products.
///
/// Each node stores one index, its value, and the aggregate of its subtree.
/// With the size-only initializer, untouched indices contribute the identity
/// and use no nodes. Reading a value or a range never creates nodes.
///
/// Products combine elements in increasing index order. Time bounds assume
/// constant-time operator calls and use n for the number of indices.
///
/// - Reference: [seg_lib](https://docs.rs/seg_lib/latest/src/seg_lib/dynamic.rs.html) (MIT OR Apache-2.0).
@frozen
public struct DynamicSegTree<_S_op_e_>: ~Copyable
where _S_op_e_: SegTreeOperator {

  /// The operator that defines how to combine values.
  public typealias O = _S_op_e_
  /// The type of a stored value or range product.
  public typealias S = O.S

  @usableFromInline let lo: Int
  @usableFromInline let hi: Int

  @usableFromInline var root: NodePtr?
  @usableFromInline var head: BucketPtr?
  @usableFromInline var tail: BucketPtr?
  @usableFromInline var count: Int
  @usableFromInline let stack: UnsafeMutablePointer<NodePtr>

  deinit {
    var b = head
    while let h = b {
      b = h.pointee.next
      Self.destroyBucket(h)
    }
    stack.deallocate()
  }
}

extension DynamicSegTree: @unchecked Sendable {}

extension DynamicSegTree {

  /// The valid element indices, including positions without a node.
  @inlinable
  public var indices: Range<Int> { lo..<hi }

  /// The number of nodes in the tree.
  ///
  /// Setting an existing index to the identity leaves its node in place.
  @inlinable
  public var nodeCount: Int { count }
}

// MARK: - Initializers shared with SegTree

extension DynamicSegTree {

  /// Creates an empty tree.
  @inlinable
  public init() {
    self.init(0)
  }

  /// Creates a tree of `n` identity elements without allocating any nodes.
  ///
  /// - Precondition: `n >= 0`.
  /// - Complexity: O(1) time.
  @inlinable
  public init(_ n: Int) {
    assert(n >= 0)
    self.init(indices: 0..<n)
  }

  /// Creates a zero-based tree from the elements of `v`.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public init(_ v: [S]) {
    self.init(_count: v.count)
    v.withUnsafeBufferPointer { v in
      initialize { v[$0] }
    }
  }

  /// Creates a zero-based tree from `v` in iteration order.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public init<C>(_ v: C) where C: Collection, C.Element == S {
    self.init(_count: v.count)
    // (claude) f は添字の昇順に1回ずつ呼ばれるので、コピーせず先頭から順に読む
    var it = v.makeIterator()
    initialize { _ in it.next()! }
  }

  /// Creates a zero-based tree whose values are the elements of `range`.
  ///
  /// - Precondition: `range` is a `Range` or `ClosedRange`.
  /// - Complexity: O(n) time.
  @inlinable
  public init<R>(_ range: __owned R)
  where R: RangeExpression, R: Collection, R.Element == S, S: Comparable {
    assert(range is Range<S> || range is ClosedRange<S>)
    self.init(_count: range.count)
    var it = range.makeIterator()
    initialize { _ in it.next()! }
  }

  /// Creates a tree by calling `f` once for each of `N` elements.
  ///
  /// - Precondition: `N >= 0`.
  /// - Complexity: O(N) time plus the cost of the calls to `f`.
  @inlinable
  public init(_ N: Int, _ f: () -> S) {
    self.init(_count: N)
    initialize { _ in f() }
  }

  /// Creates a tree with value `f(i)` at each index `i`.
  ///
  /// Calls `f` once per index in `0..<N`, in ascending order.
  ///
  /// - Precondition: `N >= 0`.
  /// - Complexity: O(N) time plus the cost of the calls to `f`.
  @inlinable
  public init(_ N: Int, _ f: (Int) -> S) {
    self.init(_count: N)
    initialize(f)
  }
}

// MARK: - Operations shared with SegTree

extension DynamicSegTree {

  /// Replaces the value at index `p` with `x`.
  ///
  /// - Precondition: `p` is in `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    assert(lo <= p && p < hi)
    guard var ptr = root else {
      root = makeNode(index: p, element: x)
      return
    }
    var i = p
    var x = x
    var depth = 0
    var (nl, nr) = (lo, hi)
    while true {
      stack[depth] = ptr
      depth &+= 1
      if ptr.pointee.index == i {
        ptr.pointee.element = x
        break
      }
      let mid = nl &+ (nr &- nl) >> 1
      if i < mid {
        if i > ptr.pointee.index {
          swap(&i, &ptr.pointee.index)
          swap(&x, &ptr.pointee.element)
        }
        if let c = ptr.pointee.left {
          ptr = c
          nr = mid
        } else {
          let n = makeNode(index: i, element: x)
          ptr.pointee.left = n
          break
        }
      } else {
        if i < ptr.pointee.index {
          swap(&i, &ptr.pointee.index)
          swap(&x, &ptr.pointee.element)
        }
        if let c = ptr.pointee.right {
          ptr = c
          nl = mid
        } else {
          let n = makeNode(index: i, element: x)
          ptr.pointee.right = n
          break
        }
      }
    }
    while depth > 0 {
      depth &-= 1
      update(stack[depth])
    }
  }

  /// Returns the value at index `p`.
  ///
  /// - Precondition: `p` is in `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public func get(_ p: Int) -> S {
    assert(lo <= p && p < hi)
    var ptr = root
    var (nl, nr) = (lo, hi)
    while let n = ptr {
      if n.pointee.index == p { return n.pointee.element }
      let mid = nl &+ (nr &- nl) >> 1
      if p < mid {
        ptr = n.pointee.left
        nr = mid
      } else {
        ptr = n.pointee.right
        nl = mid
      }
    }
    return e()
  }

  /// Returns the product over `l..<r`, or the identity if the range is empty.
  ///
  /// - Precondition: `l..<r` lies within `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public func prod(_ l: Int, _ r: Int) -> S {
    assert(lo <= l && l <= r && r <= hi)
    guard l < r, var ptr = root else { return e() }
    var pre = e()
    var suf = e()
    var (nl, nr) = (lo, hi)
    while true {
      if l <= nl && nr <= r {
        return op(op(pre, ptr.pointee.combined), suf)
      }
      let index = ptr.pointee.index
      let inside = l <= index && index < r
      let mid = nl &+ (nr &- nl) >> 1
      let next: NodePtr?
      if r <= mid {
        if inside { suf = op(ptr.pointee.element, suf) }
        next = ptr.pointee.left
        nr = mid
      } else if mid <= l {
        if inside { pre = op(pre, ptr.pointee.element) }
        next = ptr.pointee.right
        nl = mid
      } else {
        break
      }
      guard let n = next else { return op(pre, suf) }
      ptr = n
    }
    let mid = nl &+ (nr &- nl) >> 1
    let index = ptr.pointee.index
    var acc = pre
    if let c = ptr.pointee.left { acc = op(acc, _prodFrom(c, nl, mid, l)) }
    if l <= index && index < r { acc = op(acc, ptr.pointee.element) }
    if let c = ptr.pointee.right { acc = op(acc, _prodUntil(c, mid, nr, r)) }
    return op(acc, suf)
  }

  /// Returns the product of all elements, or the identity if the tree is empty.
  ///
  /// - Complexity: O(1) time.
  @inlinable
  public func all_prod() -> S {
    root?.pointee.combined ?? e()
  }

  /// Returns the largest `r` for which `f(prod(l, r))` is true.
  ///
  /// - Precondition: `l` is a valid index or the upper bound of `indices`.
  ///   `f` must accept the identity, be deterministic, and remain false
  ///   once it fails as the range extends to the right.
  /// - Complexity: O(log n) time for a constant-time predicate.
  @inlinable
  public func max_right(_ l: Int, _ f: (S) -> Bool) -> Int {
    assert(lo <= l && l <= hi)
    assert(f(e()))
    var acc = e()
    var depth = 0
    var ptr = root
    var (nl, nr) = (lo, hi)
    // (claude) l を含む経路を降りる。後回しにする（自分の要素と右部分木）ノードは stack に積む
    while let n = ptr {
      if l <= nl {
        if let p = _maxRightIn(n, &acc, f) { return p }
        break
      }
      let mid = nl &+ (nr &- nl) >> 1
      if l < mid {
        stack[depth] = n
        depth &+= 1
        ptr = n.pointee.left
        nr = mid
      } else {
        if n.pointee.index >= l {
          let v = op(acc, n.pointee.element)
          if !f(v) { return n.pointee.index }
          acc = v
        }
        ptr = n.pointee.right
        nl = mid
      }
    }
    while depth > 0 {
      depth &-= 1
      let n = stack[depth]
      if n.pointee.index >= l {
        let v = op(acc, n.pointee.element)
        if !f(v) { return n.pointee.index }
        acc = v
      }
      if let c = n.pointee.right, let p = _maxRightIn(c, &acc, f) { return p }
    }
    return hi
  }

  /// Returns the smallest `l` for which `f(prod(l, r))` is true.
  ///
  /// - Precondition: `r` is a valid index or the upper bound of `indices`.
  ///   `f` must accept the identity, be deterministic, and remain false
  ///   once it fails as the range extends to the left.
  /// - Complexity: O(log n) time for a constant-time predicate.
  @inlinable
  public func min_left(_ r: Int, _ f: (S) -> Bool) -> Int {
    assert(lo <= r && r <= hi)
    assert(f(e()))
    var acc = e()
    var depth = 0
    var ptr = root
    var (nl, nr) = (lo, hi)
    // (claude) r の手前を通る経路を降りる。後回しにする（自分の要素と左部分木）ノードは stack に積む
    while let n = ptr {
      if nr <= r {
        if let p = _minLeftIn(n, &acc, f) { return p }
        break
      }
      let mid = nl &+ (nr &- nl) >> 1
      if mid < r {
        stack[depth] = n
        depth &+= 1
        ptr = n.pointee.right
        nl = mid
      } else {
        if n.pointee.index < r {
          let v = op(n.pointee.element, acc)
          if !f(v) { return n.pointee.index &+ 1 }
          acc = v
        }
        ptr = n.pointee.left
        nr = mid
      }
    }
    while depth > 0 {
      depth &-= 1
      let n = stack[depth]
      if n.pointee.index < r {
        let v = op(n.pointee.element, acc)
        if !f(v) { return n.pointee.index &+ 1 }
        acc = v
      }
      if let c = n.pointee.left, let p = _minLeftIn(c, &acc, f) { return p }
    }
    return lo
  }
}

// MARK: - Cloning

extension DynamicSegTree {

  /// Returns a copy with independent node storage.
  ///
  /// - Complexity: O(nodeCount) time.
  @inlinable
  public func clone() -> Self {
    return .init(other: self)
  }
}

// MARK: - Internals

extension DynamicSegTree {

  @usableFromInline typealias NodePtr = UnsafeMutablePointer<Node>
  @usableFromInline typealias BucketPtr = UnsafeMutablePointer<Bucket>

  @frozen
  @usableFromInline
  struct Node: ~Copyable {
    @usableFromInline var left: NodePtr?
    @usableFromInline var right: NodePtr?
    @usableFromInline var index: Int
    @usableFromInline var element: S
    @usableFromInline var combined: S

    @inlinable
    init(index: Int, element: S) {
      self.left = nil
      self.right = nil
      self.index = index
      self.element = element
      self.combined = element
    }
  }

  // (codex) The bucket header, followed by aligned storage for `capacity` nodes.
  @frozen
  @usableFromInline
  struct Bucket: ~Copyable {
    @usableFromInline var next: BucketPtr?
    @usableFromInline let capacity: Int
    @usableFromInline var count: Int

    @inlinable
    init(capacity: Int) {
      self.next = nil
      self.capacity = capacity
      self.count = 0
    }
  }

  @usableFromInline static var stackCapacity: Int { 66 }
}

// MARK: - Buckets

extension DynamicSegTree {

  @inlinable
  static var nodeOffset: Int {
    let a = MemoryLayout<Node>.alignment
    return (MemoryLayout<Bucket>.stride &+ a &- 1) & ~(a &- 1)
  }

  @inlinable
  static func nodes(of b: BucketPtr) -> NodePtr {
    UnsafeMutableRawPointer(b).advanced(by: nodeOffset).assumingMemoryBound(to: Node.self)
  }

  @inlinable
  static func createBucket(capacity: Int) -> BucketPtr {
    let bytes = nodeOffset &+ MemoryLayout<Node>.stride &* capacity
    let alignment = Swift.max(MemoryLayout<Bucket>.alignment, MemoryLayout<Node>.alignment)
    let raw = UnsafeMutableRawPointer.allocate(byteCount: bytes, alignment: alignment)
    let b = raw.bindMemory(to: Bucket.self, capacity: 1)
    b.initialize(to: Bucket(capacity: capacity))
    return b
  }

  @inlinable
  static func destroyBucket(_ b: BucketPtr) {
    nodes(of: b).deinitialize(count: b.pointee.count)
    b.deinitialize(count: 1)
    UnsafeMutableRawPointer(b).deallocate()
  }

  // (codex) Initializes the next node in `b`, which must have spare capacity.
  @inlinable
  static func place(_ b: BucketPtr, index: Int, element: S) -> NodePtr {
    let p = nodes(of: b) + b.pointee.count
    p.initialize(to: Node(index: index, element: element))
    b.pointee.count &+= 1
    return p
  }

  @inlinable
  mutating func makeNode(index: Int, element: S) -> NodePtr {
    if tail == nil || tail!.pointee.count == tail!.pointee.capacity {
      let b = Self.createBucket(capacity: Swift.max(16, count))
      if let t = tail { t.pointee.next = b } else { head = b }
      tail = b
    }
    count &+= 1
    return Self.place(tail!, index: index, element: element)
  }
}

extension DynamicSegTree {

  @inlinable @inline(__always)
  func op(_ l: S, _ r: S) -> S { O.op(l, r) }

  @inlinable @inline(__always)
  func e() -> S { O.e }
}

extension DynamicSegTree {

  @inlinable
  internal init(indices: Range<Int>, reservingCapacity reserve: Int = 0) {
    lo = indices.lowerBound
    hi = indices.upperBound
    assert(hi.subtractingReportingOverflow(lo).overflow == false)
    root = nil
    count = 0
    // (claude) Swift 6.1 は init 内で mutating メソッドを呼べないため static 関数のみ使う
    let b: BucketPtr? = reserve > 0 ? Self.createBucket(capacity: reserve) : nil
    head = b
    tail = b
    stack = .allocate(capacity: Self.stackCapacity)
  }

  @inlinable
  func _maxRightIn(_ t: NodePtr, _ acc: inout S, _ f: (S) -> Bool) -> Int? {
    let whole = op(acc, t.pointee.combined)
    if f(whole) {
      acc = whole
      return nil
    }
    var ptr = t
    while true {
      if let c = ptr.pointee.left {
        let v = op(acc, c.pointee.combined)
        if !f(v) {
          ptr = c
          continue
        }
        acc = v
      }
      let v = op(acc, ptr.pointee.element)
      if !f(v) { return ptr.pointee.index }
      acc = v
      ptr = ptr.pointee.right!
    }
  }

  @inlinable
  func _minLeftIn(_ t: NodePtr, _ acc: inout S, _ f: (S) -> Bool) -> Int? {
    let whole = op(t.pointee.combined, acc)
    if f(whole) {
      acc = whole
      return nil
    }
    var ptr = t
    while true {
      if let c = ptr.pointee.right {
        let v = op(c.pointee.combined, acc)
        if !f(v) {
          ptr = c
          continue
        }
        acc = v
      }
      let v = op(ptr.pointee.element, acc)
      if !f(v) { return ptr.pointee.index &+ 1 }
      acc = v
      ptr = ptr.pointee.left!
    }
  }

  @inlinable
  func _prodFrom(_ ptr: NodePtr?, _ nl: Int, _ nr: Int, _ l: Int) -> S {
    var a = e()
    var b = e()
    var ptr = ptr
    var (nl, nr) = (nl, nr)
    while let n = ptr {
      if l <= nl {
        a = op(a, n.pointee.combined)
        break
      }
      let mid = nl &+ (nr &- nl) >> 1
      let take = n.pointee.index >= l
      if l < mid {
        if let r = n.pointee.right { b = op(r.pointee.combined, b) }
        if take { b = op(n.pointee.element, b) }
        ptr = n.pointee.left
        nr = mid
      } else {
        if take { a = op(a, n.pointee.element) }
        ptr = n.pointee.right
        nl = mid
      }
    }
    return op(a, b)
  }

  @inlinable
  func _prodUntil(_ ptr: NodePtr?, _ nl: Int, _ nr: Int, _ r: Int) -> S {
    var a = e()
    var b = e()
    var ptr = ptr
    var (nl, nr) = (nl, nr)
    while let n = ptr {
      if nr <= r {
        b = op(n.pointee.combined, b)
        break
      }
      let mid = nl &+ (nr &- nl) >> 1
      let take = n.pointee.index < r
      if mid < r {
        if let l = n.pointee.left { a = op(a, l.pointee.combined) }
        if take { a = op(a, n.pointee.element) }
        ptr = n.pointee.right
        nl = mid
      } else {
        if take { b = op(n.pointee.element, b) }
        ptr = n.pointee.left
        nr = mid
      }
    }
    return op(a, b)
  }

  @inlinable
  func update(_ ptr: NodePtr) {
    var c = ptr.pointee.element
    if let l = ptr.pointee.left { c = op(l.pointee.combined, c) }
    if let r = ptr.pointee.right { c = op(c, r.pointee.combined) }
    ptr.pointee.combined = c
  }

  @inlinable
  internal init(_count count: Int) {
    assert(count >= 0)
    self.init(indices: 0..<count, reservingCapacity: count)
  }

  @inlinable
  mutating func initialize(_ f: (Int) -> S) {
    if lo == hi { return }
    root = _build(lo, hi, lo, hi, f)
  }

  // (codex) In-order construction calls `f` once per index in ascending order.
  @inlinable
  mutating func _build(_ nl: Int, _ nr: Int, _ cl: Int, _ cr: Int, _ f: (Int) -> S) -> NodePtr? {
    if cl >= cr { return nil }
    let mid = nl &+ (nr &- nl) >> 1
    let index = cr > mid ? Swift.max(cl, mid) : cr &- 1
    let left = _build(nl, mid, cl, Swift.min(cr, mid, index), f)
    let ptr = makeNode(index: index, element: f(index))
    ptr.pointee.left = left
    ptr.pointee.right = _build(mid, nr, Swift.max(cl, mid, index &+ 1), cr, f)
    update(ptr)
    return ptr
  }
}

extension DynamicSegTree {

  @inlinable
  static func copyTree(_ src: NodePtr, into b: BucketPtr) -> NodePtr {
    let dst = place(b, index: src.pointee.index, element: src.pointee.element)
    dst.pointee.combined = src.pointee.combined
    if let l = src.pointee.left { dst.pointee.left = copyTree(l, into: b) }
    if let r = src.pointee.right { dst.pointee.right = copyTree(r, into: b) }
    return dst
  }

  @inlinable
  internal init(other: borrowing Self) {
    lo = other.lo
    hi = other.hi
    count = other.count
    stack = .allocate(capacity: Self.stackCapacity)
    if let r = other.root {
      let b = Self.createBucket(capacity: other.count)
      root = Self.copyTree(r, into: b)
      head = b
      tail = b
    } else {
      root = nil
      head = nil
      tail = nil
    }
  }
}
