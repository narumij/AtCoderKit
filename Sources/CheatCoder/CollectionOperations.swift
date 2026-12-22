import Algorithms

// (astra) 日本語名は競プロ用語から探すための入口。非推奨の警告で英語の呼び出し方を示す。

public extension Collection {
  /// 長さ k の連続区間。k は正。末尾の短い区間は含めない。
  ///
  ///     [1, 2, 3].windows(ofCount: 2)  // [1, 2] と [2, 3]
  @available(*, deprecated, renamed: "windows(ofCount:)")
  func 固定長スライド窓(ofCount k: Int) -> WindowsOfCountCollection<Self> {
    windows(ofCount: k)
  }

  /// 先頭から k 個ずつ区切る。k は正。最後だけ短くてもよい。
  ///
  ///     [1, 2, 3].chunks(ofCount: 2)  // [1, 2] と [3]
  @available(*, deprecated, renamed: "chunks(ofCount:)")
  func 分割(ofCount k: Int) -> ChunksOfCountCollection<Self> {
    chunks(ofCount: k)
  }

  /// 列全体を k 回繰り返す。
  ///
  ///     Array([1, 2].cycled(times: 2))  // [1, 2, 1, 2]
  @available(*, deprecated, renamed: "cycled(times:)")
  func 繰り返し(times k: Int) -> CycledTimesCollection<Self> {
    cycled(times: k)
  }

  /// 先頭から k 個ごとに取り出す。k は正。
  ///
  ///     Array([3, 1, 4].striding(by: 2))  // [3, 4]
  @available(*, deprecated, renamed: "striding(by:)")
  func 間引き(by k: Int) -> StridingCollection<Self> {
    striding(by: k)
  }
}

public extension Sequence {
  /// 先頭から何番目かを 0 始まりの Int で返す。スライスでも 0 から数える。
  /// 元の要素を添字で参照するには indexed() を使う。
  ///
  ///     let s = [10, 20, 30, 40, 50][2...]
  ///     Array(s.enumerated())  // [(0, 30), (1, 40), (2, 50)]
  ///     Array(s.indexed())     // [(2, 30), (3, 40), (4, 50)]
  @available(*, deprecated, renamed: "enumerated()")
  func 連番付き列挙() -> EnumeratedSequence<Self> {
    enumerated()
  }
}

public extension Collection {
  /// 各要素を参照できる添字（Index）を返す。スライスでも元の添字を保つ。
  /// 先頭から 0, 1, 2, … と振り直すには enumerated() を使う。
  ///
  ///     let s = [10, 20, 30, 40, 50][2...]
  ///     Array(s.enumerated())  // [(0, 30), (1, 40), (2, 50)]
  ///     Array(s.indexed())     // [(2, 30), (3, 40), (4, 50)]
  @available(*, deprecated, renamed: "indexed()")
  func 添字付き列挙() -> IndexedCollection<Self> {
    indexed()
  }
}

public extension Sequence where Element: Comparable {
  /// 最小値と最大値を一度の走査で求める。空なら nil。
  ///
  ///     [3, 1, 4].minAndMax()  // (1, 4)
  @available(*, deprecated, renamed: "minAndMax()")
  func 最小最大値() -> (min: Element, max: Element)? {
    minAndMax()
  }

  /// 大きい順に k 個選び、昇順で返す。
  ///
  ///     [3, 1, 4].max(count: 2)  // [3, 4]
  @available(*, deprecated, renamed: "max(count:)")
  func 上位(count k: Int) -> [Element] {
    max(count: k)
  }

  /// 小さい順に k 個選び、昇順で返す。
  ///
  ///     [3, 1, 4].min(count: 2)  // [1, 3]
  @available(*, deprecated, renamed: "min(count:)")
  func 下位(count k: Int) -> [Element] {
    min(count: k)
  }
}

public extension BidirectionalCollection {
  /// 末尾から条件を満たす間だけ取り出す。
  ///
  ///     [1, 2, 4].suffix { $0.isMultiple(of: 2) }  // [2, 4]
  @available(*, deprecated, renamed: "suffix(while:)")
  func 末尾の連続部分(while predicate: (Element) -> Bool) -> SubSequence {
    suffix(while: predicate)
  }
}

public extension Sequence {
  /// 条件を満たさない列と満たす列に分ける。
  ///
  ///     [1, 2, 3].partitioned { $0 == 2 }  // ([1, 3], [2])
  @available(*, deprecated, renamed: "partitioned(by:)")
  func 二分割(by predicate: (Element) -> Bool) -> (falseElements: [Element], trueElements: [Element]) {
    partitioned(by: predicate)
  }
}

public extension MutableCollection {
  /// 各側の順序を保ち、条件を満たす側を後ろに集めて境界を返す。
  ///
  ///     var a = [2, 1, 3]; let i = a.stablePartition { $0 == 2 }  // 2
  @available(*, deprecated, renamed: "stablePartition(by:)")
  mutating func 安定二分割(by predicate: (Element) -> Bool) -> Index {
    stablePartition(by: predicate)
  }

  /// 指定した添字の要素から始まるように並べ替え、元の先頭の移動先を返す。
  ///
  ///     var a = [1, 2, 3]; a.rotate(toStartAt: 1)  // a は [2, 3, 1]
  @available(*, deprecated, renamed: "rotate(toStartAt:)")
  mutating func 巡回シフト(toStartAt i: Index) -> Index {
    rotate(toStartAt: i)
  }
}

public extension Sequence {
  /// 隣接ペア。末尾と先頭も組にする場合は `circularAdjacentPairs()` を使う。
  ///
  ///     Array([3, 1, 4].adjacentPairs())  // [(3, 1), (1, 4)]
  @available(*, deprecated, renamed: "adjacentPairs()")
  func 隣接ペア() -> AdjacentPairsSequence<Self> {
    adjacentPairs()
  }
}

public extension Sequence where Element: Equatable {
  /// 全要素が等しいか判定する。空列と 1 要素の列も true。
  ///
  ///     [7, 7, 7].allEqual()  // true
  func allEqual() -> Bool {
    adjacentPairs().allSatisfy { $0 == $1 }
  }

  /// 全要素一致判定。使い方は `allEqual()` を参照。
  @available(*, deprecated, renamed: "allEqual()")
  func 全要素一致判定() -> Bool {
    allEqual()
  }
}

public extension Sequence where Element: Comparable {
  #if false
  /// グループごとの最小値と最大値。grouped で分けた各列に minAndMax を適用する。
  ///
  ///     let bounds = [1, 4, 5, 2].groupedMinAndMax { $0 % 2 }
  ///     bounds[1]?.max  // 5
  func groupedMinAndMax<Key: Hashable>(
    by key: (Element) -> Key
  ) -> [Key: (min: Element, max: Element)] {
    grouped(by: key).mapValues { $0.minAndMax()! }
  }

  /// グループごとの最小最大値。使い方は `groupedMinAndMax(by:)` を参照。
  @available(*, deprecated, renamed: "groupedMinAndMax(by:)")
  func グループごとの最小最大値<Key: Hashable>(
    by key: (Element) -> Key
  ) -> [Key: (min: Element, max: Element)] {
    groupedMinAndMax(by: key)
  }
  #endif

  /// 降順ソート。元の列を変更せず、大きい順に並べた配列を返す。
  ///
  ///     [3, 1, 4].sorted(by: >)  // [4, 3, 1]
  @available(*, deprecated, message: "sorted(by: >)")
  func 降順ソート() -> [Element] {
    sorted(by: >)
  }
}
