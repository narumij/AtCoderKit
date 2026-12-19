import Algorithms

extension RangeReplaceableCollection where Self: RandomAccessCollection {

  /// 末尾を削るか、足りない分だけ element を追加する。
  @inlinable
  public mutating func resize(_ n: Int, _ element: Element) {
    precondition(n >= 0)
    let delta = n - count
    if delta < 0 {
      removeLast(-delta)
    } else if delta > 0 {
      append(contentsOf: repeatElement(element, count: delta))
    }
  }

  @inlinable
  public mutating func resize(_ n: Int) where Element: AdditiveArithmetic {
    resize(n, .zero)
  }
}

extension Sequence {

  /// 末尾に element を繰り返し、先頭 n 個を配列にする。
  @inlinable
  public func resized(_ n: Int, _ element: Element) -> [Element] {
    Array(chain(self, [element].cycled()).prefix(n))
  }

  @inlinable
  public func resized(_ n: Int) -> [Element] where Element: AdditiveArithmetic {
    resized(n, .zero)
  }
}
