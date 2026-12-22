import AtCoder

/// A sparse segment tree that defers range updates.
///
/// Each node represents an interval. Updates to a whole interval can stay
/// at its root until a later operation needs its children. Even a query can
/// create nodes when it propagates pending updates.
///
/// If your aggregate includes the interval length, use a generator such as
/// `{ (0, 1) }` for (sum, length) leaves. The size-only initializer uses
/// the identity, which has length zero in this example.
///
/// Products combine elements in increasing index order. Time bounds assume
/// constant-time operator calls and use n for the number of indices.
///
/// - Reference: [seg_lib](https://docs.rs/seg_lib/latest/src/seg_lib/dynamic_lazy.rs.html) (MIT OR Apache-2.0).
@frozen
public struct DynamicLazySegTree<_S_op_e_F_mapping_composition_id_>: ~Copyable
where _S_op_e_F_mapping_composition_id_: LazySegTreeOperator {

  /// The operator that defines how to combine values and apply updates.
  public typealias O = _S_op_e_F_mapping_composition_id_
  /// The type of a stored value or range product.
  public typealias S = O.S
  /// The type of an update applied to a value or range.
  public typealias F = O.F

  @usableFromInline let lo: Int
  @usableFromInline let hi: Int
  // (codex) The initial aggregate for an untouched interval of a given length, or nil to use the identity.
  @usableFromInline let fill: ((Int) -> S)?

  @usableFromInline var root: NodePtr?
  @usableFromInline var head: BucketPtr?
  @usableFromInline var tail: BucketPtr?
  @usableFromInline var count: Int
  @usableFromInline let stack: UnsafeMutablePointer<NodePtr>
  // (codex) Bounds of subtrees deferred during a boundary search.
  @usableFromInline let stackL: UnsafeMutablePointer<Int>
  @usableFromInline let stackR: UnsafeMutablePointer<Int>

  deinit {
    var b = head
    while let h = b {
      b = h.pointee.next
      Self.destroyBucket(h)
    }
    stack.deallocate()
    stackL.deallocate()
    stackR.deallocate()
  }
}

extension DynamicLazySegTree: @unchecked Sendable {}

extension DynamicLazySegTree {

  /// The valid element indices, including positions without a node.
  @inlinable
  public var indices: Range<Int> { lo..<hi }

  /// The number of nodes in the tree.
  ///
  /// Queries can increase this count by creating child nodes.
  @inlinable
  public var nodeCount: Int { count }
}

// MARK: - Initializers shared with LazySegTree

extension DynamicLazySegTree {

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
    self.init(indices: 0..<n, fill: nil)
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

// MARK: - Operations shared with LazySegTree

extension DynamicLazySegTree {

  /// Replaces the value at index `p` with `x`.
  ///
  /// - Precondition: `p` is in `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    updatePoint(p) { $0 = x }
  }

  /// Returns the value at index `p`.
  ///
  /// - Precondition: `p` is in `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func get(_ p: Int) -> S {
    assert(lo <= p && p < hi)
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    while nr &- nl > 1 {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if p < mid {
        ptr = lc
        nr = mid
      } else {
        ptr = rc
        nl = mid
      }
    }
    return ptr.pointee.value
  }

  /// Returns the product over `l..<r`, or the identity if the range is empty.
  ///
  /// - Precondition: `l..<r` lies within `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func prod(_ l: Int, _ r: Int) -> S {
    assert(lo <= l && l <= r && r <= hi)
    if l == r { return e() }
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    // (claude) 区間が片側に収まる間は1本で降り、分かれたところで左右の境界をそれぞれ降りる
    while true {
      if l <= nl && nr <= r { return ptr.pointee.value }
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if r <= mid {
        ptr = lc
        nr = mid
      } else if mid <= l {
        ptr = rc
        nl = mid
      } else {
        return op(_prodFrom(lc, nl, mid, l), _prodUntil(rc, mid, nr, r))
      }
    }
  }

  /// Returns the product of all elements, or the identity if the tree is empty.
  ///
  /// - Complexity: O(1) time.
  @inlinable
  public func all_prod() -> S {
    if let root { return root.pointee.value }
    return lo < hi ? filled(hi &- lo) : e()
  }

  /// Applies `f` to the value at index `p`.
  ///
  /// - Precondition: `p` is in `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func apply(_ p: Int, _ f: F) {
    updatePoint(p) { $0 = O.mapping(f, $0) }
  }

  /// Applies `f` to every element in `l..<r`.
  ///
  /// - Precondition: `l..<r` lies within `indices`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func apply(_ l: Int, _ r: Int, _ f: F) {
    assert(lo <= l && l <= r && r <= hi)
    if l == r { return }
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    var depth = 0
    // (claude) 通った部分的なノードはすべて stack に積み、最後に深い方から集約し直す
    while true {
      if l <= nl && nr <= r {
        allApply(ptr, f)
        break
      }
      let (lc, rc) = push(ptr, nl, nr)
      stack[depth] = ptr
      depth &+= 1
      let mid = nl &+ (nr &- nl) >> 1
      if r <= mid {
        ptr = lc
        nr = mid
        continue
      }
      if mid <= l {
        ptr = rc
        nl = mid
        continue
      }
      // (claude) 左の境界: [l, mid)
      var p = lc
      var (a, b) = (nl, mid)
      while true {
        if l <= a {
          allApply(p, f)
          break
        }
        let (pl, pr) = push(p, a, b)
        stack[depth] = p
        depth &+= 1
        let m = a &+ (b &- a) >> 1
        if l < m {
          allApply(pr, f)
          p = pl
          b = m
        } else {
          p = pr
          a = m
        }
      }
      // (claude) 右の境界: [mid, r)
      p = rc
      (a, b) = (mid, nr)
      while true {
        if b <= r {
          allApply(p, f)
          break
        }
        let (pl, pr) = push(p, a, b)
        stack[depth] = p
        depth &+= 1
        let m = a &+ (b &- a) >> 1
        if m < r {
          allApply(pl, f)
          p = pr
          a = m
        } else {
          p = pl
          b = m
        }
      }
      break
    }
    updateStack(depth)
  }

  /// Returns the largest `r` for which `g(prod(l, r))` is true.
  ///
  /// - Precondition: `l` is a valid index or the upper bound of `indices`.
  ///   `g` must accept the identity, be deterministic, and remain false
  ///   once it fails as the range extends to the right.
  /// - Complexity: O(log n) time for a constant-time predicate.
  @inlinable
  public mutating func max_right(_ l: Int, _ g: (S) -> Bool) -> Int {
    assert(lo <= l && l <= hi)
    assert(g(e()))
    if l == hi { return hi }
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    var depth = 0
    // (claude) l から始まる部分木まで降りる。右の兄弟は後回しにして積む
    while l > nl {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if l < mid {
        stack[depth] = rc
        stackL[depth] = mid
        stackR[depth] = nr
        depth &+= 1
        ptr = lc
        nr = mid
      } else {
        ptr = rc
        nl = mid
      }
    }
    var acc = e()
    if let p = _maxRightIn(ptr, nl, nr, &acc, g) { return p }
    while depth > 0 {
      depth &-= 1
      if let p = _maxRightIn(stack[depth], stackL[depth], stackR[depth], &acc, g) { return p }
    }
    return hi
  }

  /// Returns the smallest `l` for which `g(prod(l, r))` is true.
  ///
  /// - Precondition: `r` is a valid index or the upper bound of `indices`.
  ///   `g` must accept the identity, be deterministic, and remain false
  ///   once it fails as the range extends to the left.
  /// - Complexity: O(log n) time for a constant-time predicate.
  @inlinable
  public mutating func min_left(_ r: Int, _ g: (S) -> Bool) -> Int {
    assert(lo <= r && r <= hi)
    assert(g(e()))
    if r == lo { return lo }
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    var depth = 0
    // (claude) r で終わる部分木まで降りる。左の兄弟は後回しにして積む
    while r < nr {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if mid < r {
        stack[depth] = lc
        stackL[depth] = nl
        stackR[depth] = mid
        depth &+= 1
        ptr = rc
        nl = mid
      } else {
        ptr = lc
        nr = mid
      }
    }
    var acc = e()
    if let p = _minLeftIn(ptr, nl, nr, &acc, g) { return p }
    while depth > 0 {
      depth &-= 1
      if let p = _minLeftIn(stack[depth], stackL[depth], stackR[depth], &acc, g) { return p }
    }
    return lo
  }
}

// MARK: - Cloning

extension DynamicLazySegTree {

  /// Returns a copy with independent node storage.
  ///
  /// - Complexity: O(nodeCount) time.
  @inlinable
  public func clone() -> Self {
    return .init(other: self)
  }
}

// MARK: - Internals

extension DynamicLazySegTree {

  @usableFromInline typealias NodePtr = UnsafeMutablePointer<Node>
  @usableFromInline typealias BucketPtr = UnsafeMutablePointer<Bucket>

  @frozen
  @usableFromInline
  struct Node: ~Copyable {
    @usableFromInline var left: NodePtr?
    @usableFromInline var right: NodePtr?
    @usableFromInline var value: S
    @usableFromInline var lazy: F

    @inlinable
    init(value: S) {
      self.left = nil
      self.right = nil
      self.value = value
      self.lazy = O.id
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

  // (codex) Space for the shared path and both boundary paths of a range update.
  @usableFromInline static var stackCapacity: Int { 130 }
}

// MARK: - Buckets

extension DynamicLazySegTree {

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
  static func place(_ b: BucketPtr, value: S) -> NodePtr {
    let p = nodes(of: b) + b.pointee.count
    p.initialize(to: Node(value: value))
    b.pointee.count &+= 1
    return p
  }

  @inlinable
  mutating func makeNode(value: S) -> NodePtr {
    if tail == nil || tail!.pointee.count == tail!.pointee.capacity {
      let b = Self.createBucket(capacity: Swift.max(16, count))
      if let t = tail { t.pointee.next = b } else { head = b }
      tail = b
    }
    count &+= 1
    return Self.place(tail!, value: value)
  }
}

extension DynamicLazySegTree {

  @inlinable @inline(__always)
  func op(_ l: S, _ r: S) -> S { O.op(l, r) }

  @inlinable @inline(__always)
  func e() -> S { O.e }

  @inlinable @inline(__always)
  func mapping(_ f: F, _ x: S) -> S { O.mapping(f, x) }

  @inlinable @inline(__always)
  func composition(_ f: F, _ g: F) -> F { O.composition(f, g) }

  @inlinable @inline(__always)
  func id() -> F { O.id }

  @inlinable @inline(__always)
  func filled(_ k: Int) -> S { fill?(k) ?? O.e }
}

extension DynamicLazySegTree {

  // (codex) For range addition with (sum, length) values, use `fill: { (0, $0) }` for a zero-filled array.
  @inlinable
  internal init(indices: Range<Int>, fill: ((Int) -> S)?, reservingCapacity reserve: Int = 0) {
    lo = indices.lowerBound
    hi = indices.upperBound
    self.fill = fill
    root = nil
    count = 0
    // (claude) Swift 6.1 は init 内で mutating メソッドを呼べないため static 関数のみ使う
    if reserve > 0 {
      let b = Self.createBucket(capacity: reserve)
      head = b
      tail = b
    } else {
      head = nil
      tail = nil
    }
    stack = .allocate(capacity: Self.stackCapacity)
    stackL = .allocate(capacity: Self.stackCapacity)
    stackR = .allocate(capacity: Self.stackCapacity)
  }

  @inlinable
  mutating func updatePoint(_ p: Int, _ change: (inout S) -> Void) {
    assert(lo <= p && p < hi)
    var ptr = rootNode()
    var (nl, nr) = (lo, hi)
    var depth = 0
    while nr &- nl > 1 {
      let (lc, rc) = push(ptr, nl, nr)
      stack[depth] = ptr
      depth &+= 1
      let mid = nl &+ (nr &- nl) >> 1
      if p < mid {
        ptr = lc
        nr = mid
      } else {
        ptr = rc
        nl = mid
      }
    }
    change(&ptr.pointee.value)
    updateStack(depth)
  }

  @inlinable
  mutating func rootNode() -> NodePtr {
    if let root { return root }
    let p = makeNode(value: filled(hi &- lo))
    root = p
    return p
  }

  @inlinable
  func allApply(_ p: NodePtr, _ f: F) {
    p.pointee.value = mapping(f, p.pointee.value)
    p.pointee.lazy = composition(f, p.pointee.lazy)
  }

  // (codex) Creates missing children and propagates pending updates to both children of a nonleaf node.
  @inlinable
  mutating func push(_ p: NodePtr, _ nl: Int, _ nr: Int) -> (NodePtr, NodePtr) {
    let mid = nl &+ (nr &- nl) >> 1
    let lc: NodePtr
    if let c = p.pointee.left {
      lc = c
    } else {
      lc = makeNode(value: filled(mid &- nl))
      p.pointee.left = lc
    }
    let rc: NodePtr
    if let c = p.pointee.right {
      rc = c
    } else {
      rc = makeNode(value: filled(nr &- mid))
      p.pointee.right = rc
    }
    let f = p.pointee.lazy
    allApply(lc, f)
    allApply(rc, f)
    p.pointee.lazy = id()
    return (lc, rc)
  }

  @inlinable
  func update(_ p: NodePtr) {
    guard let l = p.pointee.left, let r = p.pointee.right else { return }
    p.pointee.value = op(l.pointee.value, r.pointee.value)
  }

  @inlinable
  func updateStack(_ depth: Int) {
    var depth = depth
    while depth > 0 {
      depth &-= 1
      update(stack[depth])
    }
  }

  @inlinable
  mutating func _prodFrom(_ p: NodePtr, _ nl: Int, _ nr: Int, _ l: Int) -> S {
    var b = e()
    var ptr = p
    var (nl, nr) = (nl, nr)
    while l > nl {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if l < mid {
        b = op(rc.pointee.value, b)
        ptr = lc
        nr = mid
      } else {
        ptr = rc
        nl = mid
      }
    }
    return op(ptr.pointee.value, b)
  }

  @inlinable
  mutating func _prodUntil(_ p: NodePtr, _ nl: Int, _ nr: Int, _ r: Int) -> S {
    var a = e()
    var ptr = p
    var (nl, nr) = (nl, nr)
    while r < nr {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      if mid < r {
        a = op(a, lc.pointee.value)
        ptr = rc
        nl = mid
      } else {
        ptr = lc
        nr = mid
      }
    }
    return op(a, ptr.pointee.value)
  }

  @inlinable
  mutating func _maxRightIn(
    _ t: NodePtr, _ nl: Int, _ nr: Int, _ acc: inout S, _ g: (S) -> Bool
  ) -> Int? {
    let whole = op(acc, t.pointee.value)
    if g(whole) {
      acc = whole
      return nil
    }
    var ptr = t
    var (nl, nr) = (nl, nr)
    while nr &- nl > 1 {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      let v = op(acc, lc.pointee.value)
      if g(v) {
        acc = v
        ptr = rc
        nl = mid
      } else {
        ptr = lc
        nr = mid
      }
    }
    return nl
  }

  @inlinable
  mutating func _minLeftIn(
    _ t: NodePtr, _ nl: Int, _ nr: Int, _ acc: inout S, _ g: (S) -> Bool
  ) -> Int? {
    let whole = op(t.pointee.value, acc)
    if g(whole) {
      acc = whole
      return nil
    }
    var ptr = t
    var (nl, nr) = (nl, nr)
    while nr &- nl > 1 {
      let (lc, rc) = push(ptr, nl, nr)
      let mid = nl &+ (nr &- nl) >> 1
      let v = op(rc.pointee.value, acc)
      if g(v) {
        acc = v
        ptr = lc
        nr = mid
      } else {
        ptr = rc
        nl = mid
      }
    }
    return nr
  }

  @inlinable
  internal init(_count count: Int) {
    assert(count >= 0)
    // (claude) 完全に作ると 2n - 1 ノード
    self.init(indices: 0..<count, fill: nil, reservingCapacity: Swift.max(0, 2 &* count &- 1))
  }

  // (codex) Calls `f` once per index in ascending order.
  @inlinable
  mutating func initialize(_ f: (Int) -> S) {
    if lo == hi { return }
    root = _build(lo, hi, f)
  }

  @inlinable
  mutating func _build(_ nl: Int, _ nr: Int, _ f: (Int) -> S) -> NodePtr {
    if nr &- nl == 1 { return makeNode(value: f(nl)) }
    let mid = nl &+ (nr &- nl) >> 1
    let l = _build(nl, mid, f)
    let r = _build(mid, nr, f)
    let p = makeNode(value: op(l.pointee.value, r.pointee.value))
    p.pointee.left = l
    p.pointee.right = r
    return p
  }
}

extension DynamicLazySegTree {

  @inlinable
  static func copyTree(_ src: NodePtr, into b: BucketPtr) -> NodePtr {
    let dst = place(b, value: src.pointee.value)
    dst.pointee.lazy = src.pointee.lazy
    if let l = src.pointee.left { dst.pointee.left = copyTree(l, into: b) }
    if let r = src.pointee.right { dst.pointee.right = copyTree(r, into: b) }
    return dst
  }

  @inlinable
  internal init(other: borrowing Self) {
    lo = other.lo
    hi = other.hi
    fill = other.fill
    count = other.count
    stack = .allocate(capacity: Self.stackCapacity)
    stackL = .allocate(capacity: Self.stackCapacity)
    stackR = .allocate(capacity: Self.stackCapacity)
    if let r = other.root {
      let b = Self.createBucket(capacity: Swift.max(16, other.count))
      head = b
      tail = b
      root = Self.copyTree(r, into: b)
    } else {
      head = nil
      tail = nil
      root = nil
    }
  }
}
