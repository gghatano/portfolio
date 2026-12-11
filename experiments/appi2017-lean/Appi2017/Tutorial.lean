/-
  Lean の入門と、2017年個人情報保護法23条への最小限の当てはめ。
  本体（Hole1〜3）を読む前の準備として、上から順に読む。

  第0部 三平方の定理から入る（計算、∀、タクティク、帰納法）
  第1部 命題と証明（ならば、かつ、または、否定、存在）
  第2部 個人情報保護法への当てはめ
-/

-- ===== 第0部 三平方の定理から入る =====

-- 0-1. まず具体例。3, 4, 5 は直角三角形の三辺になる。
--      `theorem 名前 : 主張 := 証明` と書く。`rfl` は「両辺を計算すると同じ」という証明。
theorem pyth_3_4_5 : 3^2 + 4^2 = 5^2 := rfl

-- 0-2. `decide` は、有限の計算で真偽が決まる主張を Lean に判定させる。
theorem pyth_5_12_13 : 5^2 + 12^2 = 13^2 := by decide

-- 間違った主張は通らない。次の行のコメントを外すと、Lean がエラーを出す。
-- theorem wrong : 3^2 + 4^2 = 6^2 := by decide

-- 0-3. 「すべての直角三角形で a² + b² = c²」を書くには、実数と平面幾何の定義が要る。
--      それは数学ライブラリ Mathlib の仕事で、標準の Lean だけでは主張を書くところから重い。
--      代わりに、整数で書ける「すべての」を一つ証明する。
--      m, n をどう選んでも、(m²−n², 2mn, m²+n²) は三平方の関係を満たす（ピタゴラス数の公式）。
--      `(m n : Int)` が「すべての整数 m, n について」に当たる。
theorem pyth_triple (m n : Int) :
    (m*m - n*n)*(m*m - n*n) + (2*m*n)*(2*m*n) = (m*m + n*n)*(m*m + n*n) := by
  -- `by` の後は手順（タクティク）で証明する。
  -- 方針：2mn を mn + mn に直し、括弧を全部展開し、項の並びを揃え、最後に足し引きを合わせる。
  have h2 : 2*m*n = m*n + m*n := by
    rw [Int.mul_assoc, show (2:Int) = 1 + 1 from rfl, Int.add_mul, Int.one_mul]
  rw [h2]                                                   -- 2mn を書き換える
  simp only [Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add]   -- 分配法則で展開
  simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]       -- 掛け算の順序を揃える
  omega                                                     -- 残った足し算・引き算を合わせる
-- 中学で一行で済む展開が、ここでは何行もかかる。Lean は「明らか」を受け付けず、
-- 使った法則を一つずつ名指しさせる。Mathlib の `ring` タクティクを使えばこれが一語で済む。

-- 0-4. 1 + 3 + 5 + … + (2n−1) = n² を帰納法で示す。
--      まず「最初の n 個の奇数の和」を関数として定義する。
def oddSum : Nat → Nat
  | 0     => 0
  | n + 1 => oddSum n + (2 * n + 1)

#eval oddSum 4   -- 16（= 1 + 3 + 5 + 7）

theorem oddSum_eq_sq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rfl                       -- n = 0 のとき：0 = 0
  | succ k ih =>                      -- n = k のとき正しい（ih）と仮定して、k + 1 を示す
    simp only [oddSum, ih, Nat.succ_mul, Nat.mul_succ]
    omega
-- 帰納法は、本体の Hole3（オプトアウトの連鎖が何段でも続く）でそのまま使う。

-- ===== 第1部 命題と証明 =====

-- ここまでの主張は数の等式だった。Lean では「命題」そのものも型であり、
-- 証明はその型をもつ値である。この見方に慣れると、法の条文も同じ形で書ける。

-- 1-1. 「P ならば P」は、P の証拠を受け取ってそのまま返す関数
theorem imp_self' (P : Prop) : P → P := fun h => h

-- 1-2. かつ・または・否定
theorem and_swap' (P Q : Prop) (h : P ∧ Q) : Q ∧ P := ⟨h.2, h.1⟩
theorem or_left' (P Q : Prop) (h : P) : P ∨ Q := Or.inl h
theorem not_def (P : Prop) (h : P) (hn : ¬P) : False := hn h

-- 1-3. 同じことをタクティクで書く
theorem and_swap'' (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

-- 1-4. 自分で型を作り、場合分けで関数を書く
inductive Light where
  | red | green
  deriving Repr, DecidableEq

def canGo : Light → Bool
  | .red   => false
  | .green => true

theorem red_stop : canGo .red = false := rfl

-- 1-5. 「存在する」は、例を一つ示せば証明できる
theorem exists_go : ∃ l : Light, canGo l = true := ⟨.green, rfl⟩
theorem exists_triple : ∃ a b c : Nat, a^2 + b^2 = c^2 ∧ a ≠ 0 := ⟨3, 4, 5, rfl, by decide⟩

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
