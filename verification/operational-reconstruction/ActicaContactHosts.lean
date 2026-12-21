import ActicaContactSupply
set_option autoImplicit false

/-! Infer the required stock from actual assignments. Each active request
uses one eligible host or one unit from the external supply. A host cannot
serve both. Reassignment is allowed, prior assignments are not pinned. -/
namespace UHM.ContactHosts
open ContactField ContactOrder ContactRow ContactSupply

variable {P : Type} [DecidableEq P] (a b : List P)

def Eligible (pool : List P) (on : Bool) (q : Option P) :=
  ∀ r, q = some r → on = true ∧ r ∈ pool

def Possible (x : State Bool) (stock : Nat) :=
  ∃ u v, Eligible a (x false) u ∧ Eligible b (x true) v ∧
    (∀ r, u = some r → v ≠ some r) ∧
    count x ≤ u.isSome.toNat + v.isSome.toNat + stock

private theorem external (x : State Bool) (stock : Nat) (h : Possible a b x stock) :
    count x - seats a b ≤ stock := by
  obtain ⟨u,v,hu,hv,hdis,hsize⟩ := h
  have pos : 1 ≤ seats a b := by unfold seats; split <;> decide
  cases u <;> cases v <;> simp at hsize <;> try omega
  case some.some i j =>
    have ne : i ≠ j := by
      rintro rfl
      exact hdis i rfl rfl
    have ok := (apart a b).mpr ⟨i,(hu i rfl).2,j,(hv j rfl).2,ne⟩
    have cap : seats a b = 2 := by simp [seats,ok]
    omega

omit [DecidableEq P] in
private theorem off (pool : List P) (on : Bool) : Eligible pool on none := by
  intro r e
  contradiction

omit [DecidableEq P] in
private theorem onHost (pool : List P) (on : Bool) (i : P) (e : on = true)
    (mem : i ∈ pool) : Eligible pool on (some i) := by
  intro r h
  cases h
  exact ⟨e,mem⟩

variable (ha : a ≠ []) (hb : b ≠ [])
include ha hb

theorem capacity (x : State Bool) (stock : Nat) :
    Possible a b x stock ↔ count x - seats a b ≤ stock := by
  refine ⟨external a b x stock,?_⟩
  intro h
  obtain ⟨i,hi⟩ := List.exists_mem_of_ne_nil a ha
  obtain ⟨j,hj⟩ := List.exists_mem_of_ne_nil b hb
  cases l : x false <;> cases r : x true
  · exact ⟨none,none,off _ _,off _ _,by simp,by simp [count,l,r]⟩
  · exact ⟨none,some j,off _ _,onHost _ _ j r hj,by simp,by simp [count,l,r]⟩
  · exact ⟨some i,none,onHost _ _ i l hi,off _ _,by simp,by simp [count,l,r]⟩
  by_cases ok : separate a b = true
  · obtain ⟨p,hp,q,hq,ne⟩ := (apart _ _).mp ok
    exact ⟨some p,some q,onHost _ _ p l hp,onHost _ _ q r hq,
      by intro t e; cases e; exact fun f => ne (Option.some.inj f).symm,
      by simp [count,l,r]⟩
  have cap : seats a b = 1 := by simp [seats,ok]
  unfold count at h
  rw [l,r,cap] at h
  exact ⟨some i,none,onHost _ _ i l hi,off _ _,by simp,
    by simp [count,l,r] at h ⊢; omega⟩

def Least (x : State Bool) (loan : Nat) :=
  Possible a b x loan ∧ ∀ m, Possible a b x m → loan ≤ m

theorem least_iff (x : State Bool) (loan : Nat) :
    Least a b x loan ↔ loan = count x - seats a b := by
  unfold Least
  simp only [capacity a b ha hb]
  exact ⟨fun ⟨lo,hi⟩ => Nat.le_antisymm (hi _ (Nat.le_refl _)) lo,
    by rintro rfl; exact ⟨Nat.le_refl _,fun _ h => h⟩⟩

/-- This relation only asks about feasible assignments and conservation
of counted units. It supplies no through-price or event ordering. -/
def Contact (x : State Bool) (i : Bool) (n m : Nat) :=
  ∃ u v, Least a b x u ∧ Least a b (toggle x i) v ∧ n+u = m+v

theorem derived (x : State Bool) (i : Bool) (n m : Nat) :
    Contact a b x i n m ↔ reply (device (seats a b) x i) n = some m := by
  let k := seats a b
  rw [transfer k x i n m _ _ _ _ ((packing _ _ _ _).mpr ⟨rfl,rfl⟩)
    ((packing _ _ _ _).mpr ⟨rfl,rfl⟩)]
  simp [Contact,least_iff a b ha hb,k]

/-- A failed simultaneous assignment is detected three ways. The last
test rules out any history beginning with the other request, with
arbitrarily many detours, when the free register is empty. -/
theorem forced (n : Nat) :
    let T := device (seats a b)
    let target := toggle (toggle single false) true
    Starts T single n target false ∧
    (¬ Starts T single n target true ↔ n = 0 ∧
      ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r)) := by
  intro T target
  have possible : Travel T single n target := ⟨[false,true],n,release _ _⟩
  have p : 1 ≤ seats a b := by unfold seats; split <;> decide
  refine ⟨⟨[true],n,release _ _⟩,?_⟩
  rw [detour (back _) _ _ _ possible,← shared a b ha hb]
  simp [device,count,single]
  split <;> simp <;> omega

end UHM.ContactHosts
