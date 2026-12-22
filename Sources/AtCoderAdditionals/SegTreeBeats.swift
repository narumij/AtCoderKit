/// The aggregation and update rules for a Segment Tree Beats operator.
public protocol SegTreeBeatsOperator {

  /// The summary of a range, including a single element.
  associatedtype S

  /// An update that can be applied to a range.
  associatedtype F

  /// Combines adjacent summaries in left-to-right order. This operation must be associative.
  static func op(_ a: S, _ b: S) -> S

  /// The summary of an empty range and the identity for `op`.
  static var e: S { get }

  /// Returns the updated summary, or `nil` if the update requires more detail.
  ///
  /// The result must be non-nil for every leaf. For the empty summary,
  /// `mapping(f, e)` must return `e`.
  static func mapping(_ f: F, _ x: S) -> S?

  /// Returns the update that applies `g` first and then `f`.
  ///
  /// Composition must be associative.
  static func composition(_ f: F, _ g: F) -> F

  /// The identity update, which leaves every value unchanged.
  static var id: F { get }
}

/// A segment tree that can split an update when a range summary is insufficient.
///
/// If `mapping` returns `nil`, the tree applies the update to both children
/// and recomputes the parent. A single update can visit every leaf.
/// Amortized bounds depend on how often the operator requires a split.
///
/// This example caps values at a given limit and tracks their sum.
/// The maximum tells us when a range can be skipped. Otherwise this
/// simple operator descends to individual elements.
///
/// ```swift
/// enum Cap: SegTreeBeatsOperator {
///   typealias S = (sum: Int, maximum: Int, count: Int)
///   typealias F = Int
///   static var e: S { (0, .min, 0) }
///   static var id: F { .max }
///   static func op(_ a: S, _ b: S) -> S {
///     (a.sum + b.sum, max(a.maximum, b.maximum), a.count + b.count)
///   }
///   static func composition(_ f: F, _ g: F) -> F { min(f, g) }
///   static func mapping(_ limit: F, _ x: S) -> S? {
///     if x.maximum <= limit { return x }
///     guard x.count == 1 else { return nil }
///     return (limit, limit, 1)
///   }
/// }
///
/// var tree = SegTreeBeats<Cap>([2, 8, 5].map { ($0, $0, 1) })
/// tree.apply(0, 2, 4)
/// let sum = tree.allProd.sum  // 11
/// ```
///
/// - Reference: hitonanode’s adaptation of ACL’s `lazy_segtree` for Segment Tree Beats.
public struct SegTreeBeats<O: SegTreeBeatsOperator> {

  /// The summary of a range, including a single element.
  public typealias S = O.S

  /// The type of an update.
  public typealias F = O.F

  /// The number of elements in the tree.
  public var count: Int { n }

  /// The product of all elements, or `O.e` for an empty tree.
  ///
  /// - Complexity: O(1) time.
  @inlinable
  public var allProd: S { d[1] }

  // MARK: - Initializers

  /// Creates a tree from the given values in index order.
  ///
  /// - Complexity: O(n) time for n elements.
  public init(_ values: [S]) {
    n = values.count
    var log = 0
    while (1 << log) < n { log += 1 }
    self.log = log
    size = 1 << log
    d = [S](repeating: O.e, count: 2 * size)
    lz = [F](repeating: O.id, count: size)
    for i in 0..<n { d[size + i] = values[i] }
    for k in stride(from: size - 1, through: 1, by: -1) { update(k) }
  }

  /// Creates a tree with `count` copies of `O.e`.
  ///
  /// - Precondition: `count >= 0`.
  /// - Complexity: O(count) time.
  public init(count: Int) {
    self.init([S](repeating: O.e, count: count))
  }

  // MARK: - Operations

  /// Replaces the value at index `p` with `x`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n + k) time, where k is the number of failed
  ///   mappings during this operation.
  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    d[k] = x
    for i in stride(from: 1, through: log, by: 1) { update(k >> i) }
  }

  /// Returns the current value at index `p`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n + k) time, where k is the number of failed
  ///   mappings during this operation.
  @inlinable
  public mutating func get(_ p: Int) -> S {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    return d[k]
  }

  /// Returns the left-to-right product over `l..<r`, or `O.e` for an empty range.
  ///
  /// - Precondition: `0 <= l <= r <= count`.
  /// - Complexity: O(log n + k) time, where k is the number of failed
  ///   mappings during this operation.
  @inlinable
  public mutating func prod(_ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return O.e }
    var l = l + size
    var r = r + size
    for i in stride(from: log, through: 1, by: -1) {
      if (l >> i) << i != l { push(l >> i) }
      if (r >> i) << i != r { push((r - 1) >> i) }
    }
    var sml = O.e
    var smr = O.e
    while l < r {
      if l & 1 == 1 {
        sml = O.op(sml, d[l])
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        smr = O.op(d[r], smr)
      }
      l >>= 1
      r >>= 1
    }
    return O.op(sml, smr)
  }

  /// Applies `f` to the element at index `p`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n + k) time, where k is the number of failed
  ///   mappings during this operation.
  @inlinable
  public mutating func apply(_ p: Int, _ f: F) {
    apply(p, p + 1, f)
  }

  /// Applies `f` to every element in `l..<r`.
  ///
  /// - Precondition: `0 <= l <= r <= count`.
  /// - Complexity: O(log n + k) time, where k is the number of failed
  ///   mappings during this operation.
  @inlinable
  public mutating func apply(_ l: Int, _ r: Int, _ f: F) {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return }
    let l0 = l + size
    let r0 = r + size
    for i in stride(from: log, through: 1, by: -1) {
      if (l0 >> i) << i != l0 { push(l0 >> i) }
      if (r0 >> i) << i != r0 { push((r0 - 1) >> i) }
    }
    var l = l0
    var r = r0
    while l < r {
      if l & 1 == 1 {
        allApply(l, f)
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        allApply(r, f)
      }
      l >>= 1
      r >>= 1
    }
    for i in stride(from: 1, through: log, by: 1) {
      if (l0 >> i) << i != l0 { update(l0 >> i) }
      if (r0 >> i) << i != r0 { update((r0 - 1) >> i) }
    }
  }

  // MARK: - Internals

  @usableFromInline let n: Int
  @usableFromInline let size: Int
  @usableFromInline let log: Int
  @usableFromInline var d: [S]
  @usableFromInline var lz: [F]

  @inlinable
  mutating func update(_ k: Int) {
    d[k] = O.op(d[2 * k], d[2 * k + 1])
  }

  @inlinable
  mutating func allApply(_ k: Int, _ f: F) {
    if let x = O.mapping(f, d[k]) {
      d[k] = x
      if k < size { lz[k] = O.composition(f, lz[k]) }
    } else {
      // (claude) 失敗: f を子へ押し下げ、子から作り直す（子でも失敗すれば再帰的に潜る）
      precondition(k < size, "SegTreeBeats: mapping が葉で失敗した")
      lz[k] = O.composition(f, lz[k])
      push(k)
      update(k)
    }
  }

  @inlinable
  mutating func push(_ k: Int) {
    allApply(2 * k, lz[k])
    allApply(2 * k + 1, lz[k])
    lz[k] = O.id
  }
}
