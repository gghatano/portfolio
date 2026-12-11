import Appi2017

/-!
# 演習

`sorry` を証明に置き換える。確認は次のコマンドで行う。

    lake build && lake env lean Appi2017/Exercises.lean

警告が `declaration uses 'sorry'` だけになれば、型は合っている。警告が消えれば完成。
-/

open Appi2017

/-! ## 演習1（穴1・ウォームアップ）
取り直しの間隔を7か月にすると、記録は保有個人データになる。
ヒント：`simp only [ShortRetention.isHoldingData]` で定義を開き、`omega` に任せる。 -/
example (k : Nat) : ShortRetention.isHoldingData ⟨5 * k, 5 * k + 7⟩ := by
  sorry

/-! ## 演習2（穴2・命題の扱い）
提供によって識別できる者が増えない世界、つまり提供先で識別できるなら提供元でも識別できる世界では、
2017年法の提供元基準でも `Safe` が成り立つ。
提供元基準が問題になるのは「提供で識別可能性が増える」場合に限る、という主張の形式版。
ヒント：`intro` で仮定を5つ受け取る。`provideOK2017` は関数（含意）なので、引数を渡せば使える。 -/
open ProviderBasis in
example (W : World) (hmono : ∀ s d i, W.identifiable d i → W.identifiable s i) :
    Safe provideOK2017 W := by
  sorry

/-! ## 演習3（穴3・帰納法）
2020年改正後、適法な連鎖には「オプトアウトの2連続」が現れない。
`patched_twice` は先頭の2つだけを見ている。これを連鎖のどこでも成り立つ形に一般化する。
ヒント：`induction bs generalizing o`。`cons` の場合は `b` と、その次の要素で場合分けする。 -/
open OptOutChain

def noAdjacentOptOut : List Basis → Bool
  | .optOut :: .optOut :: _ => false
  | _ :: bs => noAdjacentOptOut bs
  | [] => true

example (s : Bool) (o : Origin) (bs : List Basis) :
    chainOK hopOK2020 s o bs = true → noAdjacentOptOut bs = true := by
  sorry

/-! ## 演習4（証明はしない。考える）
次の命題は `decide` で通る。不正取得した名簿でも、1回同意を挟めば、次はまたオプトアウトで流せる。

    example : chainOK hopOK2020 false .fraud [.consent, .optOut] = true := by decide

これは2020年改正後に残った穴か。それとも、モデルが法を読み違えているのか。
`Origin.viaConsent` が「誰の」同意を表しているかを考えると、答えが変わるはずだ。 -/
