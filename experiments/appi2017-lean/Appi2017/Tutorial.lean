/-
  Lean の入門と、2017年個人情報保護法23条への最小限の当てはめ。
  本体（Hole1〜3）を読む前の準備として、上から順に読む。
-/

-- ===== 第1部 Lean の基本 =====

-- 1. 値には型がある
#check 3          -- 3 : Nat
#check "hello"    -- "hello" : String
#check true       -- true : Bool

-- 2. 関数を定義して、計算させる
def double (n : Nat) : Nat := n * 2
#eval double 21   -- 42

-- 3. 命題も型であり、証明はその型の値
theorem one_plus_one : 1 + 1 = 2 := rfl

-- 4. 「P ならば P」は、仮定をそのまま返す関数
theorem imp_self' (P : Prop) : P → P := fun h => h

-- 5. かつ・または・否定
theorem and_swap' (P Q : Prop) (h : P ∧ Q) : Q ∧ P := ⟨h.2, h.1⟩
theorem or_left' (P Q : Prop) (h : P) : P ∨ Q := Or.inl h
theorem not_def (P : Prop) (h : P) (hn : ¬P) : False := hn h

-- 6. タクティク：証明を手順で書く
theorem and_swap'' (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

theorem arith (n : Nat) (h : n > 5) : n + 1 > 6 := by omega

-- 7. 自分で型を作り、場合分けで関数を書く
inductive Light where
  | red | green
  deriving Repr, DecidableEq

def canGo : Light → Bool
  | .red   => false
  | .green => true

theorem red_stop : canGo .red = false := rfl

-- 8. 「存在する」は、例を一つ示せば証明できる
theorem exists_go : ∃ l : Light, canGo l = true := ⟨.green, rfl⟩

-- ===== 第2部 個人情報保護法（2017年）への当てはめ =====

/-- 第三者提供の根拠（23条1項・2項の一部） -/
inductive Basis where
  | consent   -- 本人の同意（23条1項柱書）
  | law       -- 法令に基づく場合（23条1項1号）
  | optOut    -- オプトアウト（23条2項）
  deriving Repr, DecidableEq

/-- 提供しようとしている個人データ -/
structure Data where
  sensitive : Bool   -- 要配慮個人情報を含むか
  deriving Repr

/-- その根拠で提供してよいか -/
def mayProvide (d : Data) : Basis → Bool
  | .consent => true
  | .law     => true
  | .optOut  => !d.sensitive   -- 要配慮はオプトアウト不可（23条2項かっこ書）

#eval mayProvide { sensitive := true }  .optOut   -- false
#eval mayProvide { sensitive := false } .optOut   -- true

-- 定理1：要配慮個人情報は、オプトアウトでは出せない
theorem sensitive_no_optOut (d : Data) (h : d.sensitive = true) :
    mayProvide d .optOut = false := by
  simp [mayProvide, h]

-- 定理2：要配慮個人情報でも、提供してよい根拠は存在する
theorem sensitive_has_way (d : Data) :
    ∃ b : Basis, mayProvide d b = true := ⟨.consent, rfl⟩

-- 定理3：要配慮でないデータなら、三つの根拠のどれでも出せる
theorem nonsensitive_any (d : Data) (h : d.sensitive = false) (b : Basis) :
    mayProvide d b = true := by
  cases b <;> simp [mayProvide, h]

-- 気づき：mayProvide は「誰に渡すか」を引数に取っていない。
-- だから提供先がどこであっても結論は変わらない。これが Hole2_ProviderBasis の穴の入口である。

-- 練習：Basis に委託（entrustment、23条5項1号）を足し、mayProvide を書き直してみる。
-- 委託はそもそも「第三者」への提供に当たらない。既存の三つと同じ並びに置いてよいか。
-- 足したあと、定理3の証明がどう壊れるかも見る。
