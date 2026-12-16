import AtCoder

/// 一点更新のたびに新しい版を作り、過去の版を残すセグメント木。
///
/// 演算は ACL の `SegTreeOperator`（結合的な op と単位元 e）。区間は半開区間 [l, r)。
/// 一点更新は根からの経路上の O(log N) 個だけを新しく作り、ほかのノードは前の版と共有する。
public struct PersistentSegTree<O: SegTreeOperator>: ~Copyable {
  public typealias S = O.S

  /// 版。`initial` と `set` の戻り値だけが有効。
  public struct Version: Hashable, Sendable {
    @usableFromInline let root: Int32
  }

  // ノードは配列に追記するだけで、消さない。子は添字でつなぐ。
  // 配列を伸ばすと場所が変わるのでポインタは持たない。解放は配列に任せる。
  @usableFromInline
  struct Node {
    @usableFromInline var left: Int32
    @usableFromInline var right: Int32
    @usableFromInline var value: S
  }

  @usableFromInline static var none: Int32 { -1 }

  /// 列の長さ。
  public let count: Int
  @usableFromInline var nodes: [Node]
  /// 元の列の版。
  public let initial: Version

  /// 作ったノードの総数。
  public var nodeCount: Int { nodes.count }

  public init(_ elements: [S]) {
    count = elements.count
    var nodes: [Node] = []
    nodes.reserveCapacity(Swift.max(0, 2 * count - 1))
    func build(_ l: Int, _ r: Int) -> Int32 {
      if r - l == 1 {
        nodes.append(Node(left: Self.none, right: Self.none, value: elements[l]))
      } else {
        let m = (l + r) / 2
        let left = build(l, m)
        let right = build(m, r)
        nodes.append(
          Node(left: left, right: right, value: O.op(nodes[Int(left)].value, nodes[Int(right)].value)))
      }
      return Int32(nodes.count - 1)
    }
    let root = count == 0 ? Self.none : build(0, count)
    self.nodes = nodes
    initial = Version(root: root)
  }

  /// version の p 番目を x にした新しい版を返す。version は変わらない。
  public mutating func set(_ version: Version, _ p: Int, _ x: S) -> Version {
    precondition(0 <= p && p < count)
    func update(_ node: Int32, _ l: Int, _ r: Int) -> Int32 {
      if r - l == 1 {
        nodes.append(Node(left: Self.none, right: Self.none, value: x))
      } else {
        let m = (l + r) / 2
        var (left, right) = (nodes[Int(node)].left, nodes[Int(node)].right)
        if p < m { left = update(left, l, m) } else { right = update(right, m, r) }
        nodes.append(
          Node(left: left, right: right, value: O.op(nodes[Int(left)].value, nodes[Int(right)].value)))
      }
      return Int32(nodes.count - 1)
    }
    return Version(root: update(version.root, 0, count))
  }

  /// version の p 番目。
  public func get(_ version: Version, _ p: Int) -> S {
    precondition(0 <= p && p < count)
    var node = version.root
    var (l, r) = (0, count)
    while r - l > 1 {
      let m = (l + r) / 2
      if p < m {
        node = nodes[Int(node)].left
        r = m
      } else {
        node = nodes[Int(node)].right
        l = m
      }
    }
    return nodes[Int(node)].value
  }

  /// version の区間 [l, r) の積。l == r なら単位元。
  public func prod(_ version: Version, _ l: Int, _ r: Int) -> S {
    precondition(0 <= l && l <= r && r <= count)
    func prod(_ node: Int32, _ nl: Int, _ nr: Int) -> S {
      if r <= nl || nr <= l { return O.e }
      if l <= nl && nr <= r { return nodes[Int(node)].value }
      let m = (nl + nr) / 2
      return O.op(prod(nodes[Int(node)].left, nl, m), prod(nodes[Int(node)].right, m, nr))
    }
    return l == r ? O.e : prod(version.root, 0, count)
  }
}
