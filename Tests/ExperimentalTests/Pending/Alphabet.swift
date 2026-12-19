// 保留：ABC296 B は a を 0、ABC294 B は A を 1 とする。今の API では後者で添字の補正が残る。
// CharacterUtil の advanced(by:) と distance(to:) を AtCoderKit から使えるようにする案と比べたい。

extension Character {
  /// Returns the zero-based position of an ASCII letter, ignoring case.
  var alphabetIndex: Int? {
    guard let byte = asciiValue else { return nil }
    switch byte {
    case 65...90: return Int(byte) - 65
    case 97...122: return Int(byte) - 97
    default: return nil
    }
  }

  /// 英字の位置を0始まりで返す。A と a はどちらも 0、英字以外は nil。
  @available(*, deprecated, renamed: "alphabetIndex")
  var 英字の添字: Int? { alphabetIndex }

  /// Creates an ASCII letter from a zero-based index in 0..<26.
  init?(alphabetIndex index: Int, uppercase: Bool) {
    guard (0..<26).contains(index) else { return nil }
    self.init(Unicode.Scalar(UInt8((uppercase ? 65 : 97) + index)))
  }

  /// 0始まりの位置から英字を作る。Character(英字の添字: 2, 大文字: true) は C。
  @available(*, deprecated, renamed: "init(alphabetIndex:uppercase:)")
  init?(英字の添字 index: Int, 大文字 uppercase: Bool) {
    self.init(alphabetIndex: index, uppercase: uppercase)
  }
}
