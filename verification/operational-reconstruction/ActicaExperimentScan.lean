import ActicaExperimentReturn
set_option autoImplicit false

/-! An emergent cyclic coordinate is a tool for the proof. Neither the
coordinate, the period nor a counter appears in the adjacent renewal. -/
namespace UHM.SelfExperiment
open ContactTransport
variable {X : Type} (L : X → X → X)

/-- Sample the physical triple after pairs of complete sweeps. -/
def sample (p : Three X) (n : Nat) := Nat.repeat (sweep L) (2*n) p

/-- A coordinate with the measured reflection law. The period can be
even here. It is derived and odd in the connected thin sector. -/
structure Chart (m : Nat) (c : Int → X) : Prop where
  pos : 0 < m
  eq : ∀ i j, c i = c j ↔ i % (m : Int) = j % (m : Int)
  act : ∀ i j, L (c i) (c j) = c (2*i-j)

variable {L} {m : Nat} {c : Int → X} (h : Chart L m c)
include h
namespace Chart

theorem congr (i j : Int) : c i = c j ↔ (m : Int) ∣ i-j := by
  rw [h.eq,Int.emod_eq_emod_iff_emod_sub_eq_zero,Int.dvd_iff_emod_eq_zero]

theorem twice (r x z : Int) :
    sweep L (sweep L (c r,c x,c z)) =
      (c r,c (x-4*(z-x)),c (z-4*(z-x))) := by
  rw [shape,shape]
  simp only [h.act,Prod.mk.injEq]
  exact ⟨congrArg c (by omega),congrArg c (by omega),congrArg c (by omega)⟩

theorem traverse (r x d : Int) (n : Nat) :
    sample L (c r,c x,c (x+d)) n =
      (c r,c (x-4*d*n),c (x-4*d*n+d)) := by
  induction n with
  | zero => simp [sample,Nat.repeat]
  | succ n ih =>
    unfold sample at *
    rw [Nat.mul_succ,Nat.repeat,Nat.repeat,ih,h.twice,Int.natCast_add,Int.natCast_one,
      Int.mul_add (4*d),Int.mul_one]
    exact congrArg (fun p => (c r,p)) (Prod.ext (congrArg c (by omega)) (congrArg c (by omega)))

theorem half (odd : m % 2 = 1) (i : Int) : ∃ j : Int, c (2*j) = c i := by
  by_cases even : i % 2 = 0
  · exact ⟨i/2,congrArg c (by omega)⟩
  refine ⟨(i+m)/2,(h.congr _ _).mpr ⟨1,?_⟩⟩
  rw [Int.mul_one]
  omega

theorem cancelTwo (odd : m % 2 = 1) (i j : Int) :
    c (2*i) = c (2*j) ↔ c i = c j := by
  rw [h.congr,h.congr,← Int.mul_sub]
  constructor
  · rintro ⟨k,eq⟩
    have split : (m : Int) = 2*(m/2 : Nat)+1 := by omega
    have even : k = 2*((i-j)-((m/2:Nat):Int)*k) := by
      have aux := congrArg (· * k) split
      rw [Int.add_mul,Int.one_mul,Int.mul_assoc] at aux
      omega
    obtain ⟨v,hv⟩ : ∃ v : Int, k = 2*v := ⟨_,even⟩
    rw [hv,← Int.mul_assoc,Int.mul_comm (m : Int) 2,Int.mul_assoc] at eq
    exact ⟨v,by omega⟩
  rintro ⟨k,eq⟩
  exact ⟨2*k,by rw [eq,← Int.mul_assoc,Int.mul_comm 2 (m : Int),Int.mul_assoc]⟩

theorem indices (odd : m % 2 = 1) (n k : Int) :
    c (-2*n) = c (-2*k) ↔ c n = c k := by
  rw [show -2*n=2*(-n) by omega,show -2*k=2*(-k) by omega,h.cancelTwo odd,
    h.congr,h.congr,show -n - -k = -(n-k) by omega]
  exact Int.dvd_neg

/-- One sweep pair changes the second participant by minus two
positions when the spacing is the one fixed by the initial bond. -/
theorem step (r d : Int) (gap : 2*d = m+1) (x : Int) :
    sweep L (sweep L (c r,c x,c (x+d))) =
      (c r,c (x-2),c (x-2+d)) := by
  rw [h.twice]
  refine congrArg (fun p => (c r,p)) (Prod.ext ((h.congr _ _).mpr ⟨-2,?_⟩)
    ((h.congr _ _).mpr ⟨-2,?_⟩)) <;> omega

theorem clock (r d : Int) (gap : 2*d = m+1) (n : Nat) :
    sample L (c r,c 0,c d) n = (c r,c (-2*n),c (-2*n+d)) := by
  induction n with
  | zero => simp [sample,Nat.repeat]
  | succ n ih =>
    unfold sample at *
    rw [Nat.mul_succ,Nat.repeat,Nat.repeat,ih,h.step r d gap,show -2*(n: Int)-2 = -2*↑(n+1) by omega]

end Chart
end UHM.SelfExperiment
