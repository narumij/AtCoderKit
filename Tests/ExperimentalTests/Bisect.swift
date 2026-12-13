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
