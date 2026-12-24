import ActicaTransferForest
set_option autoImplicit false

/-! Construct two funded nonnegative tables for every failed sensor
layout. The two orientations in a bypass are recorded separately. -/
namespace UHM.TransferForest
open StockCircuit
open OperationalNetwork.Inquiry.Waiting (Path)
variable {d : Nat} (H : Mask d)

def pulse (a k : Fin d) : Nat := if k = a then 1 else 0

private theorem one (a : Fin d) : sum (pulse a) = 1 := by
  have count (l : List (Fin d)) (nd : l.Nodup) :
      (a ∉ l → (l.map (pulse a)).sum = 0) ∧
      (a ∈ l → (l.map (pulse a)).sum = 1) := by
    induction l with
    | nil => exact ⟨fun _ => rfl,fun h => by contradiction⟩
    | cons b l ih =>
      obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
      rw [List.map_cons,List.sum_cons]
      constructor
      · intro h
        have e : b ≠ a := fun q => h (List.mem_cons.mpr (.inl q.symm))
        have z := (ih tail).1 (fun p => h (List.mem_cons_of_mem _ p))
        rw [pulse,ite_eq_right e,z]
      · intro h
        rcases List.mem_cons.mp h with e|t
        · subst b
          rw [(ih tail).1 miss,pulse,ite_eq_left (Eq.refl a)]
        have e : b ≠ a := fun q => miss (q.symm ▸ t)
        rw [(ih tail).2 t,pulse,ite_eq_right e]
  exact (count _ (List.nodup_finRange d)).2 (List.mem_finRange a)

def bump (F : Flow d) (a b : Fin d) : Flow d :=
  fun i j => F i j + if (i,j) = (a,b) then 1 else 0

theorem outBump (F : Flow d) (a b i : Fin d) :
    out (bump F a b) i = out F i + pulse a i := by
  unfold out bump
  rw [sumAdd]
  by_cases e : a = i
  · subst i
    have t : (fun j => if (a,j) = (a,b) then 1 else 0) = pulse b := by
      funext j
      simp [pulse]
    rw [t,one]; simp [pulse]
  simp [pulse,Ne.symm e,sumZero]

theorem intoBump (F : Flow d) (a b i : Fin d) :
    into (bump F a b) i = into F i + pulse b i := by
  unfold into bump
  rw [sumAdd]
  by_cases e : b = i
  · subst i
    have t : (fun j => if (j,b) = (a,b) then 1 else 0) = pulse a := by
      funext j
      simp [pulse]
    rw [t,one]; simp [pulse]
  simp [pulse,Ne.symm e,sumZero]

private theorem hide {F G : Flow d} (ok : Seen H F G) {a b : Fin d} (h : H a b = true) :
    Seen H (bump F a b) G := by
  intro i j vis
  have ne : (i,j) ≠ (a,b) := by
    rintro e
    obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
    exact Bool.false_ne_true (vis.symm.trans h)
  simp only [bump,ite_eq_right ne,Nat.add_zero,ok _ _ vis]

private theorem trace (i j : Fin d) {x y : Fin d}
    (w : Path (fun a b => link H i j a b = true) x y) :
    ∃ F G : Flow d, Seen H F G ∧ F i j = G i j ∧
      ∀ k, out F k + into G k + pulse y k = out G k + into F k + pulse x k := by
  induction w with
  | nil => exact ⟨fun _ _ => 0,fun _ _ => 0,fun _ _ _ => rfl,rfl,fun _ => rfl⟩
  | @cons a b c r _ ih =>
    obtain ⟨F,G,ok,same,t⟩ := ih
    simp only [link,other,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq] at r
    rcases r with ⟨h,ne⟩|⟨h,ne⟩
    · refine ⟨bump F a b,G,hide H ok h,by simp [bump,Ne.symm ne,same],fun k => ?_⟩
      rw [outBump,intoBump]
      have := t k
      omega
    · have flip := hide H (F := G) (G := F) (fun i j v => (ok i j v).symm) h
      refine ⟨F,bump G b a,fun k l v => (flip k l v).symm,
        by simp [bump,Ne.symm ne,same],fun k => ?_⟩
      rw [outBump,intoBump]
      have := t k
      omega

theorem ambiguity {i j : Fin d} (h : H i j = true) (r : bypass H i j = true) :
    ∃ F G : Flow d, Seen H F G ∧ Net F G ∧ F i j = G i j + 1 := by
  obtain ⟨F,G,ok,same,t⟩ := trace H i j ((path H i j).mp r)
  refine ⟨bump F i j,G,hide H ok h,fun k => ?_,by simp [bump,same]⟩
  rw [outBump,intoBump]
  have := t k
  omega

def Paid (F : Flow d) (before after : Fin d → Nat) :=
  ∀ i, out F i ≤ before i ∧ after i + out F i = before i + into F i

theorem funded {F G : Flow d} (n : Net F G) :
    ∃ b t, Paid F b t ∧ Paid G b t := by
  refine ⟨fun i => out F i + out G i,fun i => out G i + into F i,?_,?_⟩
  · intro i
    exact ⟨Nat.le_add_right _ _,by dsimp; omega⟩
  · intro i
    have := n i
    refine ⟨Nat.le_add_left _ _,?_⟩
    dsimp
    omega

theorem exactLayout :
    forest H = true ↔ ∀ F G : Flow d, ∀ b t,
       Paid F b t → Paid G b t → Seen H F G → F = G := by
  constructor
  · intro ok F G b t f g e
    apply determines H ok _ e
    intro i
    have := (f i).2
    have := (g i).2
    omega
  · intro all
    apply decide_eq_true
    intro i j h
    cases e : bypass H i j with
    | false => rfl
    | true =>
      obtain ⟨F,G,v,n,more⟩ := ambiguity H h e
      obtain ⟨b,t,f,g⟩ := funded n
      rw [all F G b t f g v] at more
      omega

end UHM.TransferForest
