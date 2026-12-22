public extension Collection {
  /// Returns all pairs of distinct positions in their original order.
  func pairs() -> some Sequence<(Element, Element)> {
    indices.lazy.flatMap { i in
      self[self.index(after: i)...].lazy.map { (self[i], $0) }
    }
  }

  /// 異なる位置から2個選び、元の順序を保った組を列挙する。
  @available(*, deprecated, renamed: "pairs()")
  func 全ペア() -> some Sequence<(Element, Element)> {
    pairs()
  }
}
