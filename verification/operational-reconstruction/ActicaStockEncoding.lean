import ActicaStockCapacity
import ActicaStockBasis
import ActicaTransferCycle
set_option autoImplicit false

/-! An exact code for quantities is derived after the capacity test.
It is never assumed for balance. Equality on amounts is only needed
for the executable search for each multiplicity. -/
namespace UHM.StockEncoding
open StockScale StockCapacity StockPool StockBasis StockCircuit

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat}

private def Next (p : Nat → Prop) (j i : Nat) :=
  j = i+1 ∧ ¬p i ∧ ∃ n, p (i+n)

private theorem finite (p : Nat → Prop) : WellFounded (Next p) := by
  have hit (n i : Nat) (e : p (i+n)) : Acc (Next p) i := by
    induction n generalizing i with
    | zero =>
      rw [Nat.add_zero] at e
      exact .intro _ (fun _ h => False.elim (h.2.1 e))
    | succ n ih =>
      apply Acc.intro
      rintro _ ⟨rfl,_⟩
      exact ih _ (by rwa [Nat.add_right_comm])
  constructor
  intro i
  apply Acc.intro
  rintro j ⟨rfl,b,n,e⟩
  cases n with
  | zero => exact False.elim (b e)
  | succ n => exact hit n _ (by rwa [Nat.add_right_comm])

def count [DecidableEq Q] (u : Q) (g : Generates u) (x : Q) :
    {n : Nat // x = copies u n} :=
  let p := fun i => x = copies u i
  (finite p).fix (C := fun i => (∃ n, p (i+n)) → {n : Nat // p n})
    (fun i further h =>
      if e : x = copies u i then ⟨i,e⟩
      else further (i+1) ⟨rfl,e,h⟩ (by
        obtain ⟨n,a⟩ := h
        cases n with
        | zero => exact False.elim (e a)
        | succ n => exact ⟨n,by rwa [Nat.add_right_comm]⟩))
    0 (by obtain ⟨n,e⟩ := g.2 x; exact ⟨n,by rw [Nat.zero_add]; exact e⟩)

structure Code (Q : Type) [Zero Q] [Add Q] where
  unit : Q
  pos : unit ≠ 0
  read : Q → Nat
  exactRead : ∀ x, x = copies unit (read x)

theorem fromDiscrete [DecidableEq Q] (h : Discrete Q) : Nonempty (Code Q) := by
  obtain ⟨u,g,_⟩ := h
  exact ⟨u,g.1,fun x => (count u g x).val,fun x => (count u g x).property⟩

theorem fromRecord [DecidableEq Q] (s : Scale Q) (test : SplitTest Q)
    (capacity : Bounded Q) : Nonempty (Code Q) :=
  fromDiscrete ((exactCapacity s test).mp capacity)

variable (C : Code Q)
theorem reflects : Function.Injective C.read := by
  intro x y e
  exact (C.exactRead x).trans ((congrArg (copies C.unit) e).trans (C.exactRead y).symm)

theorem order (s : Scale Q) (x y : Q) : Fits x y ↔ C.read x ≤ C.read y := by
  have h := s.copies_order C.pos (C.read x) (C.read y)
  rwa [← C.exactRead,← C.exactRead] at h

theorem add (s : Scale Q) (x y : Q) : C.read (x+y) = C.read x + C.read y := by
  have split (a b : Nat) :
      copies C.unit (a+b) = copies C.unit a + copies C.unit b := by
    induction a with
    | zero => rw [Nat.zero_add,copies,s.empty]
    | succ a ih => rw [Nat.succ_add,copies,ih,copies,s.assoc]
  apply s.copies_injective C.pos
  rw [split,← C.exactRead,← C.exactRead,← C.exactRead]

theorem sumRead (s : Scale Q) (f : Fin d → Q) :
    C.read (total f) = sum (fun i => C.read (f i)) := by
  unfold total sum
  induction List.finRange d with
  | nil => exact s.copies_injective C.pos (C.exactRead 0).symm
  | cons i l ih => rw [List.map_cons,List.sum_cons,add C s,ih]; rfl

def encode (P : Trial X Q d) : Trial X Nat d where
  act := P.act
  send a x i j := C.read (P.send a x i j)
  loss a x i := C.read (P.loss a x i)

def level (V : X → Fin d → Q) (x : X) (i : Fin d) := C.read (V x i)

theorem localIff (s : Scale Q) (P : Trial X Q d) (V : X → Fin d → Q) :
    Local P V ↔ Local (encode C P) (level C V) := by
  have eq (a x i) : debit (encode C P) a x i = C.read (debit P a x i) := by
    unfold debit
    rw [add C s,sumRead C s]
    rfl
  have inc (a x i) : credit (encode C P) a x i = C.read (credit P a x i) := by
    unfold credit
    rw [sumRead C s]
    rfl
  have le (m n : Nat) : Fits m n ↔ m ≤ n :=
    ⟨fun ⟨_,e⟩ => Nat.le.intro e.symm,Nat.exists_eq_add_of_le⟩
  unfold Local
  simp only [eq,inc,level,le,order C s,← add C s,(reflects C).eq_iff]
  rfl

end UHM.StockEncoding
