public extension Collection where Element: Equatable {
  /// Returns whether at most one insertion, deletion, or substitution suffices in linear time.
  ///
  ///     "abc".isWithinOneEdit(of: "ac")  // true
  func isWithinOneEdit<C: Collection>(of other: C) -> Bool where C.Element == Element {
    let difference = count - other.count
    guard abs(difference) <= 1 else { return false }

    var i = startIndex
    var j = other.startIndex
    var edited = false
    while i != endIndex && j != other.endIndex {
      if self[i] != other[j] {
        guard !edited else { return false }
        edited = true
        if difference >= 0 { formIndex(after: &i) }
        if difference <= 0 { other.formIndex(after: &j) }
      } else {
        formIndex(after: &i)
        other.formIndex(after: &j)
      }
    }
    return true
  }

  /// 挿入・削除・置換のいずれか1回以内で一致するかを返す。同じ列でも true。
  ///
  ///     "abc".編集距離1以下(to: "ac")  // true
  @available(*, deprecated, renamed: "isWithinOneEdit(of:)")
  func 編集距離1以下<C: Collection>(to other: C) -> Bool where C.Element == Element {
    isWithinOneEdit(of: other)
  }
}
