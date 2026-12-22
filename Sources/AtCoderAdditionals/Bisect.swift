import Algorithms

extension Collection where Element: Comparable {

  @inlinable
  @inline(__always)
  public func bisectLeft(_ x: Element) -> Index {
    partitioningIndex { !($0 < x) }
  }

  @inlinable
  @inline(__always)
  public func bisectRight(_ x: Element) -> Index {
    partitioningIndex { x < $0 }
  }
}

extension Collection {

  @inlinable
  @inline(__always)
  public func bisectLeft<T: Comparable>(_ x: T, key: (Element) -> T) -> Index {
    partitioningIndex { !(key($0) < x) }
  }

  @inlinable
  @inline(__always)
  public func bisectRight<T: Comparable>(_ x: T, key: (Element) -> T) -> Index {
    partitioningIndex { x < key($0) }
  }
}

extension RangeReplaceableCollection where Element: Comparable {

  /// 昇順を保ち、同じ値の先頭に挿入
  @inlinable
  @inline(__always)
  public mutating func insortLeft(_ x: Element) {
    insert(x, at: bisectLeft(x))
  }

  /// 昇順を保ち、同じ値の末尾に挿入
  @inlinable
  @inline(__always)
  public mutating func insortRight(_ x: Element) {
    insert(x, at: bisectRight(x))
  }
}

extension RangeReplaceableCollection {

  /// キーの昇順を保ち、同じキーの先頭に挿入
  @inlinable
  @inline(__always)
  public mutating func insortLeft<T: Comparable>(_ x: Element, key: (Element) -> T) {
    insert(x, at: bisectLeft(key(x), key: key))
  }

  /// キーの昇順を保ち、同じキーの末尾に挿入
  @inlinable
  @inline(__always)
  public mutating func insortRight<T: Comparable>(_ x: Element, key: (Element) -> T) {
    insert(x, at: bisectRight(key(x), key: key))
  }
}
