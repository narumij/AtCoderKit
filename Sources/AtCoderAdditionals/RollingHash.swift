import Algorithms

/// A rolling hash for constant-time queries over contiguous byte ranges.
///
/// Offsets count bytes from zero, even when the input is a slice.
/// For UTF-8 input, a single character may span several bytes.
///
/// ```swift
/// let text = RollingHash("abracadabra".utf8)
/// let pattern = RollingHash("abra".utf8)
/// let same = text[..<4] == text[7...]         // true
/// let match = text[0...3] == pattern[...]     // true
/// ```
///
/// All instances in a process share a randomly chosen base. Hashes can
/// differ between runs. Equal hashes can result from different byte
/// sequences, so compare the bytes directly when exact equality matters.
///
/// ## Choosing a modulus
///
/// | Modulus | Properties |
/// | --- | --- |
/// | `10^9 + 7` | About 30 bits. Collisions become a concern across many comparisons. |
/// | `998244353` | Also about 30 bits. |
/// | `2^64` | Allows wrapping arithmetic, but inputs can be constructed to collide. |
/// | `2^61 - 1` | A large prime with a simple reduction rule. |
/// | Two distinct primes | Independent bases can reduce collision risk at the cost of extra work and storage. |
///
/// This implementation uses the Mersenne prime `p = 2^61 - 1`.
/// Since `2^61 ≡ 1 (mod p)`, adding the upper bits to the low 61 bits
/// preserves the remainder. Each intermediate value fits in `UInt128`
/// and is less than `p²`, so the sum needs at most one subtraction of `p`.
///
/// - Reference: [Rolling hashes by keymoon](https://qiita.com/keymoon/items/11fac5627672a6d6a9f6).
public struct RollingHash {

  /// The number of bytes in the input.
  public var count: Int { prefix.count - 1 }

  /// Builds a rolling hash in one pass over the input bytes.
  ///
  /// - Complexity: O(n) time and space for n bytes.
  public init(_ bytes: some Sequence<UInt8>) {
    prefix = bytes.reductions(UInt64(0)) { hash, byte in
      Self.reduce(UInt128(hash) * UInt128(Self.base) + UInt128(byte) + 1)
    }
    powers = prefix.indices.dropFirst().reductions(UInt64(1)) { power, _ in
      Self.reduce(UInt128(power) * UInt128(Self.base))
    }
  }

  /// Returns the hash of the bytes in a half-open range.
  ///
  /// An empty range has hash zero.
  ///
  /// - Precondition: `0 <= range.lowerBound <= range.upperBound <= count`.
  /// - Complexity: O(1) time.
  public subscript(_ range: Range<Int>) -> UInt64 {
    let offset = Self.reduce(UInt128(prefix[range.lowerBound]) * UInt128(powers[range.count]))
    let value = prefix[range.upperBound] + Self.modulus - offset
    return value >= Self.modulus ? value - Self.modulus : value
  }

  /// Returns the hash of the bytes selected by a range expression.
  ///
  /// The bounds are resolved relative to `0..<count`.
  ///
  /// - Precondition: The resolved range must lie within `0..<count`.
  /// - Complexity: O(1) time after resolving the bounds.
  public subscript(_ bounds: some RangeExpression<Int>) -> UInt64 {
    self[bounds.relative(to: 0..<count)]
  }

  /// Returns the hash of the entire byte sequence.
  ///
  /// - Complexity: O(1) time.
  public subscript(_: UnboundedRange) -> UInt64 {
    prefix[count]
  }

  // MARK: - Internals

  private static let modulus = (UInt64(1) << 61) - 1

  static let base = UInt64.random(in: 257..<(modulus - 1))

  private let prefix: [UInt64]
  private let powers: [UInt64]

  private static func reduce(_ value: UInt128) -> UInt64 {
    let sum = UInt64(value >> 61) + (UInt64(truncatingIfNeeded: value) & modulus)
    return sum >= modulus ? sum - modulus : sum
  }
}
