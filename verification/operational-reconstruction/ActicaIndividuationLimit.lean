import ActicaIndividuationAgent
set_option autoImplicit false

namespace UHM.IndividuationBus
/-- No fixed gain, policy or memory bound. An admissible emission leaves
a quiescent peer at rest. The two raw contributions can vary at each step. -/
def Quiet (m n : Nat) (w : List Phases) :=
  ∀ q ∈ w, (0+q.1)%n = 0 ∧ (0+q.2)%m = 0

def deliver (m n : Nat) (x : Phases) : List Phases → Phases
  | [] => x
  | (a,b)::w => deliver m n ((x.1+(a+b))%m,(x.2+(a+b))%n) w

theorem invariant (m n : Nat) (x : Phases) (w : List Phases) (h : Quiet m n w) :
    let g := Nat.gcd m n
    (deliver m n x w).1 % g = x.1 % g ∧ (deliver m n x w).2 % g = x.2 % g := by
  induction w generalizing x with
  | nil => exact ⟨rfl,rfl⟩
  | cons q w ih =>
    rcases q with ⟨a,b⟩
    have ⟨l,r⟩ := h (a,b) (.head _)
    simp only [Nat.zero_add] at l r
    have d : Nat.gcd m n ∣ a+b := Nat.dvd_add
      (Nat.dvd_trans (Nat.gcd_dvd_right _ _) (Nat.dvd_of_mod_eq_zero l))
      (Nat.dvd_trans (Nat.gcd_dvd_left _ _) (Nat.dvd_of_mod_eq_zero r))
    obtain ⟨k,e⟩ := d
    have pair := ih ((x.1+(a+b))%m,(x.2+(a+b))%n) (fun q v => h q (.tail _ v))
    dsimp only at pair
    rw [Nat.mod_mod_of_dvd _ (Nat.gcd_dvd_left m n),
      Nat.mod_mod_of_dvd _ (Nat.gcd_dvd_right m n),e,
      Nat.add_mul_mod_self_left,Nat.add_mul_mod_self_left] at pair
    rw [deliver,e]
    exact pair

/-- Every admissible pair of residue classes is realized in a single
aggregate packet. This is an existence statement about interventions. -/
theorem exactReach (m n : Nat) (pm : 0 < m) (pn : 0 < n) (x y : Phases)
    (vx : valid (tune m n) x) (vy : valid (tune m n) y) :
    (∃ w, Quiet m n w ∧ deliver m n x w = y) ↔
    x.1 % Nat.gcd m n = y.1 % Nat.gcd m n ∧ x.2 % Nat.gcd m n = y.2 % Nat.gcd m n := by
  constructor
  · rintro ⟨w,h,rfl⟩
    have v := invariant m n x w h
    exact ⟨v.1.symm,v.2.symm⟩
  rintro ⟨a,b⟩
  have sil := privateTune m n
  rw [residual] at vx vy sil
  obtain ⟨i,_,l⟩ := (possible ⟨m,n⟩ pm pn _ _ vx.1 vy.1).mpr a
  rw [Nat.gcd_comm] at b
  obtain ⟨j,_,r⟩ := (possible ⟨n,m⟩ pn pm _ _ vx.2 vy.2).mpr b
  refine ⟨[(n*i,m*j)],?_,(sil x i j).trans (Prod.ext l r)⟩
  intro q v
  cases List.mem_singleton.mp v
  simp only [Nat.zero_add,Nat.mul_mod_right,and_self]

/-- If even a single private unit correction is impossible, no encoding
of an arbitrary adaptive schedule by silent emissions can do better. -/
theorem obstruction (m n : Nat) (bad : Nat.gcd m n ≠ 1)
    (w : List Phases) (h : Quiet m n w) : deliver m n (1,0) w ≠ (0,0) := by
  intro eq
  have v := (invariant m n (1,0) w h).1
  rw [eq] at v
  exact bad (Nat.eq_one_of_dvd_one (Nat.dvd_of_mod_eq_zero (v.symm.trans (Nat.zero_mod _))))

end UHM.IndividuationBus
