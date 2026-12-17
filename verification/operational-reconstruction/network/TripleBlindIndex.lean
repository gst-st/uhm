import TripleSums
set_option autoImplicit false

/-! Exterior signs for the incidence table. All finite lookup data are
checked against the same triple and pair maps used by the instrument. -/
namespace UHM.Triples.Blind
open Lean.Grind

abbrev Quad := Fin 7 × Fin 7 × Fin 7 × Fin 7
abbrev Five (n : Nat) := Fin n × Fin n × Fin n × Fin n × Fin n

def complement (b : Fin 35) : Quad :=
  #[(3,4,5,6), (2,4,5,6), (2,3,5,6), (2,3,4,6), (2,3,4,5),
    (1,4,5,6), (1,3,5,6), (1,3,4,6), (1,3,4,5), (1,2,5,6),
    (1,2,4,6), (1,2,4,5), (1,2,3,6), (1,2,3,5), (1,2,3,4),
    (0,4,5,6), (0,3,5,6), (0,3,4,6), (0,3,4,5), (0,2,5,6),
    (0,2,4,6), (0,2,4,5), (0,2,3,6), (0,2,3,5), (0,2,3,4),
    (0,1,5,6), (0,1,4,6), (0,1,4,5), (0,1,3,6), (0,1,3,5),
    (0,1,3,4), (0,1,2,6), (0,1,2,5), (0,1,2,4), (0,1,2,3)][b.val]

def outside (e : Fin 21) : Five 7 :=
  #[(2,3,4,5,6), (1,3,4,5,6), (1,2,4,5,6), (1,2,3,5,6), (1,2,3,4,6),
    (1,2,3,4,5), (0,3,4,5,6), (0,2,4,5,6), (0,2,3,5,6), (0,2,3,4,6),
    (0,2,3,4,5), (0,1,4,5,6), (0,1,3,5,6), (0,1,3,4,6), (0,1,3,4,5),
    (0,1,2,5,6), (0,1,2,4,6), (0,1,2,4,5), (0,1,2,3,6), (0,1,2,3,5),
    (0,1,2,3,4)][e.val]

def incident (e : Fin 21) : Five 35 :=
  #[(0,1,2,3,4), (0,5,6,7,8), (1,5,9,10,11), (2,6,9,12,13), (3,7,10,12,14),
    (4,8,11,13,14), (0,15,16,17,18), (1,15,19,20,21), (2,16,19,22,23), (3,17,20,22,24),
    (4,18,21,23,24), (5,15,25,26,27), (6,16,25,28,29), (7,17,26,28,30), (8,18,27,29,30),
    (9,19,25,31,32), (10,20,26,31,33), (11,21,27,32,33), (12,22,28,31,34), (13,23,29,32,34),
    (14,24,30,33,34)][e.val]

def oriented (b : Fin 35) : Fin 7 × Fin 7 × Fin 7 :=
  let t := triple b
  if (t.1.val + t.2.1.val + t.2.2.val) % 2 = 1 then t else (t.2.1,t.1,t.2.2)

def ends (e : Fin 21) : Fin 7 × Fin 7 :=
  let t := pair e
  if (t.1.val + t.2.val) % 2 = 1 then t else (t.2,t.1)

abbrev aligned (b : Fin 35) (x y t : Fin 7) (c : Quad) :=
  (oriented b = (x,y,t) ∨ oriented b = (y,t,x) ∨ oriented b = (t,x,y)) ∧ complement b = c

set_option maxHeartbeats 1500000
set_option maxRecDepth 4096

abbrev orientCert (e : Fin 21) :=
  let x := (ends e).1
  let y := (ends e).2
  let a := (outside e).1
  let b := (outside e).2.1
  let c := (outside e).2.2.1
  let d := (outside e).2.2.2.1
  let f := (outside e).2.2.2.2
  let i := (incident e).1
  let j := (incident e).2.1
  let k := (incident e).2.2.1
  let l := (incident e).2.2.2.1
  let m := (incident e).2.2.2.2
  aligned i x y a (b,c,d,f) ∧ aligned j y x b (a,c,d,f) ∧
  aligned k x y c (a,b,d,f) ∧ aligned l y x d (a,b,c,f) ∧ aligned m x y f (a,b,c,d)

set_option synthInstance.maxSize 8192 in
theorem orientation : ∀ e, orientCert e := by decide

abbrev indexCert (e : Fin 21) :=
  let i := (incident e).1
  let j := (incident e).2.1
  let k := (incident e).2.2.1
  let l := (incident e).2.2.2.1
  let m := (incident e).2.2.2.2
  i ≠ j ∧ i ≠ k ∧ i ≠ l ∧ i ≠ m ∧ j ≠ k ∧ j ≠ l ∧ j ≠ m ∧ k ≠ l ∧ k ≠ m ∧ l ≠ m ∧
  ∀ b, hits e b = true ↔ b = i ∨ b = j ∨ b = k ∨ b = l ∨ b = m

theorem indices : ∀ e, indexCert e := by decide

theorem expand {F : Type} [Field F] (e : Fin 21) (w : Fin 35 → F) :
    pairSum w e = w (incident e).1 + w (incident e).2.1 + w (incident e).2.2.1 +
      w (incident e).2.2.2.1 + w (incident e).2.2.2.2 := by
  let i := (incident e).1
  let j := (incident e).2.1
  let k := (incident e).2.2.1
  let l := (incident e).2.2.2.1
  let m := (incident e).2.2.2.2
  obtain ⟨ij,ik,il,im,jk,jl,jm,kl,km,lm,h⟩ := indices e
  change pairSum w e = w i + w j + w k + w l + w m
  rw [← sum_delta w i, ← sum_delta w j, ← sum_delta w k, ← sum_delta w l, ← sum_delta w m,
    ← sum_add, ← sum_add, ← sum_add, ← sum_add]
  apply sum_eq
  intro b
  simp only [h]
  by_cases bi : b = i
  · subst b; simp [i,j,k,l,m,ij,ik,il,im,Semiring.add_zero]
  by_cases bj : b = j
  · subst b; simp [i,j,k,l,m,Ne.symm ij,jk,jl,jm,Semiring.add_zero,AddCommMonoid.zero_add]
  by_cases bk : b = k
  · subst b; simp [i,j,k,l,m,Ne.symm ik,Ne.symm jk,kl,km,Semiring.add_zero,AddCommMonoid.zero_add]
  by_cases bl : b = l
  · subst b; simp [i,j,k,l,m,Ne.symm il,Ne.symm jl,Ne.symm kl,lm,
      Semiring.add_zero,AddCommMonoid.zero_add]
  change b ≠ (incident e).1 at bi
  change b ≠ (incident e).2.1 at bj
  change b ≠ (incident e).2.2.1 at bk
  change b ≠ (incident e).2.2.2.1 at bl
  simp [i,j,k,l,m,bi,bj,bk,bl,AddCommMonoid.zero_add]

end UHM.Triples.Blind
