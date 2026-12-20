/// 長方形の盤面。行・列は 0 始まりで、通行できるマスを true とする。
package protocol GridRepresentation {
  var height: Int { get }
  var width: Int { get }
  subscript(_ row: Int, _ column: Int) -> Bool { get }
}
