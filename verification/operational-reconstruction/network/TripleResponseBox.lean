import TripleSchurBox

/-! Raw observations and their derivatives on the two normalized simplices.
A sparse fold is evaluated only on incident triples. Its real result below
is the original full response on the 35-dimensional space. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Signal
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

def stepAt (k : Fin 6) (i : Fin 7) : F :=
  if i.val = 6 then -1 else if i.val = k.val then 1 else 0

def coeff (p : Fin 7 → F) (e : Fin 21) (t : Fin 35) :=
  p (pair e).1 * p (pair e).2 * (mass p t)⁻¹

def first (p : Fin 7 → F) (e : Fin 21) (t : Fin 35) (k : Fin 6) :=
  let i := (pair e).1
  let j := (pair e).2
  (stepAt k i * p j + stepAt k j * p i - coeff p e t * mass (stepAt k) t) * (mass p t)⁻¹

def second (p : Fin 7 → F) (e : Fin 21) (t : Fin 35) (k l : Fin 6) :=
  let part := fun r s => stepAt r (pair e).1 * stepAt s (pair e).2 -
      first p e t r * mass (stepAt s) t
  (part k l + part l k) * (mass p t)⁻¹

/-- Expose exactly the expression under the map in terms. -/
def entry (p : Vector B 7) (e : Fin 21) (t : Fin 35) : Term :=
  let i := (pair e).1
  let j := (pair e).2
  let inv := (mass (fun k => p[k]) t).inv
  let f := p[i]*p[j]*inv
  let s := Vector.ofFn fun k : Fin 6 => mass (delta k) t
  let df := Vector.ofFn fun k : Fin 6 =>
    (delta k i*p[j] + delta k j*p[i] - f*s[k])*inv
  let part := fun k l => delta k i * delta l j - df[k.val]*s[l.val]
  ⟨t,f,df,make fun k l => (part k l + part l k)*inv⟩

theorem terms_eq (p : Vector B 7) (e : Fin 21) :
    terms p e = ((List.finRange 35).filter (hits e)).map (entry p e) := rfl

def Represents (p : Vector B 7) (v : Fin 7 → F) : Prop :=
  (∀ i : Fin 7, p[i].Encloses (v i)) ∧ ∀ i : Fin 7, p[i].r < p[i].m

variable {p : Vector B 7} {v : Fin 7 → F}

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem delta_box (k : Fin 6) (i : Fin 7) : (delta k i).Encloses (stepAt k i : F) := by
  unfold delta stepAt
  split
  · exact one_box.neg
  split
  · exact one_box
  exact zero_box

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem mass_box {b : Fin 7 → B} (h : ∀ i, (b i).Encloses (v i)) (t : Fin 35) :
    (mass b t).Encloses (mass v t) := ((h _).add (h _)).add (h _)

private theorem lookup {n : Nat} {A : Type} (f : Fin n → A) (i : Fin n) :
    (Vector.ofFn f)[i] = f i := vector_lookup f i

theorem entry_box (h : Represents p v) (e : Fin 21) (t : Fin 35) :
    let a := entry p e t
    a.val.Encloses (coeff v e t) ∧
    (∀ k : Fin 6, a.d[k].Encloses (first v e t k)) ∧
    (∀ k l : Fin 6, a.dd[k][l].Encloses (second v e t k l)) := by
  let i := (pair e).1
  let j := (pair e).2
  have pos : 0 < (mass (fun k => p[k]) t).m - (mass (fun k => p[k]) t).r := by
    exact by
      unfold mass
      generalize triple t = u
      obtain ⟨r,s,k⟩ := u
      change 0 < p[r].m+p[s].m+p[k].m-(p[r].r+p[s].r+p[k].r)
      have := h.2 r
      have := h.2 s
      have := h.2 k
      omega
  have iv := (mass_box (b := fun k => p[k]) h.1 t).inv pos
  have fv := ((h.1 i).mul (h.1 j)).mul iv
  have ds (k : Fin 6) := mass_box (delta_box (F := F) k) t
  have df (k : Fin 6) : (entry p e t).d[k].Encloses (first v e t k) := by
    simp only [entry, lookup, vector_lookup]
    exact ((((delta_box k i).mul (h.1 j)).add ((delta_box k j).mul (h.1 i))).sub
      (fv.mul (ds k))).mul iv
  refine ⟨fv,df,?_⟩
  intro k l
  have dp (r s : Fin 6) := ((delta_box (F := F) r i).mul (delta_box s j)).sub
    ((df r).mul (ds s))
  simp only [entry, make, lookup, vector_lookup] at dp ⊢
  exact ((dp k l).add (dp l k)).mul iv

end UHM.Triples.Enclosure.Signal
