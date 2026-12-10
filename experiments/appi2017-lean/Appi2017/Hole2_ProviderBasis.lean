/-!
# 穴2：提供元基準（2017年法 23条）

23条は「個人データ」の第三者提供を規制する。何が個人データかは、
提供元の手元で個人を識別できるか（容易照合性を含む）で決まる。
提供元では識別できず、提供先でだけ識別できる情報は、根拠なしに渡せる。
2019年のリクナビ事件の構図であり、2020年改正で31条（個人関連情報）が追加された。
-/

namespace Appi2017.ProviderBasis

/-- 事業者・情報・「その事業者の手元で個人を識別できるか」の組。
`axiom` ではなく構造体のフィールドにしておくと、具体的な反例モデルを作れる。 -/
structure World where
  Biz : Type
  Item : Type
  identifiable : Biz → Item → Prop

inductive Basis
  | consent   -- 本人同意（23条1項）
  | optOut    -- オプトアウト（23条2項）
  | entrust   -- 委託など、そもそも第三者でない（23条5項）
  | none      -- 根拠なし

/-- 2017年法：提供元にとって個人データなら根拠が要る。そうでなければ規制の外。
`_dst` が一度も使われていない点に注意。 -/
def provideOK2017 (W : World) (src _dst : W.Biz) (i : W.Item) (b : Basis) : Prop :=
  W.identifiable src i → b ≠ .none

/-- 守りたい性質：提供先で個人を識別できるようになる提供には、何らかの根拠がある。 -/
def Safe (provideOK : (W : World) → W.Biz → W.Biz → W.Item → Basis → Prop)
    (W : World) : Prop :=
  ∀ src dst i b, provideOK W src dst i b → W.identifiable dst i → b ≠ .none

/-- 反例モデル。`false` が提供元（Cookie を持つだけ）、`true` が提供先（会員名簿と突合できる）。 -/
def cookieWorld : World where
  Biz := Bool
  Item := Unit
  identifiable b _ := b = true

/-- 穴：2017年法は `Safe` を保証しない。 -/
theorem hole : ¬ Safe provideOK2017 cookieWorld := by
  intro h
  have := h false true () .none
    (by intro hf; simp [cookieWorld] at hf)
    (by simp [cookieWorld])
  exact this rfl

/-! ## 2020年改正 31条：提供先で個人データになると「想定」されるなら同意確認が要る -/

structure World2020 extends World where
  anticipates : Biz → Biz → Item → Prop  -- 提供元が「提供先で個人データになる」と想定する

def provideOK2020 (W : World2020) (src dst : W.Biz) (i : W.Item) (b : Basis) : Prop :=
  (W.identifiable src i → b ≠ .none) ∧
  (W.anticipates src dst i → b = .consent)

/-- 想定があれば、さっきの反例は違法になる。 -/
theorem patched_if_anticipated (W : World2020)
    (src dst : W.Biz) (i : W.Item) (ha : W.anticipates src dst i) :
    ¬ provideOK2020 W src dst i .none := by
  intro ⟨_, h⟩
  cases h ha

/-- ただし、想定がなければ同じ反例が通る。改正後に残る領域。 -/
theorem residual : ∃ W : World2020, ∃ src dst i,
    provideOK2020 W src dst i .none ∧ W.identifiable dst i := by
  refine ⟨{ cookieWorld with anticipates := fun _ _ _ => False }, false, true, (), ?_, ?_⟩
  · constructor
    · intro hf; simp [cookieWorld] at hf
    · intro hf; exact hf.elim
  · simp [cookieWorld]

end Appi2017.ProviderBasis
