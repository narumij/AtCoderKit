import Algorithms
import AlgorithmsExtra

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
  /// 足りない辺を作り、終点だけを返す。空の列なら根（0）を返す。
  public mutating func ensureNode(_ keys: some Sequence<Key>) -> Int {
    keys.reduce(0) { advance(from: $0, by: $1) }
  }

  /// 最初の欠けた辺で nil を返す。終点の存在は語の登録を意味しない。
  public func node(_ keys: some Sequence<Key>) -> Int? {
    keys.compactReduce(0) { self[$0, $1] }
  }

  /// 足りない辺を作り、根から終点までのノード番号を順に返す。
  public mutating func insertPath(_ keys: some Sequence<Key>) -> [Int] {
    keys.reductions(0) { advance(from: $0, by: $1) }
  }

  /// 根から辺をたどり、途中で辺が欠けたら nil を返す。語の終端かどうかは判定しない。
  public func path(_ keys: some Sequence<Key>) -> [Int]? {
    keys.compactReductions(0) { self[$0, $1] }
  }
}
