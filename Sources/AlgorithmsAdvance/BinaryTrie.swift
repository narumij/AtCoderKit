/// 0 と 1 だけをキーにする場合の比較用。子がない辺は -1 で表す。
public struct BinaryTrie {
  public init() {}

  private var children: [(zero: Int, one: Int)] = [(-1, -1)]

  public subscript(_ parent: Int, _ bit: Int) -> Int? {
    precondition(bit == 0 || bit == 1)
    let child = bit == 0 ? children[parent].zero : children[parent].one
    return child == -1 ? nil : child
  }

  public mutating func advance(from parent: Int, by bit: Int) -> Int {
    if let child = self[parent, bit] { return child }
    let child = children.count
    if bit == 0 {
      children[parent].zero = child
    } else {
      children[parent].one = child
    }
    children.append((-1, -1))
    return child
  }
}
