import Algorithms

/// 根の番号を 0 とし、親とキーの組ごとに一つの子を持つ。
public protocol TrieProtocol {
  associatedtype Key

  subscript(_ parent: Int, _ key: Key) -> Int? { get }
  mutating func advance(from parent: Int, by key: Key) -> Int
}

extension Trie: TrieProtocol {
  public subscript(_ parent: Int, _ key: Key) -> Int? {
    children[parent][key]
  }
}

extension BinaryTrie: TrieProtocol {}

extension TrieProtocol {
  /// 足りない辺を作り、根から終点までのノード番号を順に返す。
  public mutating func insertPath(_ keys: some Sequence<Key>) -> [Int] {
    keys.reductions(0) { advance(from: $0, by: $1) }
  }

  /// 根から辺をたどり、途中で辺が欠けたら nil を返す。語の終端かどうかは判定しない。
  public func path(_ keys: some Sequence<Key>) -> [Int]? {
    var node = 0
    var path = [node]
    for key in keys {
      guard let child = self[node, key] else { return nil }
      node = child
      path.append(node)
    }
    return path
  }
}
