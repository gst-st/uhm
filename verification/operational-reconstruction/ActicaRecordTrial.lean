import ActicaRecordObserver
set_option autoImplicit false

/-! Exact preparation cost on a single Autogeny object. Every trial
chooses a whole certificate before the two settings are supplied. Its
resource witness may still depend on the state. -/
namespace UHM.RecordTrial
open RecordOrder RecordRule RecordObserver SelectionCost RecordWeights OperationalNetwork.Bell
open MathFoundations.Autogeny.Autopoiema

abbrev Trial := SelfReproCert source
def play (c : Trial) (x : State) : State := (SelfTrace.update c (valid x)).val

theorem applied (c : Trial) (x : State) : play c x = (c.witnessRes x).val x :=
  Option.some.inj (SelfTrace.executes c (valid x)).2.1.symm

def Composes (c : Trial) : Prop :=
  ∀ x y, play c (join x y) = join (play c x) (play c y)

def clean (w : Strategy) : Trial := supply ⟨_,preserves w⟩

theorem fixedSupply (w : Strategy) : Composes (clean w) := by
  intro x y
  rw [applied,applied,applied]
  exact (preserves w).law _ _

def depend (s : Bool) (x : State) : Strategy :=
  (fun _ => s,fun j => s ^^ ((label x.1).getD false && j))

def crossRead (s : Bool) : Trial where
  witnessRes x := ⟨_,preserves (depend s x)⟩
  admissible _ _ := rfl
  defined_next x _ := ⟨_,rfl,trivial,(preserves (depend s x)).labels x⟩

theorem comparison (s : Bool) :
    (∀ x, play (crossRead s) (play (crossRead s) x) = x) ∧
    play (crossRead s) (join (left true false) (right true false)) ≠
      join (play (crossRead s) (left true false)) (play (crossRead s) (right true false)) := by
  have e (x : State) : play (crossRead s) x = change (depend s x) x := applied _ _
  constructor
  · intro x
    have k := congrArg Prod.fst ((preserves (depend s x)).labels x)
    have d : depend s (change (depend s x) x) = depend s x := by
      change label (change (depend s x) x).1 = label x.1 at k
      unfold depend at *
      rw [k]
    rw [e,e,d,RecordRule.twice]
  · rw [e,e,e]
    cases s <;> decide

def result (c : Trial) (i j : Bool) :=
  let x := play c (done i j false false)
  (bit x.1,bit x.2)

theorem separate (c : Trial) (h : Composes c) (i j : Bool) :
    result c i j = ((decoder (play c)).1 i,(decoder (play c)).2 j) := by
  have e : play c (done i j false false) =
      join (play c (left i false)) (play c (right j false)) :=
    h (left i false) (right j false)
  have z : (play c (right j false)).1 = none := by
    rw [applied]
    have a : label ((c.witnessRes (right j false)).val (right j false)).1 = none :=
      congrArg Prod.fst ((c.witnessRes (right j false)).property.labels _)
    cases b : ((c.witnessRes (right j false)).val (right j false)).1
    · rfl
    rw [b] at a; contradiction
  have u : (play c (left i false)).2 = none := by
    rw [applied]
    have a : label ((c.witnessRes (left i false)).val (left i false)).2 = none :=
      congrArg Prod.snd ((c.witnessRes (left i false)).property.labels _)
    cases b : ((c.witnessRes (left i false)).val (left i false)).2
    · rfl
    rw [b] at a; contradiction
  have idle (t : Slot) : write none t = t := by cases t <;> rfl
  unfold result
  rw [e]
  simp only [join,z,u,idle,decoder]
  rfl

def cells (l : List Trial) (i j a b : Bool) :=
  l.countP fun c => ((result c i j).1 == a) && ((result c i j).2 == b)

theorem readout (l : List Trial) (ok : ∀ c ∈ l, Composes c) (i j a b : Bool) :
    cells l i j a b = hits (l.map (fun c => decoder (play c))) i j a b := by
  induction l with
  | nil => rfl
  | cons c l ih =>
    have h := ih (fun d m => ok d (List.mem_cons_of_mem _ m))
    unfold cells hits at *
    rw [List.map_cons,List.countP_cons,List.countP_cons,separate c (ok _ (by simp)),h]

theorem baseline (l : List Strategy) (i j a b : Bool) :
    cells (l.map clean) i j a b = hits l i j a b := by
  rw [readout,List.map_map,show (fun c => decoder (play c)) ∘ clean = id by
    funext w
    have p : play (clean w) = change w := funext (applied _)
    rw [Function.comp_apply,p,decoded]; rfl,List.map_id]
  intro c h
  obtain ⟨w,_,rfl⟩ := List.mem_map.mp h
  exact fixedSupply w

def extra : Nat → List Trial
  | 0 => []
  | n+1 => crossRead false :: crossRead true :: extra n

theorem rest (n : Nat) (i j a b : Bool) :
    cells (extra n) i j a b = if (a ^^ b) == (i && j) then n else 0 := by
  have two : cells [crossRead false,crossRead true] i j a b =
      if (a ^^ b) == (i && j) then 1 else 0 := by
    have v (s : Bool) : result (crossRead s) i j = (s,s ^^ (i && j)) := by
      unfold result
      rw [applied]
      cases i <;> cases j <;> cases s <;> rfl
    simp only [cells,List.countP_cons,List.countP_nil,v]
    revert i j a b
    decide
  induction n with
  | zero => simp [cells,extra]
  | succ n ih =>
    change cells ([crossRead false,crossRead true] ++ extra n) _ _ _ _ = _
    unfold cells at *
    rw [List.countP_append,two,ih]
    split <;> omega

theorem attainable (u v : Int) (pos : 0 < v) (high : 3*v ≤ u) :
    let good := (tickets v.toNat).map clean
    let bad := extra (u-3*v).toNat
    (good.length : Int) = 8*v ∧ (bad.length : Int) = 2*(u-3*v) ∧
    (∀ c ∈ good, Composes c) ∧ (∀ c ∈ bad, ¬ Composes c) ∧
    ∀ i j a b, (cells (good ++ bad) i j a b : Int) =
      count (weights u v (by omega) pos i j) a b := by
  have size (n : Nat) : (extra n).length = 2*n := by
    induction n with
    | zero => rfl
    | succ n ih => simp only [extra,List.length_cons,ih]; omega
  have fail (n : Nat) : ∀ c ∈ extra n, ¬ Composes c := by
    induction n with
    | zero => exact fun _ h => False.elim (List.not_mem_nil h)
    | succ n ih =>
      intro c h
      rcases List.mem_cons.mp h with rfl|h
      · exact fun e => (comparison false).2 (e _ _)
      rcases List.mem_cons.mp h with rfl|h
      · exact fun e => (comparison true).2 (e _ _)
      exact ih _ h
  dsimp only
  refine ⟨?_,?_,?_,fail _,?_⟩
  · rw [List.length_map,SelectionCost.length,Int.natCast_mul,Int.toNat_of_nonneg (by omega)]; rfl
  · rw [size,Int.natCast_mul,Int.toNat_of_nonneg (by omega)]; rfl
  · intro c h
    obtain ⟨w,_,rfl⟩ := List.mem_map.mp h
    exact fixedSupply w
  · intro i j a b
    have add (l k : List Trial) : cells (l ++ k) i j a b =
        cells l i j a b + cells k i j a b := List.countP_append
    rw [add,baseline,histogram,rest]
    cases i <;> cases j <;> cases a <;> cases b <;> simp [count,weights] <;> omega

def table (l : List Trial) : Box := fun i j =>
  ⟨cells l i j false false,cells l i j false true,
    cells l i j true false,cells l i j true true,by
    exact ⟨Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _⟩⟩

theorem measured (l : List Trial) (i j a b : Bool) :
    count (table l i j) a b = cells l i j a b := by cases a <;> cases b <;> rfl

theorem portion (l : List Trial) (ok : ∀ c ∈ l, Composes c)
    (C : Box) (part : Below (table l) C) : LocalPortion C l.length := by
  refine ⟨table l,?_,weaken (l := l.map (fun c => decoder (play c))) ?_
    (by rw [List.length_map]),part⟩
  · intro i j
    clear part
    induction l with
    | nil => rfl
    | cons c l ih =>
      have h := ih (fun d hd => ok d (List.mem_cons_of_mem _ hd))
      unfold Counts.size table cells at h ⊢
      simp only [List.length_cons,List.countP_cons,Int.natCast_add,Int.natCast_succ]
      rcases e : result c i j with ⟨a,b⟩
      cases a <;> cases b <;> simp at h ⊢ <;> omega
  · intro i j a b
    rw [measured,readout _ ok]

theorem necessary (u v : Int) (pos : 0 < v) (high : 3*v ≤ u)
    (l : List Trial) (ok : ∀ c ∈ l, Composes c)
    (part : Below (table l) (weights u v (by omega) pos)) : (l.length : Int) ≤ 8*v :=
  (optimal u v pos high).2.2.2 _ (portion l ok _ part)

end UHM.RecordTrial
