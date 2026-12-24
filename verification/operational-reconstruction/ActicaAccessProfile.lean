import ActicaStockBasis
import ActicaPersistentCuts
import MathFoundations.Autogeny.ActionReflection
set_option autoImplicit false

/-! A finite bound on predictive histories, not on microstates or time.
A single cut works both for runs and for synchronized pairs of runs. -/
namespace UHM.AccessProfile
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y C : Type}

private theorem splitTake (w : List A) (i p : Nat) :
    w.take i ++ (w.drop i).take p = w.take (i+p) := by
  induction i generalizing w with
  | zero => rw [Nat.zero_add]; rfl
  | succ i ih =>
    rw [Nat.succ_add]
    cases w with
    | nil => cases p <;> rfl
    | cons a t => exact congrArg (a :: ·) (ih t)

theorem cut (key : List A → C) (slots : List C) (cover : ∀ p, key p ∈ slots)
    (w : List A) (long : slots.length ≤ w.length) :
    ∃ u v t, w = u ++ (v ++ t) ∧ 0 < v.length ∧ u.length + v.length ≤ slots.length ∧
      key u = key (u ++ v) := by
  obtain ⟨i,p,pos,bound,e⟩ := PersistentCuts.collision (a := fun i => key (w.take i))
    slots (fun _ => cover _)
  refine ⟨w.take i,(w.drop i).take p,(w.drop i).drop p,?_,?_,?_,?_⟩
  · rw [List.take_append_drop,List.take_append_drop]
  · rw [List.length_take,List.length_drop,Nat.min_eq_left (by omega)]
    exact pos
  · rw [List.length_take,List.length_take]
    exact Nat.le_trans (Nat.add_le_add (Nat.min_le_left _ _) (Nat.min_le_left _ _)) bound
  · rw [splitTake]
    exact e

variable (S : System X A I Y) (o : X)

def Covers (slots : List (Reach S o)) := ∀ w, atWord S o w ∈ slots

theorem same (p q : List A) :
    atWord S o p = atWord S o q ↔ Equivalent S (run S p o) (run S q o) :=
  ⟨fun e => Quotient.exact e,fun e => Quotient.sound e⟩

/-- Any exact online record already carries the entire predictive class.
No choice of a representative, no power to distinguish hidden state. -/
theorem necessary (record : List A → C)
    (read : ∀ p q, record p = record q → ∀ i, S.read i (run S p o) = S.read i (run S q o))
    (step : ∀ p q, record p = record q → ∀ a, record (p++[a]) = record (q++[a]))
    (p q : List A) (h : record p = record q) : atWord S o p = atWord S o q := by
  rw [same,equivalent_iff_all_words]
  intro i w
  induction w generalizing p q with
  | nil => exact read p q h i
  | cons a w ih =>
    have r := ih _ _ (step p q h a)
    rw [append,append] at r
    exact r

/-- Each additional code in a finite exact device can be removed if
its preimage is empty. Constructively use an explicit list of examples. -/
theorem fromExamples (record : List A → C) (samples : List (List A))
    (all : ∀ p, ∃ q ∈ samples, record p = record q)
    (read : ∀ p q, record p = record q → ∀ i, S.read i (run S p o) = S.read i (run S q o))
    (step : ∀ p q, record p = record q → ∀ a, record (p++[a]) = record (q++[a])) :
    Covers S o (samples.map (atWord S o)) := by
  intro p
  obtain ⟨q,m,e⟩ := all p
  exact List.mem_map.mpr ⟨q,m,(necessary S o record read step p q e).symm⟩

theorem shorten (slots : List (Reach S o)) (cover : Covers S o slots)
    (p q w : List A) :
    ∃ t : List A, t.length < slots.length * slots.length ∧
      atWord S o (p++t) = atWord S o (p++w) ∧ atWord S o (q++t) = atWord S o (q++w) := by
  let pairs := slots.flatMap fun x => slots.map fun y => (x,y)
  have size : pairs.length = slots.length * slots.length := by
    have aux (l : List (Reach S o)) :
        (l.flatMap fun x => slots.map fun y => (x,y)).length = l.length * slots.length := by
      induction l with
      | nil => simp
      | cons a l ih => simp only [List.flatMap_cons,List.length_append,List.length_map,
          List.length_cons,ih,Nat.succ_mul,Nat.add_comm slots.length]
    exact aux _
  let key := fun u => (atWord S o (p++u),atWord S o (q++u))
  have all (u) : key u ∈ pairs :=
    List.mem_flatMap.mpr ⟨_,cover _,List.mem_map.mpr ⟨_,cover _,rfl⟩⟩
  rw [← size]
  generalize hn : w.length = n
  induction n using Nat.strongRecOn generalizing w with
  | ind n ih =>
    rcases Nat.lt_or_ge w.length pairs.length with small|long
    · exact ⟨w,small,rfl,rfl⟩
    obtain ⟨u,v,t,eq,pos,_,e⟩ := cut key pairs all w long
    subst w
    have lt : (u++t).length < n := by
      simp only [List.length_append] at hn ⊢
      omega
    obtain ⟨z,hz,l,r⟩ := ih _ lt _ rfl
    have close (a : List A) (h : atWord S o (a++u) = atWord S o (a++(u++v))) :
        atWord S o (a++(u++t)) = atWord S o (a++(u++(v++t))) := by
      rw [same] at h ⊢
      rw [← List.append_assoc u v t,← List.append_assoc a u t,← List.append_assoc a (u++v) t,
        append S _ t,append S _ t]
      generalize run S (a++u) o = x at h ⊢
      generalize run S (a++(u++v)) o = y at h ⊢
      clear hn lt ih l r long
      induction t generalizing x y with
      | nil => exact h
      | cons b t step => exact step _ _ (equivalent_step S h b)
    exact ⟨z,hz,l.trans (close p (congrArg Prod.fst e)),r.trans (close q (congrArg Prod.snd e))⟩

theorem finiteTest (slots : List (Reach S o)) (cover : Covers S o slots) (p q : List A) :
    atWord S o p = atWord S o q ↔
      ∀ i (w : List A), w.length < slots.length * slots.length →
        S.read i (run S (p++w) o) = S.read i (run S (q++w) o) := by
  rw [same,equivalent_iff_all_words]
  constructor
  · intro h i w _
    rw [append,append]
    exact h i w
  intro h i w
  obtain ⟨t,b,l,r⟩ := shorten S o slots cover p q w
  rw [← append,← append]
  exact (((same S o _ _).mp l) _ (.seed i)).symm.trans
    ((h i t b).trans (((same S o _ _).mp r) _ (.seed i)))

end UHM.AccessProfile
