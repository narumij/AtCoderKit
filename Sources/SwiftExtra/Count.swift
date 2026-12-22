extension Sequence where Element: Equatable {
  /// 要素と同じものの数を数えます
  @inlinable
  public func count(_ element: Element) -> Int {
    count(where: { $0 == element })
  }
}
