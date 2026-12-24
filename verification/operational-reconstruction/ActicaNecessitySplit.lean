import ActicaNecessityScale
import ActicaStockFraction
import ActicaNecessityTwin
set_option autoImplicit false

/-! The same subtraction with and without a record of the removed amount. -/
namespace UHM.Necessity
open StockScale
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y Q : Type} [Zero Q] [Add Q]

def Both (u c : Q) (v : Q × Q) := ¬ Fits u v.2 ∧ c+u = v.1+v.2

variable (s : Scale Q) {u b : Q}
include s

theorem project (c z : Q) : (∃ r, Both u c (z,r)) ↔ Band u c z :=
  (withdrawal s).symm

/-- The sum is an invariant of the two ports. The encoding need only
separate states reached from the given preparation. -/
theorem recover (pos : u ≠ 0) (S : System X A I Y) (o : X) (enc : X → Q)
    (sep : ∀ p q, enc (run S p o) = enc (run S q o) → run S p o = run S q o) :
    ∃ D, Reliable S o (fun p => Both u (enc (run S p o))) D := by
  have zero (c : Q) : Both u c (c+u,0) := by
    refine ⟨?_,(s.rightEmpty _).symm⟩
    rintro ⟨r,e⟩
    exact s.positive pos r e.symm
  have eq (p q) (v : Q × Q) (a : Both u (enc (run S p o)) v)
      (d : Both u (enc (run S q o)) v) : run S p o = run S q o := by
    apply sep
    apply s.cancel u
    rw [s.comm u, s.comm u, a.2, d.2]
  apply (feasible _ _ _).mpr
  refine ⟨fun _ => ⟨_,zero _⟩,?_,?_⟩
  · rintro p q ⟨v,a,d⟩ i
    exact congrArg (S.read i) (eq p q v a d)
  rintro v ⟨p,h⟩ a
  refine ⟨(enc (run S (p++[a]) o)+u,0),?_⟩
  intro q k
  rw [append,append,eq p q v h k]
  exact zero _

/-- A tag with only m possible values cannot provide unbounded precision.
For every possible residual at least one of the m values must occur. -/
theorem tagged {T : Type} {n : Nat} (pos : u ≠ 0) (lim : Limit u b n)
    {S : System X A I Y} {o : X} (c : List A → Q) (top : ∀ p, Fits (c p + u) b)
    {R : List A → Q × T → Prop} {D : Device (Q × T) A I Y}
    (h : Reliable S o R D) (tags : List T)
    (all : ∀ p z, Band u (c p) z → ∃ t ∈ tags, R p (z,t))
    (cs : List A) (menu : ∀ a, a ∈ cs) : Size S o (n * tags.length) := by
  let xs := (List.range n).map (fun i => copies u (i+1))
  let cells (l : List Q) := l.flatMap (fun z => tags.map (fun t => (z,t)))
  have len (l : List Q) : (cells l).length = l.length * tags.length := by
    induction l with
    | nil => exact (Nat.zero_mul _).symm
    | cons x l ih =>
      change (tags.map (fun t => (x,t)) ++ cells l).length = (l.length+1)*_
      rw [List.length_append,List.length_map,ih,Nat.succ_mul,Nat.add_comm]
  have hit : Hits R (cells xs) := by
    intro p
    obtain ⟨z,k,v⟩ := marks s pos lim c top p
    obtain ⟨t,l,e⟩ := all p z v
    exact ⟨(z,t),List.mem_flatMap.mpr ⟨z,k,List.mem_map.mpr ⟨t,l,rfl⟩⟩,e⟩
  have a := h.size hit cs menu
  rw [len] at a
  simpa only [xs,List.length_map,List.length_range] using a

omit s in
theorem lostPort (x : Nat) :
    let S := NecessityTwin.instrument none
    let o := FreeLaw.embed x
    let u : Fraction := 1
    (∃ c : List Bool → Fraction, (∀ p, Fits (c p + u) (u+u)) ∧
      ∃ D, Reliable S o (fun p => Both u (c p)) D) ∧ ¬ Admits S o u (u+u) := by
  intro S o u
  have pos : u ≠ 0 := fractionOne_ne_zero
  constructor
  · obtain ⟨f,inj,bound⟩ := boundedFamily
    let enc (z : Nat × Option Nat) := f (z.2.getD 0)
    refine ⟨fun p => enc (run S p o),fun _ => fractionScale.add (bound _) (fractionScale.refl u),
      recover fractionScale pos S o enc ?_⟩
    intro p q
    unfold S o
    rw [NecessityTwin.realize,NecessityTwin.realize]
    exact fun h => congrArg FreeLaw.embed (inj h)
  intro h
  obtain ⟨n,lim⟩ := limit fractionScale pos (u+u)
  obtain ⟨xs,_,cov⟩ := required fractionScale pos lim h [false,true]
    (by intro a; cases a <;> simp)
  exact NecessityTwin.unbounded x ⟨xs,cov⟩

end UHM.Necessity
