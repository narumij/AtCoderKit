import Algorithms

extension Collection where Element: Comparable {

  /// Returns the lower bound of `x` in a collection sorted by value.
  ///
  /// The result is an index in this collection. A slice retains the indices
  /// of the original collection.
  ///
  ///     let values = [0, 1, 3, 3, 5][1...]
  ///     print(values.bisectLeft(3))  // 2
  ///     print(values.bisectLeft(4))  // 4
  ///
  /// - Precondition: The elements are in nondecreasing order.
  /// - Parameter x: The value to search for.
  /// - Returns: The index of the first element that is
  ///   greater than or equal to `x`, or `endIndex` if no such element exists.
  /// - Complexity: O(log n) time for random-access collections and O(n) time
  ///   otherwise, assuming constant-time comparisons. With assertions enabled,
  ///   checking the sort order takes O(n) additional time.
  @inlinable
  @inline(__always)
  public func bisectLeft(_ x: Element) -> Index {
    assert(adjacentPairs().allSatisfy { $0 <= $1 }, "Expected elements in nondecreasing order")
    return partitioningIndex { !($0 < x) }
  }

  /// Returns the upper bound of `x` in a collection sorted by value.
  ///
  /// The range from the lower bound up to the upper bound contains all
  /// elements equivalent to `x`.
  ///
  ///     let values = [1, 3, 3, 5]
  ///     let lo = values.bisectLeft(3)
  ///     let hi = values.bisectRight(3)
  ///     print(hi - lo)  // 2
  ///
  /// - Precondition: The elements are in nondecreasing order.
  /// - Parameter x: The value to search for.
  /// - Returns: The index of the first element that is
  ///   greater than `x`, or `endIndex` if no such element exists.
  /// - Complexity: O(log n) time for random-access collections and O(n) time
  ///   otherwise, assuming constant-time comparisons. With assertions enabled,
  ///   checking the sort order takes O(n) additional time.
  @inlinable
  @inline(__always)
  public func bisectRight(_ x: Element) -> Index {
    assert(adjacentPairs().allSatisfy { $0 <= $1 }, "Expected elements in nondecreasing order")
    return partitioningIndex { x < $0 }
  }
}

extension Collection {

  /// Returns the lower bound of `x` in a collection sorted by key.
  ///
  /// Pass the search key directly. The closure applies only to elements
  /// of the collection.
  ///
  ///     let words = ["a", "to", "be", "sun"]
  ///     let i = words.bisectLeft(2, key: \.count)
  ///     print(words[i])  // to
  ///
  /// - Precondition: The keys are in nondecreasing order.
  /// - Parameters:
  ///   - x: The key to search for.
  ///   - key: A closure that returns the comparison key for an element.
  /// - Returns: The index of the first element whose key is
  ///   greater than or equal to `x`, or `endIndex` if no such element exists.
  /// - Complexity: O(log n) time for random-access collections and O(n) time
  ///   otherwise, assuming constant-time key extraction and comparison.
  @inlinable
  @inline(__always)
  public func bisectLeft<T: Comparable>(_ x: T, key: (Element) -> T) -> Index {
    partitioningIndex { !(key($0) < x) }
  }

  /// Returns the upper bound of `x` in a collection sorted by key.
  ///
  /// Pass the search key directly. The closure applies only to elements
  /// of the collection.
  ///
  ///     let words = ["a", "to", "be", "sun"]
  ///     let i = words.bisectRight(2, key: \.count)
  ///     print(words[i])  // sun
  ///
  /// - Precondition: The keys are in nondecreasing order.
  /// - Parameters:
  ///   - x: The key to search for.
  ///   - key: A closure that returns the comparison key for an element.
  /// - Returns: The index of the first element whose key is
  ///   greater than `x`, or `endIndex` if no such element exists.
  /// - Complexity: O(log n) time for random-access collections and O(n) time
  ///   otherwise, assuming constant-time key extraction and comparison.
  @inlinable
  @inline(__always)
  public func bisectRight<T: Comparable>(_ x: T, key: (Element) -> T) -> Index {
    partitioningIndex { x < key($0) }
  }
}

extension RangeReplaceableCollection where Element: Comparable {

  /// Inserts `x` before all elements with an equivalent value.
  ///
  /// The insertion index is the lower bound of `x`. If the value is absent,
  /// both insertion methods use the same position.
  ///
  ///     var values = [1, 3, 5]
  ///     values.insortLeft(2)
  ///     print(values)  // [1, 2, 3, 5]
  ///
  /// - Precondition: The elements are in nondecreasing order.
  /// - Parameter x: The element to insert.
  /// - Complexity: Finding the insertion index takes O(log n) time for
  ///   random-access collections and O(n) time otherwise, assuming
  ///   constant-time comparisons. Insertion takes
  ///   O(n) time in the worst case for an array.
  @inlinable
  @inline(__always)
  public mutating func insortLeft(_ x: Element) {
    insert(x, at: bisectLeft(x))
  }

  /// Inserts `x` after all elements with an equivalent value.
  ///
  /// The insertion index is the upper bound of `x`. If the value is absent,
  /// both insertion methods use the same position.
  ///
  ///     var values = [1, 3, 5]
  ///     values.insortRight(2)
  ///     print(values)  // [1, 2, 3, 5]
  ///
  /// - Precondition: The elements are in nondecreasing order.
  /// - Parameter x: The element to insert.
  /// - Complexity: Finding the insertion index takes O(log n) time for
  ///   random-access collections and O(n) time otherwise, assuming
  ///   constant-time comparisons. Insertion takes
  ///   O(n) time in the worst case for an array.
  @inlinable
  @inline(__always)
  public mutating func insortRight(_ x: Element) {
    insert(x, at: bisectRight(x))
  }
}

extension RangeReplaceableCollection {

  /// Inserts `x` before all elements with the same key.
  ///
  /// The insertion index is the lower bound of `key(x)`. The closure computes the
  /// key for both the new element and existing elements.
  ///
  ///     var words = ["a", "to", "be", "sun"]
  ///     words.insortLeft("it", key: \.count)
  ///     print(words)
  ///     // ["a", "it", "to", "be", "sun"]
  ///
  /// - Precondition: The keys are in nondecreasing order.
  /// - Parameters:
  ///   - x: The element to insert.
  ///   - key: A closure that returns the comparison key for an element.
  /// - Complexity: Finding the insertion index takes O(log n) time for
  ///   random-access collections and O(n) time otherwise, assuming
  ///   constant-time key extraction and comparison. Insertion takes
  ///   O(n) time in the worst case for an array.
  @inlinable
  @inline(__always)
  public mutating func insortLeft<T: Comparable>(_ x: Element, key: (Element) -> T) {
    insert(x, at: bisectLeft(key(x), key: key))
  }

  /// Inserts `x` after all elements with the same key.
  ///
  /// The insertion index is the upper bound of `key(x)`. The closure computes the
  /// key for both the new element and existing elements.
  ///
  ///     var words = ["a", "to", "be", "sun"]
  ///     words.insortRight("it", key: \.count)
  ///     print(words)
  ///     // ["a", "to", "be", "it", "sun"]
  ///
  /// - Precondition: The keys are in nondecreasing order.
  /// - Parameters:
  ///   - x: The element to insert.
  ///   - key: A closure that returns the comparison key for an element.
  /// - Complexity: Finding the insertion index takes O(log n) time for
  ///   random-access collections and O(n) time otherwise, assuming
  ///   constant-time key extraction and comparison. Insertion takes
  ///   O(n) time in the worst case for an array.
  @inlinable
  @inline(__always)
  public mutating func insortRight<T: Comparable>(_ x: Element, key: (Element) -> T) {
    insert(x, at: bisectRight(key(x), key: key))
  }
}
