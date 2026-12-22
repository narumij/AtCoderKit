/// A disjoint-set union that tracks integer potential differences.
///
/// Each element starts in its own set. Joining two sets establishes a
/// difference between their potentials. Differences along a path add up.
///
/// ```swift
/// var dsu = WeightedDSU(3)
/// dsu.merge(0, 1, 7)
/// dsu.merge(1, 2, -4)
/// let (connected, difference) = dsu.same(0, 2)  // (true, 3)
/// let reverse = dsu.same(2, 0)                  // (true, -3)
/// ```
///
/// All element indices must be in `0..<n`. Potential differences and
/// intermediate arithmetic results must fit in `Int`.
///
/// - Reference: [AtCoder submission 76866930](https://atcoder.jp/contests/abc328/submissions/76866930).
@frozen
public struct WeightedDSU: ~Copyable {

  @usableFromInline let parent_or_size_payload: UnsafeMutablePointer<Int>
  @usableFromInline let v_payload: UnsafeMutablePointer<Int>
  @usableFromInline let _n: Int

  deinit {
    parent_or_size_payload.deinitialize(count: _n)
    parent_or_size_payload.deallocate()
    v_payload.deinitialize(count: _n)
    v_payload.deallocate()
  }
}

extension WeightedDSU: @unchecked Sendable {}

// MARK: - Initializers

extension WeightedDSU {

  /// Creates an empty disjoint-set union.
  public init() {
    self.init(0)
  }

  /// Creates `n` singleton sets with elements numbered from zero.
  ///
  /// - Precondition: `n >= 0`.
  /// - Complexity: O(n) time.
  public init(_ n: Int) {
    _n = n
    parent_or_size_payload = .allocate(capacity: n)
    parent_or_size_payload.initialize(repeating: -1, count: n)
    v_payload = .allocate(capacity: n)
    v_payload.initialize(repeating: 0, count: n)
  }
}

// MARK: - Operations

extension WeightedDSU {

  /// Joins the sets containing `a` and `b` and returns the resulting leader.
  ///
  /// If the sets are distinct, the merge establishes
  /// `potential[b] - potential[a] == d`. If the elements already belong
  /// to the same set, the method ignores `d` without checking consistency.
  ///
  /// - Complexity: O(α(n)) amortized time.
  @discardableResult
  @inlinable
  public mutating func merge(_ a: Int, _ b: Int, _ d: Int) -> Int {
    assert(0 <= a && a < _n)
    assert(0 <= b && b < _n)
    var ((x, da), (y, db)) = (leader(a), leader(b))
    if x == y { return x }
    var d = d + (da - db)
    if -parent_or_size[x] < -parent_or_size[y] {
      swap(&x, &y)
      d *= -1
    }
    parent_or_size[x] = parent_or_size[x] + parent_or_size[y]
    parent_or_size[y] = x
    v[y] = d
    return x
  }

  /// Returns whether two elements belong to the same set and their potential difference.
  ///
  /// When the first value is `true`, the second is `potential[b] - potential[a]`.
  /// When it is `false`, the second value has no meaning.
  ///
  /// - Complexity: O(α(n)) amortized time.
  @inlinable
  public mutating func same(_ a: Int, _ b: Int) -> (Bool, Int) {
    assert(0 <= a && a < _n)
    assert(0 <= b && b < _n)
    let ((x, da), (y, db)) = (leader(a), leader(b))
    return (x == y, db - da)
  }

  /// Returns the leader of the set containing `a` and the potential of `a` relative to it.
  ///
  /// For a leader `r`, the result is `(r, potential[a] - potential[r])`.
  /// A subsequent merge can change the leader.
  ///
  /// - Complexity: O(α(n)) amortized time.
  @inlinable
  public mutating func leader(_ a: Int) -> (Int, Int) {
    assert(0 <= a && a < _n)
    return _leader(a)
  }

  /// Returns the number of elements in the set containing `a`.
  ///
  /// - Complexity: O(α(n)) amortized time.
  @inlinable
  public mutating func size(_ a: Int) -> Int {
    assert(0 <= a && a < _n)
    return -parent_or_size[leader(a).0]
  }

  /// Returns all sets, with the elements of each set in ascending order.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public mutating func groups() -> [[Int]] {
    var leader_buf = [Int](repeating: -1, count: _n)
    var group_size = [Int](repeating: 0, count: _n)
    for i in 0..<_n {
      leader_buf[i] = leader(i).0
      group_size[leader_buf[i]] += 1
    }
    var result: [[Int]] = [[Int]](repeating: [], count: _n)
    for i in 0..<_n {
      result[i].reserveCapacity(group_size[i])
    }
    for i in 0..<_n {
      result[leader_buf[i]].append(i)
    }
    result.removeAll { $0.isEmpty }
    return result
  }
}

// MARK: - Cloning

extension WeightedDSU {

  /// Returns a copy with independent storage.
  ///
  /// - Complexity: O(n) time.
  @inlinable
  public func clone() -> Self {
    return .init(other: self)
  }
}

// MARK: - Internals

extension WeightedDSU {

  @inlinable
  var parent_or_size: UnsafeMutableBufferPointer<Int> {
    .init(start: parent_or_size_payload, count: _n)
  }

  @inlinable
  var v: UnsafeMutableBufferPointer<Int> {
    .init(start: v_payload, count: _n)
  }

  @inlinable
  mutating func _leader(_ a: Int) -> (Int, Int) {
    assert(0 <= a && a < _n)
    if parent_or_size[a] < 0 { return (a, 0) }
    let (x, d) = leader(parent_or_size[a])
    parent_or_size[a] = x
    v[a] = v[a] + d
    return (parent_or_size[a], v[a])
  }

  @inlinable
  internal init(other: borrowing Self) {
    parent_or_size_payload = UnsafeMutablePointer<Int>.allocate(capacity: other._n)
    parent_or_size_payload.initialize(from: other.parent_or_size_payload, count: other._n)
    v_payload = UnsafeMutablePointer<Int>.allocate(capacity: other._n)
    v_payload.initialize(from: other.v_payload, count: other._n)
    _n = other._n
  }
}
