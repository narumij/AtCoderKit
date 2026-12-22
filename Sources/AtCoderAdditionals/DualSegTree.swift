/// The rules for applying and composing updates in a dual segment tree.
public protocol DualSegTreeOperator {

  /// The value stored at each index.
  associatedtype S

  /// An update that can be applied to a range.
  associatedtype F

  /// Returns the value of `x` after applying `f`.
  static func mapping(_ f: F, _ x: S) -> S

  /// Returns the update that applies `g` first and then `f`.
  ///
  /// Composition must be associative.
  static func composition(_ f: F, _ g: F) -> F

  /// The identity update, which leaves every value unchanged.
  static var id: F { get }
}

/// A segment tree for range updates and point queries.
///
/// Updates compose in the order you apply them, even when they do not
/// commute. Reading one element leaves the tree unchanged. The tree
/// stores no range products.
///
/// ```swift
/// enum Add: DualSegTreeOperator {
///   typealias S = Int
///   typealias F = Int
///   static var id: F { 0 }
///   static func mapping(_ f: F, _ x: S) -> S { x + f }
///   static func composition(_ f: F, _ g: F) -> F { f + g }
/// }
///
/// var tree = DualSegTree<Add>([1, 2, 3])
/// tree.apply(0, 2, 5)
/// let value = tree[1]  // 7
/// ```
public struct DualSegTree<O: DualSegTreeOperator> {

  /// The value stored at each index.
  public typealias S = O.S

  /// The type of an update.
  public typealias F = O.F

  /// The number of elements in the tree.
  public var count: Int { n }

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
    self.values = values
    lazy = [F](repeating: O.id, count: 2 * size)
  }

  /// Creates a tree with `count` copies of `initial`.
  ///
  /// - Precondition: `count >= 0`.
  /// - Complexity: O(count) time.
  public init(count: Int, initial: S) {
    self.init([S](repeating: initial, count: count))
  }

  // MARK: - Operations

  /// Replaces the value at index `p` with `x`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func set(_ p: Int, _ x: S) {
    precondition(0 <= p && p < n)
    let k = p + size
    for i in stride(from: log, through: 1, by: -1) { push(k >> i) }
    lazy[k] = O.id
    values[p] = x
  }

  /// Returns the current value at index `p`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n) time.
  @inlinable
  public func get(_ p: Int) -> S {
    precondition(0 <= p && p < n)
    var k = p + size
    var f = lazy[k]
    k >>= 1
    while k > 0 {
      f = O.composition(lazy[k], f)
      k >>= 1
    }
    return O.mapping(f, values[p])
  }

  /// Accesses the value at index `p`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n) time.
  @inlinable
  public subscript(p: Int) -> S {
    get { get(p) }
    set { set(p, newValue) }
  }

  /// Applies `f` to the element at index `p`.
  ///
  /// - Precondition: `0 <= p < count`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func apply(_ p: Int, _ f: F) {
    apply(p, p + 1, f)
  }

  /// Applies `f` to every element in `l..<r`.
  ///
  /// - Precondition: `0 <= l <= r <= count`.
  /// - Complexity: O(log n) time.
  @inlinable
  public mutating func apply(_ l: Int, _ r: Int, _ f: F) {
    precondition(0 <= l && l <= r && r <= n)
    if l == r { return }
    var l = l + size
    var r = r + size
    // (claude) 境界で切れるノードの祖先を上から押し下げ、これから載せるノードの祖先を恒等にする
    for i in stride(from: log, through: 1, by: -1) {
      if (l >> i) << i != l { push(l >> i) }
      if (r >> i) << i != r { push((r - 1) >> i) }
    }
    while l < r {
      if l & 1 == 1 {
        compose(l, f)
        l += 1
      }
      if r & 1 == 1 {
        r -= 1
        compose(r, f)
      }
      l >>= 1
      r >>= 1
    }
  }

  /// Returns all current values in index order.
  ///
  /// Propagates pending updates to the leaves before reading them.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public mutating func all() -> [S] {
    for k in 1..<size { push(k) }
    return (0..<n).map { O.mapping(lazy[size + $0], values[$0]) }
  }

  // MARK: - Internals

  @usableFromInline let n: Int
  @usableFromInline let size: Int
  @usableFromInline let log: Int
  @usableFromInline var values: [S]
  @usableFromInline var lazy: [F]

  @inlinable
  mutating func compose(_ k: Int, _ f: F) {
    lazy[k] = O.composition(f, lazy[k])
  }

  @inlinable
  mutating func push(_ k: Int) {
    compose(2 * k, lazy[k])
    compose(2 * k + 1, lazy[k])
    lazy[k] = O.id
  }
}
