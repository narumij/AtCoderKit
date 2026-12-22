// (astra) 終端から逆順に行を登録する。子の行が確定しているので、候補番号と
// (astra) その先の行が順に一致すれば、復元できる番号列も順位も同じになる。
struct ChoiceTable {
  typealias Branch = CappedPaths<Int, Int>.Branch
  private struct Row: Hashable {
    let branches: [Branch]

    static func == (lhs: Self, rhs: Self) -> Bool {
      lhs.branches.elementsEqual(rhs.branches, by: ==)
    }

    func hash(into hasher: inout Hasher) {
      hasher.combine(branches.count)
      for branch in branches {
        hasher.combine(branch.key)
        hasher.combine(branch.child)
        hasher.combine(branch.count)
      }
    }
  }

  static let terminal = 0
  private var rows: [[Branch]] = [[]]
  private var ids: [Row: Int] = [:]

  mutating func register(_ branches: [Branch]) -> Int {
    precondition(!branches.isEmpty)
    let row = Row(branches: branches)
    if let id = ids[row] { return id }
    let id = rows.count
    ids[row] = id
    rows.append(branches)
    return id
  }

  consuming func paths(from root: Int) -> CappedPaths<Int, Int> {
    ids.removeAll()
    // (astra) 親で選ばれなかった枝の先は、別の親から使われるときだけ残す。
    // (astra) 子の行番号は親より小さいので、逆順の一走査で到達の有無が決まる。
    var reachable = Array(repeating: false, count: rows.count)
    reachable[root] = true
    for id in rows.indices.reversed() {
      if reachable[id] {
        for branch in rows[id] { reachable[branch.child] = true }
      } else {
        rows[id] = []
      }
    }
    return CappedPaths(root: root, endings: { $0 == Self.terminal ? 1 : 0 },
                       branches: { [rows] id, _ in rows[id] })
  }
}
