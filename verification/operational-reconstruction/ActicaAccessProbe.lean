import ActicaStockCapacity
set_option autoImplicit false

/-! Repeated withdrawals with no replenishment during the trial.
A positive stock is live if it can fund at least one allowed draw.
This can be tested without postulating a query for each amount. -/
namespace UHM.AccessProbe
open StockScale
variable {Q : Type} [Zero Q] [Add Q] (menu : Q → Prop) (b : Q)

def Live := ∀ x, x ≠ 0 → Fits x b → ∃ u, menu u ∧ u ≠ 0 ∧ Fits u x

def Separates := ∀ x r, r ≠ 0 → Fits (x+r) b →
  ∃ u n, menu u ∧ u ≠ 0 ∧ ¬ Fits (copies u n) x ∧ Fits (copies u n) (x+r)

/-- Each success removes exactly the requested portion. -/
inductive Paid (u : Q) : Nat → Q → Prop
  | done (x) : Paid u 0 x
  | more {n x y} : x = u+y → Paid u n y → Paid u (n+1) x

variable (s : Scale Q)
include s

theorem exactRun (u x : Q) (n : Nat) : Paid u n x ↔ Fits (copies u n) x := by
  induction n generalizing x with
  | zero => exact ⟨fun _ => ⟨x,(s.empty _).symm⟩,fun _ => .done _⟩
  | succ n ih =>
    constructor
    · intro h
      cases h with
      | more e p =>
        obtain ⟨t,f⟩ := (ih _).mp p
        exact ⟨t,by rw [copies,s.assoc,e,f]⟩
    rintro ⟨t,rfl⟩
    exact .more (s.assoc _ _ _) ((ih _).mpr ⟨t,rfl⟩)

/-- A constructively located first refusal. -/
theorem boundary (u : Q) (pos : u ≠ 0) (x : Q) :
    ∃ n, Fits (copies u n) x ∧ ¬ Fits (copies u (n+1)) x := by
  obtain ⟨k,stop⟩ := s.arch u pos x
  induction k generalizing x with
  | zero => exact False.elim (stop ⟨_,(s.empty x).symm⟩)
  | succ k ih =>
    have split : Fits u x ∨ ¬ Fits u x := by
      rcases s.compare u x with a|⟨r,e⟩
      · exact .inl a
      rcases s.zeroTest r with rfl|p
      · exact .inl ⟨0,by rw [e,s.rightEmpty,s.rightEmpty]⟩
      apply Or.inr
      intro q
      have eq := s.antisymm q ⟨r,e⟩
      exact p (s.cancel x _ _ (e.symm.trans (eq.trans (s.rightEmpty x).symm)))
    rcases split with ⟨t,rfl⟩|bad
    · obtain ⟨n,h,f⟩ := ih t (fun a => stop (s.add (s.refl _) a))
      exact ⟨n+1,s.add (s.refl _) h,fun a => f (s.subtract a)⟩
    exact ⟨0,⟨_,(s.empty _).symm⟩,by rw [copies,copies,s.rightEmpty]; exact bad⟩

theorem liveIff : Live menu b ↔ Separates menu b := by
  constructor
  · intro h x r p cap
    have sub : Fits r (x+r) := by rw [s.comm]; exact s.left _ _
    obtain ⟨u,m,pos,f⟩ := h r p (s.trans sub cap)
    obtain ⟨n,hx,stop⟩ := boundary s u pos x
    exact ⟨u,n+1,m,pos,stop,by rw [copies,s.comm]; exact s.add hx f⟩
  intro h r p cap
  obtain ⟨u,n,m,pos,bad,f⟩ := h 0 r p (by rwa [s.empty])
  rw [s.empty] at f
  cases n with
  | zero => exact False.elim (bad (s.refl 0))
  | succ n => exact ⟨u,m,pos,s.trans (s.left _ _) f⟩

theorem identifies (live : Live menu b) {x y : Q} (px : Fits x b) (py : Fits y b)
    (same : ∀ u, menu u → ∀ n, Paid u n x ↔ Paid u n y) : x = y := by
  have le (a c : Q) (h : Fits a c) (cap : Fits c b)
      (test : ∀ u, menu u → ∀ n, Paid u n c → Paid u n a) : a = c := by
    obtain ⟨r,rfl⟩ := h
    rcases s.zeroTest r with rfl|p
    · exact (s.rightEmpty _).symm
    obtain ⟨u,n,m,_,bad,f⟩ := (liveIff menu b s).mp live a r p cap
    exact False.elim (bad ((exactRun s u a n).mp (test u m n ((exactRun s _ _ _).mpr f))))
  rcases s.compare x y with h|h
  · exact le _ _ h py (fun u m n => (same u m n).mpr)
  exact (le _ _ h px (fun u m n => (same u m n).mp)).symm

/-- Even one nonzero preparation interval suffices. No decision
procedure for arbitrary splitting is needed for this menu theorem. -/
theorem finiteIff (p : b ≠ 0) :
    (∃ xs : List Q, (∀ u ∈ xs, u ≠ 0) ∧ Separates (· ∈ xs) b) ↔ Discrete Q := by
  constructor
  · rintro ⟨xs,positive,h⟩
    have live := (liveIff _ _ s).mpr h
    obtain ⟨u,pos,_,lo⟩ := s.minimum xs b p positive
    apply s.generate pos
    intro y py
    rcases s.compare y b with small|large
    · obtain ⟨a,m,_,f⟩ := live y py small
      exact s.trans (lo _ (.tail _ m)) f
    exact s.trans (lo _ (.head _)) large
  rintro ⟨u,g,_⟩
  refine ⟨[u],fun a m => (List.mem_singleton.mp m).symm ▸ g.1,(liveIff _ _ s).mp ?_⟩
  intro x q _
  obtain ⟨n,rfl⟩ := g.2 x
  cases n with
  | zero => exact False.elim (q rfl)
  | succ n => exact ⟨u,.head _,g.1,⟨_,rfl⟩⟩

end UHM.AccessProbe
