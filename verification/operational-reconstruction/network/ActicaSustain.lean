import ActicaEpisodes
set_option autoImplicit false

/-! Continuous retention across overlapping uses of the two banks.
Only verified publications after a full traverse are certified. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Engine
open OperationalNetwork.Actica.Autonomy
variable {A B : Type} [DecidableEq B] (D : Circuit A B)

def Steady (n : Nat) (s : Cell A B) (x : A) :=
  Same D.G D.read s.bank x ∧
  (∀ v, output D s = some v → v = answer D.G D.read D.plan x) ∧
  ∃ d, d < limit D n ∧ output D (run (tick D) d s) = some (answer D.G D.read D.plan x)
    ∧ Same D.G D.read (run (tick D) d s).subject x

theorem ongoing {n : Nat} (ok : Correct D n) (k : Nat) (x m b ref : A)
    (a : Same D.G D.read x ref) (saved : Same D.G D.read b ref) :
    Steady D n (run (tick D) k (root D x m b)) ref := by
  induction k using Nat.strongRecOn generalizing x m b with
  | ind k ih =>
    obtain ⟨j,y,z,cost,tr,back,written⟩ := reliable D ok x m b
    obtain ⟨signal,renew⟩ := tr.out
    have eqv := Feedback.equivalence (G := D.G) (R := Trial.Future D.G D.read) Trial.eqv
    have rest := eqv.trans back a
    by_cases h : j < k
    · rw [← Nat.add_sub_of_le (show j+1 ≤ k from h),append,renew]
      exact ih _ (by omega) _ _ _ rest (eqv.trans written a)
    have le : k ≤ j := Nat.le_of_not_lt h
    obtain ⟨t,q,o,e⟩ := tr.silent
    rw [unobservable D.plan a] at signal
    refine ⟨by rw [q.still k le]; exact saved,?_,j-k,by omega,?_⟩
    · intro v hit
      rcases Nat.eq_or_lt_of_le le with rfl|l
      · exact Option.some.inj (hit.symm.trans signal)
      rw [q.mute _ l] at hit
      contradiction
    rw [← append,Nat.add_sub_of_le le]
    refine ⟨signal,?_⟩
    rw [q.endEq]
    have plant : (tick D t).subject = t.subject := by
      unfold tick
      unfold output at o
      cases h : issue D t.phase (sense D t) with
      | mk p op =>
        rw [h] at o
        cases op <;> first | rfl | contradiction
    rw [← plant,e]
    exact rest

/-- No prior phase, prepared memory or initial report is supplied.
x is the subject at the first proven start, not the pre-transient state. -/
theorem selfStart {n : Nat} (ok : Correct D n) (s : Cell A B) (valid : Sized D n s.phase) :
    ∃ k t x, 0 < k ∧ k ≤ limit D n ∧ k < t ∧ t ≤ k + limit D n ∧
      (run (tick D) k s).subject = x ∧
      ∀ l, t ≤ l → Steady D n (run (tick D) l s) x := by
  obtain ⟨k,x,m,b,pos,bound,start⟩ := converge D ok s valid
  obtain ⟨j,y,z,cost,tr,back,written⟩ := reliable D ok x m b
  refine ⟨k,k+(j+1),x,pos,bound,by omega,by omega,by rw [start]; rfl,?_⟩
  intro l late
  rw [← Nat.add_sub_of_le late,append,append,start,tr.out.2]
  exact ongoing D ok _ _ _ _ _ back written

variable [DecidableEq A]
def compile (G : Arena A) (r : A → B) (n : Nat) : Option (Circuit A B) := do
  let w ← Prepare.prepare G
  let p ← synthesize G r n
  return ⟨G,r,w,p⟩

theorem compiled {G : Arena A} {r : A → B} {n : Nat}
    (hit : compile G r n = some D) :
    D.G = G ∧ D.read = r ∧ Correct D (n+1) := by
  unfold compile at hit
  cases w : Prepare.prepare G with
  | none => rw [w] at hit; contradiction
  | some l =>
    cases p : synthesize G r n with
    | none => rw [w,p] at hit; contradiction
    | some q =>
      rw [w,p] at hit
      cases hit
      exact ⟨rfl,rfl,Prepare.prepared w,synthesizedWithin p,(delivered p).1,(delivered p).2⟩

theorem compilationIff {G : Arena A} {r : A → B} {n : Nat} :
    (compile G r n).isSome ↔ Prepare.Blank G ∧
      ∃ (C : Type) (p : Plan A B C), Within n p ∧ Solves G r p (demands G r) := by
  have isBlank : (Prepare.prepare G).isSome ↔ Prepare.Blank G := by
    cases h : Prepare.prepare G with
    | some w => exact ⟨fun _ => ⟨_,Prepare.prepared h⟩,fun _ => rfl⟩
    | none => exact ⟨fun a => by contradiction,fun b => False.elim (Prepare.failed.mp h b)⟩
  rw [← decision,← isBlank]
  unfold compile synthesize
  split <;> rename_i h <;> cases Prepare.prepare G <;> simp [h]

#print axioms selfStart
#print axioms compiled
#print axioms compilationIff
end OperationalNetwork.Actica.SingleRun.Inquiry.Engine
