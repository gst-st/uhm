import ActicaPersistentCuts
set_option autoImplicit false

/-! A test on adjacent replies. The relation E forgets precisely those
differences which are lost after a finite number of return generations.
This part needs just the fixed point law, not a quotient implementation. -/
namespace UHM.ReturnOrbit

variable {X : Type}

def Repeats (E : X → X → Prop) (q : Nat → X) :=
  ∃ t p : Nat, 0 < p ∧ ∀ i, t ≤ i → E (q i) (q (i+p))

def Follows (E : X → X → Prop) (q : Nat → X) :=
  ∀ i j, E (q i) (q j) → E (q (i+1)) (q (j+1))

variable {l r : X → X} {E : X → X → Prop} {q : Nat → X}

structure Returns (l r : X → X) (E : X → X → Prop) (q : Nat → X) : Prop where
  eqv : Equivalence E
  left : ∀ i, q (2*i+1) = l (q i)
  right : ∀ i, q (2*i+2) = r (q i)
  stable : ∀ x y, E x y ↔ E (l x) (l y) ∧ E (r x) (r y)

variable (H : Returns l r E q)
include H

private theorem pair (i j : Nat) :
    E (q i) (q j) ↔ E (q (2*i+1)) (q (2*j+1)) ∧ E (q (2*i+2)) (q (2*j+2)) := by
  rw [H.left,H.left,H.right,H.right,H.stable]

/-- Any eventual period already holds from the root, modulo E. -/
theorem pure {t p : Nat} (h : ∀ i, t ≤ i → E (q i) (q (i+p))) :
    ∀ i, E (q i) (q (i+p)) := by
  induction t with
  | zero => exact fun i => h i (Nat.zero_le _)
  | succ t ih =>
    apply ih
    intro i ge
    have twice (k : Nat) (hk : t+1 ≤ k) : E (q k) (q (k+p+p)) :=
      H.eqv.trans (h _ hk) (h _ (by omega))
    rw [pair H,show 2*(i+p)+1 = 2*i+1+p+p by omega,
      show 2*(i+p)+2 = 2*i+2+p+p by omega]
    exact ⟨twice _ (by omega),twice _ (by omega)⟩

theorem odd {p : Nat} (hp : 0 < p) (per : ∀ i, E (q i) (q (i+p))) :
    ∃ k : Nat, k % 2 = 1 ∧ (∀ i, E (q i) (q (i+k))) := by
  induction p using Nat.strongRecOn with
  | ind p ih =>
    by_cases even : p % 2 = 0
    · apply ih (p/2) (by omega) (by omega)
      intro i
      rw [pair H,show 2*(i+p/2)+1 = 2*i+1+p by omega,
        show 2*(i+p/2)+2 = 2*i+2+p by omega]
      exact ⟨per _,per _⟩
    exact ⟨p,by omega,per⟩

/-- With an odd period, every position has an equivalent realization
as a left child. Walk backwards in both histories through those parents.
A repeated pair and forward transport give equality one level earlier. -/
theorem deterministic (xs : List X) (full : ∀ x, x ∈ xs)
    (h : Repeats E q) : Follows E q := by
  obtain ⟨_,_,pos,tail⟩ := h
  obtain ⟨p,hp,per⟩ := odd H pos (pure H tail)
  let parent (i : Nat) := if i%2 = 1 then i/2 else (i+p)/2
  have lift (i) : E (q i) (q (2*parent i+1)) ∧ E (q (i+1)) (q (2*parent i+2)) := by
    unfold parent
    split
    · rw [show 2*(i/2)+1=i by omega,show 2*(i/2)+2=i+1 by omega]
      exact ⟨H.eqv.refl _,H.eqv.refl _⟩
    rw [show 2*((i+p)/2)+1=i+p by omega,show 2*((i+p)/2)+2=i+1+p by omega]
    exact ⟨per _,per _⟩
  let ancestor (i k : Nat) := q (Nat.repeat parent k i)
  have down (i k) : E (ancestor i k) (l (ancestor i (k+1))) := by
    have e := (lift (Nat.repeat parent k i)).1
    rw [H.left] at e
    exact e
  have pull (i j a b k : Nat) (e : E (ancestor i (a+k)) (ancestor j (b+k))) :
      E (ancestor i a) (ancestor j b) := by
    induction k with
    | zero => exact e
    | succ k ih =>
      exact ih (H.eqv.trans (down i (a+k)) (H.eqv.trans ((H.stable _ _).mp e).1
        (H.eqv.symm (down j (b+k)))))
  intro i j same
  let states := xs.flatMap fun x => xs.map fun y => (x,y)
  let ab (k : Nat) := (ancestor i k,ancestor j k)
  have mem (k : Nat) : ab k ∈ states :=
    List.mem_flatMap.mpr ⟨_,full _,List.mem_map.mpr ⟨_,full _,rfl⟩⟩
  obtain ⟨a,b,lt,_,eq⟩ := PersistentCuts.collision states mem
  obtain ⟨d,hd⟩ := Nat.exists_eq_add_of_le lt
  have ret (x) (e : ancestor x a = ancestor x (a+b)) : E (q x) (ancestor x (1+d)) := by
    apply pull x x 0 (1+d) a
    rw [Nat.zero_add,show 1+d+a = a+b by omega,e]
    exact H.eqv.refl _
  have one : E (ancestor i 1) (ancestor j 1) := by
    apply pull i j 1 1 d
    exact H.eqv.trans (H.eqv.symm (ret i (congrArg Prod.fst eq)))
      (H.eqv.trans same (ret j (congrArg Prod.snd eq)))
  have child := ((pair H (parent i) (parent j)).mp one).2
  exact H.eqv.trans (lift i).2 (H.eqv.trans child (H.eqv.symm (lift j).2))

end UHM.ReturnOrbit
