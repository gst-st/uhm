import ActicaControlSource
set_option autoImplicit false

/-! A request names offsets that must all report true from ONE start.
The executable test uses the source readout itself. There is no
compatibility table, exclusion cost or site capacity in its inputs. -/
namespace UHM.PhaseRequests
open BondTree SingleContact DirectDemand ControlBit

variable {n : Nat}
abbrev Samples (n : Nat) := Field (Fin n)
abbrev sites (n : Nat) := List.finRange n
def Period (n : Nat) (s : Nat → Bool) := ∀ t, s (t+n) = s t
def row (s : Nat → Bool) (t : Nat) : Samples n := fun i => s (t+i.val)
def table (n : Nat) (s : Nat → Bool) := (List.range n).map (row (n := n) s)

def meets (s : Nat → Bool) (x : Samples n) (t : Nat) :=
  (sites n).all fun i => !x i || row s t i

def first (s : Nat → Bool) (x : Samples n) := (List.range n).find? (meets s x)
def allowed (s : Nat → Bool) (x : Samples n) := (first s x).isSome

theorem test (s : Nat → Bool) (x : Samples n) (t : Nat) :
    meets s x t = true ↔ Below x (row s t) := by
  rw [meets,List.all_eq_true]
  constructor
  · intro h i on
    simpa [on] using h i (List.mem_finRange i)
  intro h i _
  cases v : x i with
  | false => rfl
  | true => exact h i v

theorem earliest (s : Nat → Bool) (x : Samples n) (t : Nat) :
    first s x = some t ↔ t < n ∧ Below x (row s t) ∧
      ∀ j < t, ¬ Below x (row s j) := by
  rw [first,List.find?_eq_some_iff_getElem]
  simp only [List.getElem_range,List.length_range,test,Bool.not_eq_true']
  constructor
  · rintro ⟨ok,i,b,rfl,p⟩
    refine ⟨b,ok,fun j h hj => ?_⟩
    exact Bool.noConfusion ((p j h).symm.trans ((test s x j).mpr hj))
  rintro ⟨b,ok,p⟩
  refine ⟨ok,t,b,rfl,fun j h => ?_⟩
  exact Bool.eq_false_iff.mpr (fun u => p j h ((test s x j).mp u))

theorem admission (s : Nat → Bool) (x : Samples n) :
    allowed s x = true ↔ ∃ t < n, Below x (row s t) := by
  constructor
  · intro h
    obtain ⟨t,v⟩ := Option.isSome_iff_exists.mp h
    obtain ⟨lt,ok,_⟩ := (earliest s x t).mp v
    exact ⟨t,lt,ok⟩
  rintro ⟨t,h,p⟩
  unfold allowed first
  cases v : (List.range n).find? (meets s x) with
  | none => exact False.elim (List.find?_eq_none.mp v t (List.mem_range.mpr h)
      ((test s x t).mpr p))
  | some => rfl

theorem semantics (s : Nat → Bool) (x : Samples n) :
    allowed s x = true ↔ ∃ y ∈ table n s, Below x y := by
  simp only [admission,table,List.mem_map,List.mem_range]
  constructor
  · rintro ⟨t,h,p⟩; exact ⟨_,⟨t,h,rfl⟩,p⟩
  rintro ⟨_,⟨t,h,rfl⟩,p⟩
  exact ⟨t,h,p⟩

theorem down (s : Nat → Bool) : Down (allowed (n := n) s) := by
  intro x y sub ok
  obtain ⟨t,h,p⟩ := (admission s y).mp ok
  exact (admission s x).mpr ⟨t,h,fun i a => p i (sub i a)⟩

variable {s : Nat → Bool}

theorem wrap (per : Period n s) (t : Nat) : s (t % n) = s t := by
  have add (u m : Nat) : s (u + n*m) = s u := by
    induction m with
    | zero => simp
    | succ m ih => rw [Nat.mul_succ,← Nat.add_assoc,per,ih]
  exact (add (t%n) (t/n)).symm.trans (congrArg s (Nat.mod_add_div t n))

theorem complete (pos : 0 < n) (per : Period n s) (x : Samples n) :
    allowed s x = true ↔ ∃ t, Below x (row s t) := by
  rw [admission]
  constructor
  · rintro ⟨t,_,ok⟩; exact ⟨t,ok⟩
  rintro ⟨t,ok⟩
  refine ⟨t % n,Nat.mod_lt t pos,fun i hi => ?_⟩
  have e : s (t % n + i.val) = s (t + i.val) := by
    rw [← wrap per (t%n+i.val),Nat.mod_add_mod,wrap per]
  exact e.trans (ok i hi)

/-- Every site samples the entire orbit as the starting phase advances. -/
theorem align (per : Period n s) (i j : Fin n) :
    ∃ t < n, row s t i = row s 0 j := by
  by_cases le : i.val ≤ j.val
  · exact ⟨j.val-i.val,by omega,by simp [row,Nat.sub_add_cancel le]⟩
  refine ⟨j.val+n-i.val,by omega,?_⟩
  rw [row,Nat.sub_add_cancel (by omega),per]
  simp [row]

theorem count {V : Type} (vs : List V) (x : Field V) :
    size vs x = vs.countP x := by
  induction vs with
  | nil => rfl
  | cons a vs ih =>
    have r : size (a::vs) x = (x a).toNat + size vs x := by simp [size,mass]
    rw [r,ih]
    cases p : x a <;> simp [p,Nat.add_comm]

theorem single (per : Period n s) (someOn : 0 < size (sites n) (row s 0)) (i : Fin n) :
    allowed s (atom i) = true := by
  rw [count] at someOn
  obtain ⟨j,_,on⟩ := List.countP_pos_iff.mp someOn
  obtain ⟨t,h,e⟩ := align per i j
  refine (admission s _).mpr ⟨t,h,fun k a => ?_⟩
  have q : k = i := of_decide_eq_true a
  exact q.symm ▸ e.trans on

private theorem asRange (n : Nat) : (sites n).map Fin.val = List.range n := by
  apply List.ext_getElem (by simp [sites])
  intro i l r
  rw [List.getElem_map,List.getElem_range,List.getElem_finRange]
  rfl

theorem asSum (n t : Nat) :
    size (sites n) (row s t) = ((List.range n).map fun i => (s (t+i)).toNat).sum := by
  rw [← asRange]
  simp [size,mass,row,List.map_map,Function.comp_def]

theorem rotation (pos : 0 < n) (per : Period n s) (t : Nat) :
    size (sites n) (row s t) = size (sites n) (row s 0) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [← ih,asSum,asSum]
    cases n with
    | zero => contradiction
    | succ k =>
      conv => lhs; rw [List.range_succ]
      conv => rhs; rw [List.range_succ_eq_map]
      have last : s (t+1+k) = s t := by rw [show t+1+k = t+(k+1) from by omega,per]
      simp only [List.map_append,List.map_cons,List.map_nil,List.sum_append,List.sum_cons,
        List.sum_nil,Nat.add_zero,List.map_map,Function.comp_def,last]
      rw [Nat.add_comm _ (s t).toNat]
      have e : (fun i => (s (t+1+i)).toNat) = (fun i => (s (t+i.succ)).toNat) := by
        funext i
        rw [show t+1+i=t+i.succ from by omega]
      rw [e]

end UHM.PhaseRequests
