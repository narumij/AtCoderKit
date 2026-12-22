public extension Array where Element == Int {
  /// Stores the digits of a nonnegative integer, most significant first, in any radix of at least 2.
  init<T: BinaryInteger>(_ value: T, radix: Int, minimumWidth: Int = 0) {
    precondition(value >= 0 && radix >= 2 && minimumWidth >= 0)
    self = []
    if let base = T(exactly: radix) {
      var remaining = value
      repeat {
        let (q, r) = remaining.quotientAndRemainder(dividingBy: base)
        append(Int(r))
        remaining = q
      } while remaining != 0
    } else {
      append(Int(value))
    }
    while count < minimumWidth { append(0) }
    reverse()
  }

  /// 非負整数の各桁の値を上位から並べた配列
  ///
  /// 基数 b は 2 以上とし、各桁には 0 から b − 1 までの整数を使う。右端から順に 1、b、b²、… の位を表す。
  /// 26 = 1 × 16 + 10 なので、十六進表記の各桁の値は 1 と 10 になる。
  ///
  /// ```swift
  /// [Int](26, radix: 16)  // [1, 10]
  /// ```
  @available(*, deprecated, renamed: "init(_:radix:minimumWidth:)")
  init<T: BinaryInteger>(_ value: T, 基数 radix: Int, 最小桁数 minimumWidth: Int = 0) {
    self.init(value, radix: radix, minimumWidth: minimumWidth)
  }
}

public extension String {
  /// Formats a nonnegative integer in radix 2...36, padding with leading zeros.
  init<T: BinaryInteger>(_ value: T, radix: Int, minimumWidth: Int) {
    precondition(value >= 0 && minimumWidth >= 0)
    let digits = String(value, radix: radix)
    self = String(repeating: "0", count: Swift.max(0, minimumWidth - digits.utf8.count)) + digits
  }

  /// 非負整数の基数変換と先頭の 0 埋め
  ///
  /// 二進数の 101 と 00000101 はどちらも 1 × 4 + 1 × 1 = 5 を表す。
  /// 基数は 2 から 36 までとし、最小桁数に満たない場合だけ左端に 0 を補う。
  ///
  /// ```swift
  /// String(5, radix: 2, minimumWidth: 8)  // "00000101"
  /// ```
  @available(*, deprecated, renamed: "init(_:radix:minimumWidth:)")
  init<T: BinaryInteger>(_ value: T, 基数 radix: Int, 最小桁数 minimumWidth: Int) {
    self.init(value, radix: radix, minimumWidth: minimumWidth)
  }
}

public extension Array where Element == Character {
  /// Stores the characters of a nonnegative integer in radix 2...36.
  init<T: BinaryInteger>(_ value: T, radix: Int, minimumWidth: Int = 0) {
    self.init(String(value, radix: radix, minimumWidth: minimumWidth))
  }

  /// 非負整数の各桁を表す文字の配列
  ///
  /// 基数は 2 から 36 までとし、10 以上の数字には a、b、… を用いる。
  /// 十六進数の 1a は 1 × 16 + 10 = 26 を表す。
  ///
  /// ```swift
  /// [Character](26, radix: 16)  // ["1", "a"]
  /// ```
  @available(*, deprecated, renamed: "init(_:radix:minimumWidth:)")
  init<T: BinaryInteger>(_ value: T, 基数 radix: Int, 最小桁数 minimumWidth: Int = 0) {
    self.init(value, radix: radix, minimumWidth: minimumWidth)
  }
}

public extension Array where Element == UInt8 {
  /// Stores the ASCII bytes of a nonnegative integer in radix 2...36.
  init<T: BinaryInteger>(_ value: T, radix: Int, minimumWidth: Int = 0) {
    self.init(String(value, radix: radix, minimumWidth: minimumWidth).utf8)
  }

  /// 非負整数の各桁を表す ASCII コードの配列
  ///
  /// 基数は 2 から 36 までとする。十六進数の 1a の各桁の値は 1 と 10 である。
  /// 文字「1」と「a」に割り当てられた ASCII コードは、それぞれ 49 と 97 である。
  ///
  /// ```swift
  /// [UInt8](26, radix: 16)  // [49, 97]
  /// ```
  @available(*, deprecated, renamed: "init(_:radix:minimumWidth:)")
  init<T: BinaryInteger>(_ value: T, 基数 radix: Int, 最小桁数 minimumWidth: Int = 0) {
    self.init(value, radix: radix, minimumWidth: minimumWidth)
  }
}
