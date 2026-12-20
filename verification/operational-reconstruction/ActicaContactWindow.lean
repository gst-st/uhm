import ActicaJointContact
set_option autoImplicit false

/-! Finite trials before a settled law or a recurrence bound is known. -/
namespace UHM.Source.Feedback

variable {m u v : Table} {i j s t : Nat} {a b : Bool}

/-- An unordered observation: the two products do not just reproduce
the private renewals. Neither output role is identified by this test. -/
def Exchange (u v : Table) :=
  ∃ i j, ¬ ((u i j = i+1 ∧ v i j = j+1) ∨ (u i j = j+1 ∧ v i j = i+1))

theorem ClosedRoute.exchange_iff (route : ClosedRoute m u v a b) (h : Local m)
    (auto : Autonomous v) :
    Exchange u v ↔ a = true ∧ b = true := by
  constructor
  · rintro ⟨i,j,bad⟩
    have e := (route.clock auto i j).trans (h.sync _)
    have diag : u i i = i+1 := by
      rcases route i i with eq|eq <;> simpa [h.sync i] using eq.1
    have effect : Influence u := ⟨i,j,i,fun eq => bad (Or.inl ⟨eq.trans diag,e⟩)⟩
    obtain ⟨r,q,_⟩ := route.forced h.sync auto effect
    exact ⟨r,q⟩
  rintro ⟨rfl,rfl⟩
  refine ⟨0,2,?_⟩
  have c := route 0 2
  simp only [ite_true,h.sync 2] at c
  have := h.retain 0 2
  rintro (⟨p,q⟩|⟨p,q⟩) <;> rcases c with ⟨l,r⟩|⟨l,r⟩ <;> omega

def Follows (m : Table) (i j t : Nat) :=
  ∀ r, r < t → m (i+r) (j+r) = i+r+1

theorem follows_run (tr : Follows m i j t) : play m i j t = i+t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [play,ih (fun r lt => tr r (by omega)),tr t (by omega)]
    rfl

/-- Once equal, the channels cannot split. With a one-step separation
there is no third possible response on any surviving prefix. -/
theorem Local.neighbors (h : Local m) (near : i+1 = j ∨ j+1 = i) (t : Nat) :
    play m i j t ≠ j+t ↔ Follows m i j t := by
  refine ⟨?_,fun tr => by rw [follows_run tr];omega⟩
  induction t with
  | zero => exact fun _ r lt => False.elim (Nat.not_lt_zero r lt)
  | succ t ih =>
    intro e
    rw [play] at e
    have prev := ih (fun eq => e (by rw [eq,h.sync _,Nat.add_assoc]))
    rw [follows_run prev] at e
    intro r lt
    rcases Nat.lt_or_ge r t with l|ge
    · exact prev _ l
    rw [show r=t by omega]
    rcases near with a|a
    · have l := h.retain (i+t) (j+t)
      have u := h.command (show i+t ≤ j+t by omega) (j+t)
      rw [h.sync _] at u
      omega
    have l := h.command (show j+t ≤ i+t by omega) (j+t)
    have u := h.signal (i+t) (show j+t ≤ i+t by omega)
    rw [h.sync _] at l u
    omega

def Survives (m : Table) (s t : Nat) :=
  play m s (s+1) t ≠ s+1+t ∨ play m (s+1) s t ≠ s+t

/-- Inspect only the two final states. This does not require measuring
the intermediate steps, a clock period, or a limiting response. -/
theorem Local.window (h : Local m) (seen : Survives m s t)
    (hi : s ≤ i) (hj : s ≤ j) (ui : i ≤ s+t) (uj : j ≤ s+t) :
    Together m i j ↔ i = j := by
  rw [Survives,h.neighbors (Or.inl rfl),h.neighbors (Or.inr rfl)] at seen
  have off {p q : Nat} (hp : s ≤ p) (uq : q ≤ s+t) (lt : p < q)
      (e : Together m p q) : False := by
    rcases seen with slow|fast
    · have a := slow (q-(s+1)) (by omega)
      rw [show s+(q-(s+1))=q-1 by omega,show s+1+(q-(s+1))=q by omega] at a
      have l := h.command (show p ≤ q-1 by omega) q
      rw [e.1] at l
      omega
    have a := fast (p-s) (by omega)
    rw [show s+1+(p-s)=p+1 by omega,show s+(p-s)=p by omega] at a
    have l := h.command (show p+1 ≤ q by omega) p
    rw [e.2] at l
    omega
  constructor
  · intro e
    rcases Nat.lt_trichotomy i j with l|eq|r
    · exact False.elim (off hi uj l e)
    · exact eq
    exact False.elim (off hj ui r ⟨e.2,e.1⟩)
  rintro rfl
  exact ⟨h.sync _,h.sync _⟩

theorem Local.endures (h : Local m) :
    Locked m s ↔ (∀ t, play m s (s+1) t ≠ s+1+t) ∨ (∀ t, play m (s+1) s t ≠ s+t) := by
  have eq (p q : Nat) (near : p+1 = q ∨ q+1 = p) :
      Tracks m p q ↔ ∀ t, play m p q t ≠ q+t := by
    simp only [h.neighbors near]
    exact ⟨fun tr _ r _ => tr r,fun all r => all (r+1) r (Nat.lt_succ_self _)⟩
  exact or_congr (eq _ _ (Or.inl rfl)) (eq _ _ (Or.inr rfl))

end UHM.Source.Feedback
