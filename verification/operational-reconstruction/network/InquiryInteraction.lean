import InquiryIsotropy
set_option autoImplicit false

/-! The four-corner test reads a single output bit at a time. All
backgrounds are allowed. No wiring, preferred pair or initial preparation
is given to the test. -/
namespace OperationalNetwork.Inquiry.Branching
variable {n : Nat} {F : State n → State n}

/-- Toggle input i, leaving every other position fixed. -/
def toggle (x : State n) (i : Fin n) : State n := fun k => x k ^^ unit i k

def response (F : State n → State n) (x : State n) (i k : Fin n) :=
  F x k ^^ F (toggle x i) k

/-- Does the response to i at output k change when j is toggled? -/
def mixed (F : State n → State n) (x : State n) (i j k : Fin n) :=
  response F x i k ^^ response F (toggle x j) i k

def Interacts (F : State n → State n) :=
  ∃ x i j k, i ≠ j ∧ mixed F x i j k = true

/-- Search the two halves recursively, including the empty cube. -/
private def scan : (n : Nat) → (State n → Bool) → Bool
  | 0, test => test (fun _ => false)
  | n+1, test => scan n (fun x => test (Fin.cases false x)) ||
      scan n (fun x => test (Fin.cases true x))

private theorem scan_iff (test : State n → Bool) : scan n test = true ↔ ∃ x, test x = true := by
  induction n with
  | zero =>
    refine ⟨fun h => ⟨_,h⟩,?_⟩
    rintro ⟨x,h⟩
    rw [show x = fun _ => false from funext fun i => Fin.elim0 i] at h
    exact h
  | succ n ih =>
    rw [scan,Bool.or_eq_true,ih,ih]
    constructor
    · rintro (⟨x,h⟩|⟨x,h⟩) <;> exact ⟨_,h⟩
    rintro ⟨x,h⟩
    have eq : x = Fin.cases (x 0) (fun i => x i.succ) := by
      funext i
      cases i using Fin.cases <;> rfl
    rw [eq] at h
    cases e : x 0 <;> rw [e] at h
    · exact .inl ⟨_,h⟩
    exact .inr ⟨_,h⟩

def detect (F : State n → State n) : Bool :=
  scan n fun x => (List.finRange n).any fun i => (List.finRange n).any fun j =>
    (List.finRange n).any fun k => decide (i ≠ j) && mixed F x i j k

theorem detect_iff : detect F = true ↔ Interacts F := by
  simp [detect,scan_iff,List.any_eq_true,List.mem_finRange,Interacts]

instance (F : State n → State n) : Decidable (Interacts F) :=
  decidable_of_iff (detect F = true) detect_iff

theorem Wires.no_interaction (w : Wires F) : ¬ Interacts F := by
  obtain ⟨p,perm,link⟩ := w
  rintro ⟨x,i,j,k,_,hit⟩
  obtain ⟨a,rfl⟩ := perm.2 k
  have fixed (y : State n) : response F y i (p a) = unit i a := by
    rw [response,link,link,toggle,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  rw [mixed,fixed,fixed,Bool.xor_self] at hit
  contradiction

private def blank (n : Nat) : State n := fun _ => false

private theorem blank_weight : weight (blank n) = 0 := by
  unfold weight support
  induction List.finRange n with
  | nil => rfl
  | cons _ _ ih => exact ih

private theorem empty_state {x : State n} (zero : weight x = 0) : x = blank n := by
  funext i
  apply Bool.eq_false_iff.mpr
  intro on
  have mem : i ∈ support x := List.mem_filter.mpr ⟨List.mem_finRange _,on⟩
  have pos : 0 < weight x := List.length_pos_of_mem mem
  omega

private theorem toggle_twice (x : State n) (i : Fin n) : toggle (toggle x i) i = x := by
  funext k
  rw [toggle,toggle,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

private theorem toggle_edge {x : State n} {i : Fin n} (off : x i = false) :
    Edge x (toggle x i) i := by
  refine ⟨⟨off,by simp [toggle,unit,off]⟩,fun j ne => ?_⟩
  simp [toggle,unit,ne]

/-- A one-bit sensor invariant along every edge is constant. -/
private theorem constant (g : State n → Bool) (same : ∀ x i, g x = g (toggle x i))
    (x : State n) : g x = g (blank n) := by
  by_cases hit : ∃ i, x i = true
  · obtain ⟨i,on⟩ := hit
    have e : Edge (toggle x i) x i := by
      simpa only [toggle_twice] using
        (toggle_edge (x := toggle x i) (i := i) (by simp [toggle,unit,on]))
    have lt : weight (toggle x i) < weight x := by rw [e.step]; omega
    exact (same x i).trans (constant g same (toggle x i))
  exact congrArg g (funext fun i => Bool.eq_false_iff.mpr fun h => hit ⟨i,h⟩)
termination_by weight x
decreasing_by exact lt

private theorem xor_zero {a b : Bool} (h : (a ^^ b) = false) : a = b :=
  Bool.xor_left_inj.mp (h.trans (Bool.xor_self b).symm)

/-- Flat faces make every response equal to its singleton calibration. -/
theorem calibrated_response (mass : Conserves F) (flat : ¬ Interacts F)
    (x : State n) (i k : Fin n) : response F x i k = F (unit i) k := by
  have fixed : F (blank n) = blank n := empty_state ((mass _).trans blank_weight)
  have probe : toggle (blank n) i = unit i := funext fun _ => Bool.false_xor _
  have same (y : State n) (j : Fin n) : response F y i k = response F (toggle y j) i k := by
    by_cases eq : i = j
    · subst j
      rw [response,response,toggle_twice,Bool.xor_comm]
    exact xor_zero (Bool.eq_false_iff.mpr fun hit => flat ⟨y,i,j,k,eq,hit⟩)
  rw [constant (fun y => response F y i k) same x,response,fixed,probe,blank,Bool.false_xor]

theorem interacts_iff_sensor (mass : Conserves F) :
    Interacts F ↔ ∃ x i k, response F x i k ≠ F (unit i) k := by
  constructor
  · rintro ⟨x,i,j,k,_,hit⟩
    by_cases eq : response F x i k = F (unit i) k
    · refine ⟨toggle x j,i,k,fun same => ?_⟩
      rw [mixed,eq,same,Bool.xor_self] at hit
      contradiction
    exact ⟨x,i,k,eq⟩
  rintro ⟨x,i,k,ne⟩
  exact Decidable.byContradiction fun flat => ne (calibrated_response mass flat x i k)

/-- Conservation alone sends each single mark to a single mark.
The head is read only from a list proved to have length one. -/
private theorem singletons (mass : Conserves F) :
    ∃ p : Fin n → Fin n, ∀ i, F (unit i) = unit (p i) := by
  have size (i : Fin n) : (support (F (unit i))).length = 1 := by
    have e : Edge (blank n) (unit i) i :=
      ⟨⟨rfl,by simp [unit]⟩,fun j h => by simp [blank,unit,h]⟩
    change weight _ = 1
    rw [mass,e.step,blank_weight]
  let p (i : Fin n) := (support (F (unit i))).head
    (List.length_pos_iff.mp (by rw [size]; decide))
  refine ⟨p,fun i => ?_⟩
  obtain ⟨a,only⟩ := List.length_eq_one_iff.mp (size i)
  have eq : p i = a := List.mem_singleton.mp (only ▸ List.head_mem _ : p i ∈ [a])
  funext k
  apply Bool.eq_iff_iff.mpr
  have mem : k ∈ support (F (unit i)) ↔ F (unit i) k = true := by
    simp [support,List.mem_finRange]
  rw [← mem,only,List.mem_singleton,eq,unit,decide_eq_true_iff]

private theorem toggle_balance (x : State n) (i : Fin n) :
    weight (toggle x i) + 2 * (x i).toNat = weight x + 1 := by
  cases h : x i with
  | false => exact (toggle_edge h).step
  | true =>
    have e := (toggle_edge (x := toggle x i) (i := i) (by simp [toggle,unit,h])).step
    rw [toggle_twice] at e
    change weight (toggle x i) + 2 = _
    omega

/-- If every face is flat, each input toggle flips precisely its
singleton output. Weight fixes the direction of every flip. An output
missed by all singletons would stay dark even on the full input. -/
theorem flat_wires (mass : Conserves F) (flat : ¬ Interacts F) : Wires F := by
  obtain ⟨p,probe⟩ := singletons mass
  have moves (x : State n) (i : Fin n) : F (toggle x i) = toggle (F x) (p i) := by
    funext k
    apply (Bool.xor_right_inj (x := F x k)).mp
    rw [← response,calibrated_response mass flat,probe,toggle,
      ← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  have link (x : State n) (i : Fin n) : F x (p i) = x i := by
    have a := toggle_balance x i
    have b := toggle_balance (F x) (p i)
    rw [← moves,mass,mass] at b
    cases h : x i <;> cases e : F x (p i) <;> first
      | rfl
      | simp only [h,e,Bool.toNat_true,Bool.toNat_false] at a b; omega
  refine ⟨p,⟨?_,?_⟩,link⟩
  · intro i j eq
    have on := link (unit i) j
    rw [← eq,link] at on
    simpa [unit,eq_comm] using on
  intro k
  by_cases hit : ∃ i, p i = k
  · exact hit
  have dark (x : State n) (i : Fin n) : F x k = F (toggle x i) k := by
    rw [moves,toggle,unit,decide_eq_false (show k ≠ p i from fun e => hit ⟨i,e.symm⟩),
      Bool.xor_false]
  let full := invert (blank n)
  have all : weight full = n := by
    have eq := weight_invert (blank n)
    rwa [blank_weight,Nat.zero_add] at eq
  have zero : weight (invert (F full)) = 0 := by
    have eq := weight_invert (F full)
    rw [mass,all] at eq
    omega
  have off := constant (fun x => F x k) dark full
  rw [empty_state ((mass _).trans blank_weight)] at off
  have on := congrFun (empty_state zero) k
  rw [invert,off] at on
  contradiction

/-- Exact for every weight-preserving table, even if irreversible. -/
theorem interacts_iff (mass : Conserves F) : Interacts F ↔ ¬ Wires F := by
  refine ⟨fun hit w => w.no_interaction hit,fun active => ?_⟩
  exact Decidable.byContradiction fun flat => active (flat_wires mass flat)

theorem interacts_iff_branching (rev : Reversible F) (mass : Conserves F) :
    Interacts F ↔ Branches F := (interacts_iff mass).trans (branching_iff rev mass).symm

theorem detect_iff_nonpassive (mass : Conserves F) :
    detect F = true ↔ ¬ Wires F := detect_iff.trans (interacts_iff mass)

theorem isotropic_interaction_iff (iso : Isotropic F) (mass : Conserves F) :
    Interacts F ↔ 4 ≤ n ∧ n % 2 = 0 ∧ F = middle :=
  (interacts_iff_branching (iso.reversible mass) mass).trans (isotropic_branching_iff iso mass)

/-- Testing only the faces through the empty input misses a whole
family of reversible, conservative and isotropic interactions. -/
theorem blank_insufficient (large : 6 ≤ n) (even : n % 2 = 0) :
    Interacts (@middle n) ∧ ∀ i j k, mixed (@middle n) (fun _ => false) i j k = false := by
  refine ⟨(isotropic_interaction_iff middle_isotropic middle_conserves).mpr
    ⟨by omega,even,rfl⟩,?_⟩
  intro i j k
  have fixed (x : State n) (small : weight x ≤ 2) : middle x = x :=
    ite_eq_right (show 2 * weight x ≠ n by omega)
  have same (x : State n) (low : weight x ≤ 1) : response middle x i k = unit i k := by
    have step := toggle_balance x i
    rw [response,fixed x (by omega),fixed _ (by omega),toggle,
      ← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  have zero : weight (blank n) = 0 := blank_weight
  have step := toggle_balance (blank n) j
  change mixed middle (blank n) i j k = false
  rw [mixed,same _ (by omega),same _ (by omega),Bool.xor_self]

theorem contact_controls : detect (@middle 2) = false ∧ detect (@middle 4) = true := by
  decide

/-- Without conservation even a reversible, non-wire action can have
zero mixed differences. -/
theorem mass_needed : Reversible (@invert 1) ∧ ¬ Wires (@invert 1) ∧ ¬ Interacts (@invert 1) := by
  have twice (x : State 1) : invert (invert x) = x := funext fun i => Bool.not_not _
  refine ⟨⟨fun x y h => (twice x).symm.trans ((congrArg invert h).trans (twice y)),
    fun x => ⟨invert x,twice x⟩⟩,?_,by decide⟩
  rintro ⟨p,_,link⟩
  exact Bool.false_ne_true (link (blank 1) 0).symm

/-- Sorting two bits conserves the number of marks and passes the
face test. It merges the two singleton inputs and cannot branch. -/
theorem reversibility_needed :
    ∃ f : State 2 → State 2, Conserves f ∧ ¬ Reversible f ∧ Interacts f ∧ ¬ Branches f := by
  let f (x : State 2) : State 2 := fun i =>
    if i = 0 then x 0 || x 1 else x 0 && x 1
  refine ⟨f,?_,?_,⟨blank 2,0,1,0,by decide,rfl⟩,?_⟩
  · have sum (x : State 2) : weight x = (x 0).toNat + (x 1).toNat := by
      change (([0,1] : List (Fin 2)).filter x).length = _
      cases h : x 0 <;> cases k : x 1 <;> simp [h,k]
    intro x
    rw [sum,sum]
    cases h : x 0 <;> cases k : x 1 <;> simp [f,h,k]
  · intro rev
    have eq : f (unit 0) = f (unit 1) := by
      funext i
      unfold f
      split <;> rfl
    exact Bool.false_ne_true (congrFun (rev.1 _ _ eq) 0).symm
  rintro ⟨_,_,_,a,b,c,_,ab,ac,bc,_⟩
  omega

#print axioms detect_iff
#print axioms Wires.no_interaction
#print axioms calibrated_response
#print axioms interacts_iff_sensor
#print axioms flat_wires
#print axioms interacts_iff
#print axioms interacts_iff_branching
#print axioms detect_iff_nonpassive
#print axioms isotropic_interaction_iff
#print axioms blank_insufficient
#print axioms contact_controls
#print axioms mass_needed
#print axioms reversibility_needed

end OperationalNetwork.Inquiry.Branching
