import PulseCounter
import PulseMetric
set_option autoImplicit false

/-! When does an unlabelled state space admit a lossless binary chart
for the declared perturbations? No constant-setting actions are given. -/
namespace UHM.PulseCube
open PulseOrigin PulseMetric
variable {X I : Type} [DecidableEq I] {P : I → X → X} {s : X}

def Essential (P : I → X → X) (s : X) (a : I) :=
  ∀ w : List I, a ∉ w → run P s w ≠ P a s

structure Free (P : I → X → X) (s : X) : Prop where
  undo : ∀ i x, P i (P i x) = x
  commute : ∀ i j x, P i (P j x) = P j (P i x)
  need : ∀ i, Essential P s i

omit [DecidableEq I] in
theorem slide {a : I} (comm : ∀ j x, P a (P j x) = P j (P a x)) (w : List I) (x : X) :
    run P (P a x) w = P a (run P x w) := by
  induction w generalizing x with
  | nil => rfl
  | cons j w ih =>
    change run P (P j (P a x)) w = P a (run P (P j x) w)
    rw [← comm,ih]

/-- Remove all copies of one pulse from a word. -/
theorem peel (a : I) (undo : ∀ x, P a (P a x) = x)
    (comm : ∀ j x, P a (P j x) = P j (P a x)) (w : List I) :
    ∃ v : List I, a ∉ v ∧ v.length + w.count a = w.length ∧
      (∀ i, i ≠ a → v.count i = w.count i) ∧
      ∀ x, run P x w = if 2 ∣ w.count a then run P x v else P a (run P x v) := by
  induction w with
  | nil => exact ⟨[],by simp, rfl,fun _ _ => rfl, fun _ => by simp⟩
  | cons j w ih =>
    obtain ⟨v,off,len,counts,law⟩ := ih
    by_cases eq : j = a
    · subst j
      refine ⟨v,off,by rw [List.count_cons_self,List.length_cons]; omega,?_,?_⟩
      · intro i ne
        rw [counts i ne,List.count_cons_of_ne (Ne.symm ne)]
      · intro x
        change run P (P a x) w = _
        rw [List.count_cons_self,slide comm,law]
        split <;> split <;> first | rfl | exact undo _ | (exfalso; omega)
    · refine ⟨j::v,by simp [(Ne.symm eq),off],?_,?_,?_⟩
      · rw [List.length_cons,List.length_cons,List.count_cons_of_ne eq]; omega
      · intro i ne
        rw [List.count_cons,counts i ne,List.count_cons]
      · intro x
        rw [List.count_cons_of_ne eq]
        exact law (P j x)

theorem evenIff (a : I) (undo : ∀ x, P a (P a x) = x)
    (comm : ∀ j x, P a (P j x) = P j (P a x)) :
    PathsClose P s a 2 ↔ Essential P s a := by
  constructor
  · intro h w off eq
    have d := h (a::w) (by
      change run P (P a s) w = s
      rw [slide comm,eq,undo])
    rw [List.count_cons_self,List.count_eq_zero.mpr off] at d
    omega
  · intro need w back
    obtain ⟨v,off,_,_,law⟩ := peel a undo comm w
    by_cases e : 2 ∣ w.count a
    · exact e
    rw [law,ite_eq_right e] at back
    exact False.elim (need v off ((undo _).symm.trans (congrArg (P a) back)))

variable (r : Routes P s)
theorem two (xs : List X) (labels : List I) (allX : ∀ x, x ∈ xs)
    (allI : ∀ i, i ∈ labels) (a : I) (undo : ∀ x, P a (P a x) = x)
    (comm : ∀ j x, P a (P j x) = P j (P a x)) :
    modulus r a xs labels = 2 ↔ Essential P s a := by
  rw [← evenIff a undo comm,loops r xs labels allX allI _ (by decide)]
  have d := (loops r xs labels allX allI a (positive r xs labels allX allI a)).mpr
    (Nat.dvd_refl _) [a,a] (undo s)
  rw [List.count_cons_self,List.count_cons_self,List.count_nil] at d
  exact ⟨fun h => h ▸ Nat.dvd_refl 2,fun h => Nat.dvd_antisymm d h⟩

variable (h : Free P s)
include h in
theorem cancels (w : List I) (even : ∀ i, 2 ∣ w.count i) (x : X) : run P x w = x := by
  generalize size : w.length = n
  induction n using Nat.strongRecOn generalizing w with
  | ind n ih =>
    cases w with
    | nil => rfl
    | cons i w =>
      obtain ⟨v,off,len,counts,law⟩ := peel i (h.undo i) (h.commute i) (i::w)
      rw [law,ite_eq_left (even i)]
      rw [List.count_cons_self] at len
      have sm : v.length < n := by omega
      refine ih v.length sm v ?_ rfl
      intro j
      by_cases eq : j = i
      · subst j; rw [List.count_eq_zero.mpr off]; exact Nat.dvd_zero _
      · rw [counts _ eq]; exact even _

def bits (r : Routes P s) (x : X) (i : I) := decide (read r i 2 x = 1)

structure Chart (P : I → X → X) (s : X) (q : X → I → Bool) : Prop where
  anchor : q s = zero
  step : ∀ i x, q (P i x) = PulseMetric.flip i (q x)
  separates : Function.Injective q

theorem Chart.word {q : X → I → Bool} (c : Chart P s q) (w : List I) (x : X) :
    q (run P x w) = walk w (q x) := by
  induction w generalizing x with
  | nil => rfl
  | cons i w ih =>
    change q (run P (P i x) w) = walk w (PulseMetric.flip i (q x))
    rw [ih,c.step]

theorem Chart.free {q : X → I → Bool} (c : Chart P s q) : Free P s := by
  constructor
  · intro i x
    apply c.separates
    rw [c.step,c.step]
    funext j
    by_cases eq : j = i <;> simp [PulseMetric.flip,eq]
  · intro i j x
    apply c.separates
    rw [c.step,c.step,c.step,c.step]
    funext k
    simp only [PulseMetric.flip]
    split <;> split <;> rfl
  · intro i w off eq
    have unchanged (x : X) : q (run P x w) i = q x i := by
      clear eq
      induction w generalizing x with
      | nil => rfl
      | cons j w ih =>
        change q (run P (P j x) w) i = _
        rw [ih (by exact fun e => off (List.mem_cons_of_mem _ e)),c.step]
        exact ite_eq_right (fun e => off (List.mem_cons.mpr (.inl e)))
    have a := unchanged s
    rw [eq,c.step,c.anchor] at a
    simp [PulseMetric.flip,zero] at a

include h
theorem detected (i : I) : Cell P s i 2 (read r i 2) :=
  build r (by decide) (tested r ((evenIff i (h.undo i) (h.commute i)).mpr (h.need i)))

theorem recover : Chart P s (bits r) := by
  refine ⟨?_,?_,?_⟩
  · funext i
    simp only [bits,(detected r h i).base,zero]
    rfl
  · intro i x
    funext j
    have cell := detected r h j
    have lt := cell.range x
    rw [bits,cell.step,PulseMetric.flip,bits]
    by_cases eq : j = i
    · subst j
      rw [ite_eq_left rfl,ite_eq_left rfl]
      rcases Nat.mod_two_eq_zero_or_one ((r.go x).count i) with a|a <;>
        change read r i 2 x = _ at a <;> rw [a] <;> decide
    · rw [ite_eq_right eq,ite_eq_right (Ne.symm eq),Nat.add_zero,Nat.mod_eq_of_lt lt]
  · intro x y eq
    have same (i : I) : read r i 2 x = read r i 2 y := by
      have e := Bool.eq_iff_iff.mp (congrFun eq i)
      simp only [bits,decide_eq_true_eq] at e
      have l := (detected r h i).range x
      have k := (detected r h i).range y
      by_cases a : read r i 2 x = 1
      · exact a.trans (e.mp a).symm
      have b := mt e.mpr a
      clear e
      omega
    have all (i : I) : 2 ∣ (r.go x ++ r.go y).count i := by
      have e := same i
      unfold PulseOrigin.read at e
      rw [List.count_append]
      omega
    have a := cancels h _ all s
    rw [append,r.arrives] at a
    have reset (z : X) := cancels h (r.go y ++ r.go y)
      (fun i => by rw [List.count_append]; omega) z
    have e := reset x
    rw [append,a,r.arrives] at e
    exact e.symm

omit h in
include r in
theorem criterion : (∃ q, Chart P s q) ↔ Free P s :=
  ⟨fun ⟨_,c⟩ => c.free, fun u => ⟨_,recover r u⟩⟩

end UHM.PulseCube
