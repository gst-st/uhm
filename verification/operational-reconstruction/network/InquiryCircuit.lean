import InquiryDescent
import InquiryConveyor
set_option autoImplicit false

/-! A fixed substrate with two individually addressable switches for
every possible input-output edge. A Boolean matrix specifies only the
initial board. Descendants are built by the ordinary switch contacts.
The substrate, incidence map and order of input visits are given. -/
namespace OperationalNetwork.Inquiry.Circuit
open Descent

abbrev Address (n m : Nat) := Fin n × Fin m × Bool
abbrev Matrix (n m : Nat) := Fin n → Fin m → Bool
variable {n m : Nat}

def layout (n m : Nat) : Layout (Address n m) where
  feed a := (a.1,a.2.1,!a.2.2)
  separate := by
    rintro ⟨i,j,b⟩ eq
    exact (Bool.not_eq_self b).mp (congrArg (fun t => t.2.2) eq)

private def cross {A B : Type} (l : List A) (s : List B) :=
  l.flatMap fun i => s.map (i,·)

private theorem cross_once {A B : Type} {l : List A} {s : List B}
    (hl : l.Nodup) (hs : s.Nodup) : (cross l s).Nodup := by
  apply List.pairwise_flatMap.mpr
  constructor
  · intro i _
    apply List.pairwise_map.mpr
    exact List.Pairwise.imp (fun ne eq => ne (congrArg Prod.snd eq)) hs
  apply List.Pairwise.imp _ hl
  intro i j diff a ha b hb eq
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp ha
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp hb
  exact diff (congrArg Prod.fst eq)

private theorem cross_mem {A B : Type} {l : List A} {s : List B} {a : A} {b : B}
    (ha : a ∈ l) (hb : b ∈ s) : (a,b) ∈ cross l s :=
  List.mem_flatMap.mpr ⟨a,ha,List.mem_map.mpr ⟨b,hb,rfl⟩⟩

private theorem cross_size {A B : Type} (l : List A) (s : List B) :
    (cross l s).length = l.length * s.length := by
  unfold cross
  induction l with
  | nil => simp
  | cons a l ih =>
    rw [List.flatMap_cons,List.length_append,List.length_map,ih,List.length_cons,
      Nat.succ_mul,Nat.add_comm]

def addresses (n m : Nat) : List (Address n m) :=
  cross (List.finRange n) (cross (List.finRange m) [false,true])

theorem addresses_nodup (n m : Nat) : (addresses n m).Nodup :=
  cross_once (List.nodup_finRange _) (cross_once (List.nodup_finRange _) (by decide))

theorem addresses_full (a : Address n m) : a ∈ addresses n m := by
  rcases a with ⟨i,j,b⟩
  exact cross_mem (List.mem_finRange i) (cross_mem (List.mem_finRange j) (by cases b <;> decide))

theorem addresses_count (n m : Nat) : (addresses n m).length = 2*n*m := by
  simp only [addresses,cross_size,List.length_finRange]
  change n * (m * 2) = _
  ac_rfl

def install (A : Matrix n m) : Board (Address n m) := fun a => A a.1 a.2.1

/-- For an arbitrary raw board the two switches need not agree. -/
def survivors (p : Board (Address n m)) : Matrix n m :=
  fun i j => p (i,j,false) && p (i,j,true)

theorem first_board (p : Board (Address n m)) (r : Bool) :
    born (layout n m) r p = install (survivors p) := by
  funext ⟨i,j,b⟩
  rw [born,readout]
  cases b <;> simp [layout,blank,install,survivors,Bool.and_comm]

theorem reproduced (A : Matrix n m) (r : Bool) (t : Nat) :
    generation (layout n m) r t (install A) = install A := by
  have closed : Closed (layout n m) (install A) := fun _ h => h
  exact (observation r _ _).mp ((indefinite _ _ _).mpr closed t)

/-- All later generations contain exactly the links that had both
switches functioning on the initial board. -/
theorem descendants (p : Board (Address n m)) (r : Bool) (t : Nat) :
    generation (layout n m) r (t+1) p = install (survivors p) := by
  induction t with
  | zero => exact first_board p r
  | succ t ih =>
    rw [generation,ih]
    exact reproduced (survivors p) r 1

/-- Each output starts with an empty accumulator and visits every input
once. Choose either member of each pair as the external readout. -/
def output (r : Bool) (p : Board (Address n m)) (b : Bool) (x : Fin n → Bool) (j : Fin m) :=
  (List.finRange n).foldl (fun y i => Assembly.run r (p (i,j,b)) (x i) y) false

def action (A : Matrix n m) (x : Fin n → Bool) (j : Fin m) :=
  (List.finRange n).foldl (fun y i => y ^^ (x i && A i j)) false

theorem output_ticks (r : Bool) (p : Board (Address n m)) (b : Bool)
    (x : Fin n → Bool) (j : Fin m) :
    output r p b x j = (List.finRange n).foldl (fun y i =>
      (Conveyor.through (Assembly.rig (x i ^^ r) (p (i,j,b) ^^ r) (y ^^ r) r)).left ^^ r)
      false := by
  simp only [output,Assembly.run,Conveyor.through_eq]

theorem inherited_action (A : Matrix n m) (r : Bool) (t : Nat) (b : Bool)
    (x : Fin n → Bool) :
    output r (generation (layout n m) r t (install A)) b x = action A x := by
  rw [reproduced]
  funext j
  simp only [output,Assembly.response,install,action]

def pulse (i : Fin n) : Fin n → Bool := fun k => decide (k = i)

private theorem quiet (p : Fin n → Bool) (i : Fin n) (l : List (Fin n))
    (miss : i ∉ l) (y : Bool) :
    l.foldl (fun acc k => acc ^^ (pulse i k && p k)) y = y := by
  induction l with
  | nil => rfl
  | cons k l ih =>
    have ne : k ≠ i := fun h => miss (List.mem_cons.mpr (.inl h.symm))
    rw [List.foldl_cons,show pulse i k = false from decide_eq_false ne,Bool.false_and,Bool.xor_false]
    exact ih (fun h => miss (List.mem_cons_of_mem k h))

private theorem single (p : Fin n → Bool) (i : Fin n) (l : List (Fin n))
    (nd : l.Nodup) (hit : i ∈ l) (y : Bool) :
    l.foldl (fun acc k => acc ^^ (pulse i k && p k)) y = (y ^^ p i) := by
  induction l with
  | nil => cases hit
  | cons k l ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    rw [List.foldl_cons]
    by_cases eq : k = i
    · subst k
      rw [quiet p i l miss,pulse,decide_eq_true (Eq.refl i),Bool.true_and]
    rw [show pulse i k = false from decide_eq_false eq,Bool.false_and,Bool.xor_false]
    exact ih tail ((List.mem_cons.mp hit).resolve_left (Ne.symm eq))

/-- A single input probe reads a specific switch, even on a damaged
board. The accumulator includes all the other input visits. -/
theorem probe (r : Bool) (p : Board (Address n m)) (b : Bool) (i : Fin n) (j : Fin m) :
    output r p b (pulse i) j = p (i,j,b) := by
  simp only [output,Assembly.response]
  rw [single (fun k => p (k,j,b)) i _ (List.nodup_finRange n) (List.mem_finRange i),
    Bool.false_xor]

theorem distinguish (A B : Matrix n m) (r b : Bool) (t u : Nat) (ne : A ≠ B) :
    ∃ i j, output r (generation (layout n m) r t (install A)) b (pulse i) j ≠
      output r (generation (layout n m) r u (install B)) b (pulse i) j := by
  by_cases diff : ∃ i j, A i j ≠ B i j
  · obtain ⟨i,j,h⟩ := diff
    exact ⟨i,j,by rw [probe,probe,reproduced,reproduced]; exact h⟩
  exact False.elim (ne (funext fun i => funext fun j =>
    Decidable.byContradiction fun h => diff ⟨i,j,h⟩))

/-- Among all initial switch settings, the duplicated matrices are
exactly those whose action on both channels persists indefinitely.
The converse needs only single-input probes in the first offspring. -/
theorem active_iff (p : Board (Address n m)) (r : Bool) :
    (∀ t b x, output r (generation (layout n m) r t p) b x = output r p b x) ↔
      ∃ A, p = install A := by
  constructor
  · intro same
    refine ⟨survivors p,?_⟩
    funext ⟨i,j,b⟩
    have eq := congrFun (same (0+1) b (pulse i)) j
    rw [probe,probe,descendants] at eq
    exact eq.symm
  rintro ⟨A,rfl⟩ t b x
  rw [reproduced]

def damage (p : Board (Address n m)) (i : Fin n) (j : Fin m) (b : Bool) :
    Board (Address n m) := fun a => if a = (i,j,b) then false else p a

def cut (A : Matrix n m) (i : Fin n) (j : Fin m) : Matrix n m :=
  fun u v => if u = i ∧ v = j then false else A u v

/-- Cutting just one switch deletes the entire link in the offspring,
with no effect at any other address. -/
theorem damaged_descendants (A : Matrix n m) (r : Bool) (t : Nat)
    (i : Fin n) (j : Fin m) (b : Bool) :
    generation (layout n m) r (t+1) (damage (install A) i j b) = install (cut A i j) := by
  rw [descendants]
  apply congrArg install
  funext u v
  by_cases a : u = i <;> by_cases d : v = j <;> cases b <;>
    simp [survivors,damage,install,cut,a,d]

theorem loss (A : Matrix n m) (r : Bool) (i : Fin n) (j : Fin m) (b : Bool)
    (active : A i j = true) :
    let parent := damage (install A) i j b
    output r parent (!b) (pulse i) j = true ∧
      ∀ t c, output r (generation (layout n m) r (t+1) parent) c (pulse i) j = false := by
  dsimp only
  constructor
  · rw [probe]
    simp [damage,install,active]
  intro t c
  rw [probe,damaged_descendants]
  simp [install,cut]

#print axioms addresses_nodup
#print axioms addresses_full
#print axioms addresses_count
#print axioms reproduced
#print axioms descendants
#print axioms output_ticks
#print axioms inherited_action
#print axioms probe
#print axioms distinguish
#print axioms active_iff
#print axioms damaged_descendants
#print axioms loss
end OperationalNetwork.Inquiry.Circuit
