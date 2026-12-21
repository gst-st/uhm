import ActicaCriterionRule
set_option autoImplicit false

namespace UHM.Criterion

def orbit (n : Nat) := Nat.repeat step n []

theorem alive (n : Nat) : valid (orbit n) ∧ (orbit n).length = n := by
  induction n with
  | zero => exact ⟨trivial,rfl⟩
  | succ n ih =>
    change valid (step (orbit n)) ∧ (step (orbit n)).length = n+1
    obtain ⟨a,le,e⟩ := supply ih.1
    rw [e,List.length_cons]
    exact ⟨(novel ih.1 le).1,congrArg Nat.succ ih.2⟩

theorem progress (n : Nat) :
    (∃ x y, can (orbit (n+1)) x y ∧ ¬ can (orbit n) x y) ∧
    ∀ p q, can (orbit n) p q → can (orbit (n+1)) p q := by
  have ok := (alive n).1
  obtain ⟨a,le,e⟩ := supply ok
  have w := (novel ok le).2
  change (∃ x y, can (step (orbit n)) x y ∧ ¬ can (orbit n) x y) ∧
    ∀ p q, can (orbit n) p q → can (step (orbit n)) p q
  rw [e]
  exact ⟨⟨_,_,w.1,w.2.1⟩,w.2.2⟩

private theorem start (n : Nat) (r : Book) :
    Nat.repeat step (n+1) r = Nat.repeat step n (step r) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg step ih

theorem traverse {x y : Nat} {d : Bool} {r : Book}
    (ok : valid ((x,y)::r)) (run : 0 < x → directed d x y r) :
    Nat.repeat step x (view d ((x,y)::r)) =
      view d (wave x y ++ (x,y)::r) := by
  induction x generalizing y r with
  | zero => rfl
  | succ x ih =>
    rw [start,advances ok (run (Nat.zero_lt_succ _)),wave,List.append_assoc,
      List.singleton_append]
    have size : x+1+y = r.length := ok.1
    have good : valid ((x,y+2)::(x+1,y)::r) :=
      ⟨show x+(y+2) = r.length+1 by omega,ok⟩
    apply ih good
    intro pos
    cases x with
    | zero => exact False.elim (Nat.lt_irrefl _ pos)
    | succ x => exact same_direction d x y r

theorem head (x y : Nat) (r : Book) :
    ∃ t, wave x y ++ (x,y)::r = (0,2*x+y)::t := by
  induction x generalizing y r with
  | zero => exact ⟨r,by simp [wave]⟩
  | succ x ih =>
    rw [wave,List.append_assoc,List.singleton_append,show 2*(x+1)+y = 2*x+(y+2) by omega]
    exact ih (y+2) ((x+1,y)::r)

theorem add_steps (i j : Nat) : orbit (i+j) = Nat.repeat step j (orbit i) := by
  induction j with
  | zero => rfl
  | succ j ih => exact congrArg step ih

/-- At a turning point, coordinate one is cheaper in the local view.
d exchanges the coordinates of the proof only. step never swaps memory. -/
def endpoint (m : Nat) (d : Bool) :=
  ∃ t, orbit (m+1) = view d ((m,0)::t) ∧ valid ((m,0)::t) ∧
    plane (mirror ((m,0)::t)) m

theorem initial : endpoint 1 true := by
  refine ⟨[(0,0)],rfl,⟨rfl,rfl,trivial⟩,?_⟩
  intro p q
  constructor
  · rintro ⟨e,mem,l,k⟩
    change e ∈ [(0,1),(0,0)] at mem
    rcases List.mem_cons.mp mem with a|b
    · subst e
      change p ≤ 0 at l
      change q ≤ 1 at k
      omega
    have eq := List.mem_singleton.mp b
    subst e
    change p ≤ 0 at l
    change q ≤ 0 at k
    omega
  intro le
  exact ⟨(0,1),List.mem_cons_self,show p ≤ 0 by omega,show q ≤ 1 by omega⟩

theorem reverse {m : Nat} {d : Bool} (old : endpoint m d) (pos : 0 < m) :
    endpoint (2*m) (!d) := by
  obtain ⟨r,e,ok,_⟩ := old
  have dir : directed d m 0 r := by
    cases m
    · exact False.elim (Nat.lt_irrefl _ pos)
    exact axis _ _ _
  have h : orbit (2*m+1) = view d (finish m r) := by
    rw [show 2*m+1 = m+1+m by omega,add_steps,e,traverse ok (fun _ => dir)]
    rfl
  obtain ⟨t,mem⟩ := head m 0 r
  have eq : mirror (finish m r) = (2*m,0)::mirror t := by
    rw [finish,mem]; rfl
  refine ⟨mirror t,?_,?_,?_⟩
  · rw [h,exchange d,eq]
  · rw [← eq]
    exact mirrored (history ok)
  rw [← eq,twice]
  exact geometry ok

theorem recurring (k : Nat) :
    endpoint (2^k) (Nat.repeat Bool.not k true) := by
  induction k with
  | zero => exact initial
  | succ k ih =>
    rw [Nat.pow_succ,Nat.mul_comm]
    exact reverse ih (Nat.pow_pos (by decide))

end UHM.Criterion
