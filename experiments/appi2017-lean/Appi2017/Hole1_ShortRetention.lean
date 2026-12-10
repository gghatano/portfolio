/-!
# 穴1：短期保有データ（2017年法 2条7項・施行令5条）

2017年法では、6か月以内に消去するデータは「保有個人データ」に当たらず、
開示・訂正・利用停止の請求（28条〜30条）の対象外だった。
2020年改正でこの除外は削除された。

1件ずつ見れば「すぐ消すデータ」は軽い。しかし、取り直しと消去を繰り返せば、
事業者は本人の情報を途切れなく持ち続けながら、開示請求を一度も受けずに済むのではないか。
-/

namespace Appi2017.ShortRetention

/-- 1件の記録。取得した月と消去する月（月単位の自然数）。 -/
structure Record where
  acquired : Nat
  deleted  : Nat

/-- 2017年法の「保有個人データ」：保有期間が6か月を超えるもの。 -/
def isHoldingData (r : Record) : Prop := r.deleted - r.acquired > 6

/-- 時点 `t` にその記録を手元に持っている。 -/
def heldAt (r : Record) (t : Nat) : Prop := r.acquired ≤ t ∧ t < r.deleted

/-- 5か月ごとに取り直して古いものを捨てる運用。`k` 回目の記録。 -/
def rolling (k : Nat) : Record := ⟨5 * k, 5 * k + 5⟩

/-- どの記録も保有個人データにならない。 -/
theorem rolling_never_holding (k : Nat) : ¬ isHoldingData (rolling k) := by
  simp only [isHoldingData, rolling]
  omega

/-- それでも、どの時点でも手元に何らかの記録がある。 -/
theorem rolling_always_held (t : Nat) : ∃ k, heldAt (rolling k) t := by
  refine ⟨t / 5, ?_⟩
  simp only [heldAt, rolling]
  omega

/-- 穴：情報を途切れなく持ち続けても、開示請求の対象が一つも生じない運用が存在する。 -/
theorem hole :
    ∃ f : Nat → Record,
      (∀ t, ∃ k, heldAt (f k) t) ∧ (∀ k, ¬ isHoldingData (f k)) :=
  ⟨rolling, rolling_always_held, rolling_never_holding⟩

/-! ## 2020年改正：期間による除外がなくなる -/

def isHoldingData2020 (_r : Record) : Prop := True

/-- 改正後は、手元に記録がある時点には必ず開示請求の対象もある。 -/
theorem patched (f : Nat → Record) (h : ∀ t, ∃ k, heldAt (f k) t) :
    ∀ t, ∃ k, heldAt (f k) t ∧ isHoldingData2020 (f k) := by
  intro t
  obtain ⟨k, hk⟩ := h t
  exact ⟨k, hk, trivial⟩

end Appi2017.ShortRetention
