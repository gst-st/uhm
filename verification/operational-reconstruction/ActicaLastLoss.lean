import ActicaRenewalFeedback
set_option autoImplicit false

/-! Exact obstruction for a settled response. Neither a period, nor a
recurrence time, nor a decision procedure for the infinite future is
required. The positive bounded-time construction is in RenewalFeedback. -/
namespace UHM.Source.Feedback

variable {m g : Table} {i j u v : Nat}

/-- A pointwise plateau in the moving frame. Its onset can depend on
both inputs. The limiting table is not assumed homogeneous. -/
def Settles (m g : Table) :=
  ∀ i j, ∃ s, ∀ t, s ≤ t → play m i j (t+1) = g i j + t

def NoLastLoss (m : Table) :=
  ∀ i j s, Tracks m (i+s) (j+s) → Tracks m i j

theorem Local.mono (h : Local m) (ui : i ≤ u) (vj : j ≤ v) (t : Nat) :
    play m i j t ≤ play m u v t := by
  induction t with
  | zero => exact ui
  | succ t ih =>
    rw [play,play]
    exact Nat.le_trans (h.command ih _) (h.signal _ (Nat.add_le_add_right vj t))

theorem Local.self (h : Local m) (i t : Nat) : play m i i t = i+t := by
  induction t with
  | zero => rfl
  | succ t ih => rw [play,ih,h.sync _];omega

theorem Local.first (h : Local m) (i j : Nat) (le : j ≤ i) (t : Nat) :
    play m i j (t+1) ≤ m i j + t := by
  induction t with
  | zero => exact Nat.le_refl _
  | succ t ih =>
    have a := h.mono le (Nat.le_refl j) (t+1)
    rw [h.self] at a
    have b := h.signal (play m i j (t+1)) a
    rw [h.sync _] at b
    rw [play]
    omega

theorem Local.bounds (h : Local m) (settled : Settles m g) (i j : Nat) :
    (j ≤ i → j+1 ≤ g i j ∧ g i j ≤ m i j ∧ m i j ≤ i+1) ∧ j ≤ g i j := by
  obtain ⟨s,res⟩ := settled i j
  have e := res s (Nat.le_refl _)
  constructor
  · intro le
    have a := h.mono le (Nat.le_refl j) (s+1)
    rw [h.self] at a
    have b := h.first i j le s
    have c := h.signal i le
    rw [h.sync _] at c
    exact ⟨by omega,by omega,c⟩
  rw [play] at e
  have := h.retain (play m i j s) (j+s)
  omega

theorem Local.next (h : Local m) (settled : Settles m g) : Local g := by
  have monotone {a b c d : Nat} (l : a ≤ b) (r : c ≤ d) : g a c ≤ g b d := by
    obtain ⟨s,p⟩ := settled a c
    obtain ⟨t,q⟩ := settled b d
    have e := h.mono l r (s+t+1)
    rw [p _ (by omega),q _ (by omega)] at e
    omega
  refine ⟨fun i => ?_,fun i j => (h.bounds settled i j).2,
    fun a x => monotone a (Nat.le_refl x),fun i {_ _} a => monotone (Nat.le_refl i) a⟩
  obtain ⟨s,p⟩ := settled i i
  have e := p s (Nat.le_refl _)
  rw [h.self] at e
  omega

theorem restart (m : Table) (i j s t : Nat) :
    play m i j (s+t) = play m (play m i j s) (j+s) t := by
  induction t with
  | zero => rfl
  | succ t ih => rw [← Nat.add_assoc,play,ih,play,Nat.add_assoc]

theorem Local.instant (h : Local m) (settled : Settles m g) (e : g i j = i+1) :
    m i j = i+1 := by
  rcases Nat.le_total j i with le|le
  · obtain ⟨_,a,b⟩ := (h.bounds settled i j).1 le
    omega
  have a := h.signal i le
  rw [h.sync _] at a
  have r := (h.bounds settled i j).2
  by_cases l : m i j ≤ i+1
  · exact Nat.le_antisymm l a
  obtain ⟨s,p⟩ := settled i j
  have eq := p s (Nat.le_refl _)
  rw [Nat.add_comm s 1,restart] at eq
  have mon := h.mono (show i+2 ≤ play m i j 1 from Nat.lt_of_not_ge l)
    (show i+2 ≤ j+1 by
      by_cases je : i = j
      · subst j;exact False.elim (l (Nat.le_of_eq (h.sync i)))
      omega) s
  rw [h.self] at mon
  omega

theorem Local.tracking (h : Local m) (settled : Settles m g) (i j : Nat) :
    g i j = i+1 ↔ Tracks m i j := by
  obtain ⟨s,p⟩ := settled i j
  constructor
  · intro e
    have same (a : Nat) : play m i j a = i+a → m (i+a) (j+a) = i+a+1 := by
      intro eq
      obtain ⟨z,w⟩ := settled (i+a) (j+a)
      have t := p (a+(s+z)) (by omega)
      rw [show a+(s+z)+1=a+(s+z+1) by omega,restart,eq,w _ (by omega)] at t
      exact h.instant settled (by omega)
    intro a
    apply same
    induction a with
    | zero => rfl
    | succ a ih => rw [play,ih,same a ih];omega
  intro f
  have all (a : Nat) : play m i j a = i+a := by
    induction a with
    | zero => rfl
    | succ a ih => rw [play,ih,f];omega
  have := p s (Nat.le_refl _)
  rw [all] at this
  omega

theorem Tracks.later (h : Tracks m i j) (s : Nat) : Tracks m (i+s) (j+s) := by
  intro a
  rw [Nat.add_assoc,Nat.add_assoc j]
  exact h _

theorem Local.criterion (h : Local m) (settled : Settles m g) :
    NoLastLoss m ↔ ∀ b, 1 < b → Scale g b b := by
  have next := h.next settled
  constructor
  · intro no
    have restore (i j : Nat) : g (i+1) (j+1) = i+1+1 ↔ g i j = i+1 := by
      rw [h.tracking settled,h.tracking settled]
      exact ⟨no i j 1,fun yes => yes.later 1⟩
    have motion : Motion g 1 :=
      ⟨next,by decide,periodic (by decide) restore⟩
    have echo (i j : Nat) : Tracks m (g i j) (j+1) := by
      obtain ⟨s,p⟩ := settled i j
      apply no _ _ s
      intro a
      have e := p (s+a+1) (by omega)
      rw [play,p _ (by omega)] at e
      rw [Nat.add_assoc,Nat.add_assoc (j+1),show j+1+(s+a)=j+(s+a+1) by omega]
      exact e
    have res (i j t : Nat) : play g i j (t+1) = g i j + t := by
      induction t with
      | zero => rfl
      | succ t ih =>
        rw [play,ih,show j+(t+1)=j+1+t by omega]
        exact (h.tracking settled _ _).mpr ((echo i j).later t)
    have fixed : effective g 1 = g := by
      funext i j
      unfold effective
      rw [res,Nat.add_sub_cancel]
    intro b wide
    have a := motion.scale wide
    rwa [fixed] at a
  intro all i j s tail
  have a := (h.tracking settled _ _).mpr tail
  rw [(all 2 (by decide)).translate] at a
  exact (h.tracking settled _ _).mp (by omega)

theorem Local.one_or_all (h : Local m) (settled : Settles m g) :
    (∃ b t, Scale g b t) ↔ NoLastLoss m := by
  constructor
  · rintro ⟨b,t,law⟩ i j s tail
    have a := (h.tracking settled _ _).mpr tail
    rw [law.translate] at a
    exact (h.tracking settled _ _).mp (by omega)
  exact fun no => ⟨2,2,(h.criterion settled).mp no _ (by decide)⟩

end UHM.Source.Feedback
