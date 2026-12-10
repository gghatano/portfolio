/-!
# 穴3：オプトアウトの連鎖（2017年法 23条2項）

2017年法のオプトアウト提供は、要配慮個人情報でなく、委員会への届出などを満たせば足りた。
そのデータがどういう経緯で手元に来たかは問われなかった。
不正に取得された名簿でも、オプトアウトで受け取った名簿でも、またオプトアウトで流せる。
2020年改正で27条2項ただし書が加わり、この二つは除外された。

1回ずつの提供が適法かどうかではなく、提供の「連鎖」を対象に性質を述べる。
-/

namespace Appi2017.OptOutChain

/-- データがその事業者の手元に来た経緯。 -/
inductive Origin
  | direct       -- 本人から適正に取得
  | fraud        -- 偽りその他不正の手段で取得（17条1項違反）
  | viaConsent   -- 同意に基づく提供で受領
  | viaOptOut    -- オプトアウト提供で受領
  deriving DecidableEq, Repr

inductive Basis
  | consent
  | optOut
  deriving DecidableEq, Repr

/-- 受け取った側から見た経緯。 -/
def Basis.origin : Basis → Origin
  | .consent => .viaConsent
  | .optOut  => .viaOptOut

/-- 2017年法：要配慮でなければオプトアウト可。経緯 `_o` は判断に使われない。 -/
def hopOK2017 (sensitive : Bool) (_o : Origin) : Basis → Bool
  | .consent => true
  | .optOut  => !sensitive

/-- 2020年改正：不正取得・オプトアウト受領のデータはオプトアウトで提供できない。 -/
def hopOK2020 (sensitive : Bool) (o : Origin) : Basis → Bool
  | .consent => true
  | .optOut  => !sensitive && o != .fraud && o != .viaOptOut

/-- 提供の連鎖がすべて適法か。各段の受領者の経緯は、直前の提供の根拠で決まる。 -/
def chainOK (hop : Bool → Origin → Basis → Bool) (s : Bool) :
    Origin → List Basis → Bool
  | _, []      => true
  | o, b :: bs => hop s o b && chainOK hop s b.origin bs

/-- 本人の同意を一度も経ていない連鎖。 -/
def noConsent (bs : List Basis) : Bool := bs.all (· == .optOut)

/-- 穴：不正取得された名簿が、本人の同意を一度も経ずに4社先まで適法に流れる。 -/
theorem hole :
    chainOK hopOK2017 false .fraud [.optOut, .optOut, .optOut, .optOut] = true ∧
    noConsent [.optOut, .optOut, .optOut, .optOut] = true := by
  decide

/-- 一般形：2017年法では、どんな長さのオプトアウト連鎖も適法。 -/
theorem hole_general (o : Origin) (n : Nat) :
    chainOK hopOK2017 false o (List.replicate n .optOut) = true := by
  induction n generalizing o with
  | zero => rfl
  | succ n ih => simp [List.replicate, chainOK, hopOK2017, ih]

/-- 2020年改正：不正取得データは、最初のオプトアウト提供で止まる。 -/
theorem patched_fraud (s : Bool) (bs : List Basis) :
    chainOK hopOK2020 s .fraud (.optOut :: bs) = false := by
  simp [chainOK, hopOK2020]

/-- 2020年改正：オプトアウトの2連続はどこでも違法。 -/
theorem patched_twice (s : Bool) (o : Origin) (bs : List Basis) :
    chainOK hopOK2020 s o (.optOut :: .optOut :: bs) = false := by
  cases s <;> cases o <;> simp [chainOK, hopOK2020, Basis.origin]

end Appi2017.OptOutChain
