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

  /// 非負整数の各桁を上位から数値で並べる。基数は2以上を指定する。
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

  /// 非負整数を2〜36進数で表し、最小桁数に足りない分を先頭の 0 で補う。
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

  /// 非負整数の2〜36進表記を文字の配列にする。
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

  /// 非負整数の2〜36進表記をASCIIコードの配列にする。
  @available(*, deprecated, renamed: "init(_:radix:minimumWidth:)")
  init<T: BinaryInteger>(_ value: T, 基数 radix: Int, 最小桁数 minimumWidth: Int = 0) {
    self.init(value, radix: radix, minimumWidth: minimumWidth)
  }
}
