// CIImageとなにかの中間ぐらいのAPI設計にする

// あくまでAPIの見通しを確認するための試作

public protocol GridProtocol {

  // MARK: - 盤面の寸法とマス数

  /// 盤面の行数を返す。
  var height: Int { get }

  /// 盤面の列数を返す。
  var width: Int { get }

  /// レイヤーに含まれるマスの数を返す。
  var count: Int { get }

  /// レイヤーにマスが一つも含まれないかを返す。
  var isEmpty: Bool { get }

  // MARK: - 標準入力

  /// 標準入力から指定した行数・列数の盤面を読み込む。
  static func stdin(rows: Int, columns: Int) -> Self

  /// 標準入力から列数を指定せずに盤面を指定行数だけ読み込む。
  static func stdin(rows: Int) -> Self

  // MARK: - 行と列の取得

  /// 指定した行の文字を左から順に返す。
  func row(_ index: Int) -> [Character]

  /// 指定した列の文字を上から順に返す。
  func column(_ index: Int) -> [Character]

  // MARK: - レイヤーの抽出とマスの読み書き

  /// 文字 c のマスだけを選んだレイヤーを返す。
  func layer(_ c: Character) -> GridLayer

  /// 指定した行と列のマスの文字を読み書きする。
  subscript(_ row: Int, _ column: Int) -> Character { get set }

  /// 指定した座標のマスの文字を読み書きする。
  subscript(_ position: GridPosition<Int>) -> Character { get set }

  // MARK: - 座標と外接矩形

  /// 盤面なら全マス、レイヤーなら選んだマスの座標を行・列の順で列挙する。
  func coordinates() -> [GridPosition<Int>]

  /// 選んだ全マスを囲む最小の長方形を行と列の範囲で返す。空なら nil を返す。
  func boundingBox() -> (rows: Range<Int>, columns: Range<Int>)?

  // MARK: - 転置・反転・回転

  /// 行と列を入れ替え、元の第 i 行を第 i 列にする。
  func transposed() -> Self

  /// 指定した向きに盤面を変換する。.right は右90度、.upMirrored は左右反転。
  func oriented(_ orientation: GridOrientation) -> Self

  // MARK: - 平行移動と配置列挙

  /// 各マスを行方向・列方向に offset だけ平行移動する。
  func transformed(by offset: GridPosition<Int>) -> Self

  /// 図形を指定サイズの盤面内で平行移動し、各配置を座標の集合として返す。
  func placements(height: Int, width: Int) -> [Set<GridPosition<Int>>]

  // MARK: - 切り抜きと余白

  /// 指定した行範囲と列範囲が重なる長方形を切り出す。
  func cropped(to rect: (rows: Range<Int>, columns: Range<Int>)) -> Self

  /// 盤面の四辺に指定した幅の余白を加え、指定した文字で埋める。
  func padded(by amount: Int, with character: Character) -> Self

  /// 盤面の外周から余白だけの行と列を取り除く。
  func trimmed() -> Self

  // MARK: - 領域の反転・膨張・収縮

  /// 盤面内で選んだマスと選んでいないマスを入れ替える。
  func inverted() -> Self

  /// 選んだマスの周囲にあるマスも加え、領域を広げる。
  func dilated() -> Self

  /// 選んだ領域の境界にあるマスを取り除き、領域を縮める。
  func eroded() -> Self

  // MARK: - 塗りつぶしと連結成分

  /// 指定した座標から隣接マスをたどって到達できる領域を塗りつぶす。
  func floodFill(from position: GridPosition<Int>) -> Self

  /// 選んだマスを隣接関係でつながった領域ごとに分けて返す。
  func connectedComponents() -> [Self]
}

public enum GridOrientation {
  case up
  case down
  case left
  case right
  case upMirrored
  case downMirrored
  case leftMirrored
  case rightMirrored
}
