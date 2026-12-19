/// 拡張ユークリッドの互除法の実装例
///
/// ax+by=±gcd(a,b) となる整数の組 (x,y) を O(logmin(∣a∣,∣b∣)) で計算するアルゴリズム
///
/// ここで整数の組 x,y は max(∣x∣,∣y∣)≤max(∣a∣,∣b∣) を満たす整数であることが保証されています。
///
/// I - S = 1 解説を参考にしました。
func extgcd(_ a: Int, _ b: Int) -> (Int, Int) {
  if b == 0 { return (1, 0) }
  var x: Int
  var y: Int
  (y, x) = extgcd(b, a % b)
  y -= a / b * x
  return (x, y)
}
