public struct Trie<Key: Hashable> {
  public init() {}

  public private(set) var children: [[Key: Int]] = [[:]]

  public mutating func advance(from parent: Int, by key: Key) -> Int {
    if let child = children[parent][key] {
      return child
    }
    let child = children.count
    children[parent][key] = child
    children.append([:])
    return child
  }
}
