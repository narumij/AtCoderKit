// 終端から逆順に行を登録する。子の行が確定しているので、候補番号と
// その先の行が順に一致すれば、復元できる番号列も順位も同じになる。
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

  func paths(from root: Int) -> CappedPaths<Int, Int> {
    // 検索には行だけを残し、構築用の辞書は手放す。
    CappedPaths(root: root, endings: { $0 == Self.terminal ? 1 : 0 },
                branches: { [rows] id, _ in rows[id] })
  }
}
