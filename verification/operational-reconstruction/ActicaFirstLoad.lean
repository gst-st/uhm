import ActicaJointStock
set_option autoImplicit false

namespace UHM.Work
variable {X : Type} {T S : Menu X} {E : X → Nat}

/-- Equality means the old optimum is attained, not just bounded.
S may add any controls. No finite-state hypothesis is needed. -/
def exactReserve (T : Menu X) (E : X → Nat) :=
  store T E ∧ ∀ x, ∃ y w c n, Route T x y w c n ∧ E x + c = w

def extendsMenu (T S : Menu X) := ∀ x e, e ∈ T x → e ∈ S x

theorem embed {x y : X} {w c n : Nat} (more : extendsMenu T S)
    (p : Route T x y w c n) : Route S x y w c n := by
  induction p with
  | stop => exact .stop _
  | take he _ ih => exact .take (more _ _ he) ih

/-- Sharp activation criterion. Necessity appends an *old* optimal
continuation to the violating edge. Sufficiency works at all horizons. -/
theorem opening (exactE : exactReserve T E) (more : extendsMenu T S) :
    (∃ x y w c n, Route S x y w c n ∧ E x + c < w) ↔
    ∃ x, ∃ e ∈ S x, e ∉ T x ∧ e.supplied + E x < e.out + E e.dst := by
  constructor
  · rintro ⟨x,y,w,c,n,route,gain⟩
    induction route with
    | stop => exact False.elim (by omega)
    | @take x y w c n e he _ ih =>
      rcases Nat.lt_or_ge (e.supplied + E x) (e.out + E e.dst) with h|h
      · exact ⟨x,e,he,fun old => Nat.not_lt_of_ge (exactE.1 x e old) h,h⟩
      exact ih (by omega)
  rintro ⟨x,e,he,_,gain⟩
  obtain ⟨y,w,c,n,p,eq⟩ := exactE.2 e.dst
  exact ⟨x,y,_,_,_,.take he (embed more p),by omega⟩

/-- An extra choice can invalidate the autonomous inference from a
withdrawal to a bounded past. The agent may wait forever before acting. -/
def delayed (x : Bool) : List (Offer Bool) :=
  if x then [⟨true,0,0⟩,⟨false,1,0⟩] else [⟨false,0,0⟩]

theorem incompatible_clocks :
    store delayed Bool.toNat ∧ (∀ n, Route delayed true true 0 0 n) ∧
    Route delayed true false 1 0 1 ∧ ⟨true,0,0⟩ ∈ delayed true := by
  refine ⟨?_,?_,.take (e := ⟨false,1,0⟩) (by simp [delayed]) (.stop _),by simp [delayed]⟩
  · intro x e he
    cases x <;> simp [delayed] at he <;> first
      | subst e; decide
      | rcases he with rfl|rfl <;> decide
  intro n
  induction n with
  | zero => exact .stop _
  | succ n ih => exact .take (e := ⟨true,0,0⟩) (by simp [delayed]) ih

namespace JointStock
open OperationalNetwork.Inquiry CarrierLoop

def isolated (p : Pair) := Port.capacity (p.1,false) + Port.capacity (p.2,false)

/-- The complete gap relative to two separate optimal extractions.
Most of it comes from releasing a saturated component. -/
theorem gap (p : Pair) :
    isolated p ≤ reserve p ∧ reserve p ≤ isolated p + 5 ∧
    (isolated p < reserve p ↔
      charge p < 10 ∧
        ((0 < mass p.1 ∧ 0 < mass p.2) ∨ mass p.1 = 5 ∨ mass p.2 = 5)) := by
  have bound (x : Row) : mass x ≤ 5 := by
    rcases x with ⟨a,b,c,d,e⟩
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide
  have cases6 : ∀ a b : Fin 6,
      let m := a.val + b.val
      let one := fun n : Nat => if n = 5 then 0 else n-1
      let s := one a.val + one b.val
      let r := if m = 10 then 0 else m-1
      s ≤ r ∧ r ≤ s+5 ∧
        (s < r ↔ m < 10 ∧ ((0 < a.val ∧ 0 < b.val) ∨ a.val = 5 ∨ b.val = 5)) := by
    decide +kernel
  unfold isolated reserve charge
  rw [Port.vacant,Port.vacant]
  exact cases6 ⟨_,Nat.lt_succ_of_le (bound p.1)⟩ ⟨_,Nat.lt_succ_of_le (bound p.2)⟩

theorem sharp :
    isolated (full,single) = 0 ∧ reserve (full,single) = 5 ∧
    ∃ q n, Route table (full,single) q 5 0 n ∧ n ≤ 40 :=
  ⟨by unfold isolated; rw [Port.vacant,Port.vacant]; rfl,rfl,(optimum _).1⟩

end JointStock
end UHM.Work
