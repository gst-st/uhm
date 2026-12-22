import ActicaContactTransfer
set_option autoImplicit false

/-! Retain the working routes. Each new signal enters a spare device
once. Prior routes see a common probe, never an input label. Extra
material and a gate for insertion are explicit assumptions. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type}

def lit : List (Bool × Bool) → Bool
  | [] => false
  | r::rs => r.1 || r.2 || lit rs

variable (L : X → X → X) (lamp : X → Bool)
def report (p : List (Device X)) (z : X) := p.map (fun s => ports L lamp s z)

structure Trial (X : Type) where
  signal : X
  spare : Device X
  pauses : List Pause

variable (a b : X)
def add (p : List (Device X)) (t : Trial X) :=
  let s := start L a b t.signal t.spare
  if lit (report L lamp p (effect L s.trace a)) then p
  else
    let u := run L lamp a s t.pauses
    if hit L lamp a u then u::p else p

def train (p : List (Device X)) (ts : List (Trial X)) := ts.foldl (add L lamp a b) p

def Covered (p : List (Device X)) (x : X) :=
  lit (report L lamp p (L x (L a a))) = true

variable {L} {p : List (Device X)} {z w : X}

theorem dark (p : List (Device X))
    (u : lit (report L lamp p z) = false) (v : lit (report L lamp p w) = false) :
    report L lamp p z = report L lamp p w := by
  induction p with
  | nil => rfl
  | cons s p ih =>
    simp only [report,List.map_cons,lit,Bool.or_eq_false_iff] at u v
    have e := Prod.ext (u.1.1.trans v.1.1.symm) (u.1.2.trans v.1.2.symm)
    have joined := congr (congrArg List.cons e) (ih u.2 v.2)
    exact joined

theorem persists (ts : List (Trial X)) (p : List (Device X))
    (h : Covered L lamp a p z) : Covered L lamp a (train L lamp a b p ts) z := by
  induction ts generalizing p with
  | nil => exact h
  | cons t ts ih =>
    apply ih
    unfold add
    dsimp only
    split
    · exact h
    · split
      · unfold Covered
        rw [report,List.map_cons,lit,Bool.or_eq_true]
        exact .inr h
      · exact h

theorem noLoss (ts : List (Trial X)) (p : List (Device X))
    (h : report L lamp p z ≠ report L lamp p w) :
    report L lamp (train L lamp a b p ts) z ≠ report L lamp (train L lamp a b p ts) w := by
  induction ts generalizing p with
  | nil => exact h
  | cons t ts ih =>
    apply ih
    unfold add
    dsimp only
    split
    · exact h
    · split
      · exact fun e => h (List.cons.inj e).2
      · exact h

variable (law : Law L)
include law

/-- The same probe may be taken from just one fresh trace. -/
theorem shared (s : Device X) (x : X) :
    test L lamp a s x = ports L lamp s (L x (L a a)) := by
  exact congrArg (fun f : X → X => ports L lamp s (f a)) (formed law.consistency s.trace a x 0).2

theorem stablePanel (p : List (Device X)) (d : Device X → Pause) (z : X) :
    report L lamp (p.map (fun s => idle L s (d s))) z = report L lamp p z := by
  simp only [report,List.map_map,Function.comp_def,ports,idle,stable law.consistency]

theorem learns (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    (t : Trial X) (enough : Covers lamp (L b ∘ L a) (L t.signal (L a a)) t.pauses.length)
    (p : List (Device X)) : Covered L lamp a (add L lamp a b p t) t.signal := by
  have yes := (reaches lamp law a b t.signal ha hb t.spare t.pauses).mpr enough
  have init := beginAt law a b t.signal ha hb t.spare
  obtain ⟨_,f⟩ := init.closed lamp law t.pauses a
  unfold add
  dsimp only
  rw [init.trace,Function.comp_apply]
  split
  · exact ‹lit (report L lamp p (L t.signal (L a a))) = true›
  · unfold Covered
    rw [report,List.map_cons,lit,Bool.or_eq_true]
    apply Or.inl
    unfold hit at yes
    rw [f.trace,Function.comp_apply] at yes
    exact yes

theorem accumulated (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    {t : Trial X} {ts : List (Trial X)} (mem : t ∈ ts)
    (enough : Covers lamp (L b ∘ L a) (L t.signal (L a a)) t.pauses.length)
    (p : List (Device X)) : Covered L lamp a (train L lamp a b p ts) t.signal := by
  induction ts generalizing p with
  | nil => cases mem
  | cons u ts ih =>
    rcases List.mem_cons.mp mem with e|m
    · subst u
      exact persists lamp a b ts _ (learns lamp a b law ha hb t enough p)
    · exact ih m _

variable (single : Single lamp)
include single

theorem unique (p : List (Device X)) (h : lit (report L lamp p z) = true)
    (eq : report L lamp p z = report L lamp p w) : z = w := by
  induction p with
  | nil => cases h
  | cons s p ih =>
    obtain ⟨e,f⟩ := List.cons.inj eq
    rw [report,List.map_cons,lit,Bool.or_eq_true] at h
    rcases h with q|q
    · exact (onePoint lamp single (faithful law s.drive) (faithful law s.head) z w q).mp e
    · exact ih q f

theorem partition (p : List (Device X)) (z w : X) :
    report L lamp p z = report L lamp p w ↔
    z = w ∨ (lit (report L lamp p z) = false ∧ lit (report L lamp p w) = false) := by
  constructor
  · intro eq
    cases h : lit (report L lamp p z) with
    | true => exact .inl (unique lamp law single p h eq)
    | false => exact .inr ⟨rfl,by rw [← eq,h]⟩
  · rintro (rfl|⟨u,v⟩)
    · rfl
    · exact dark lamp p u v

theorem distinguishes (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    {t : Trial X} {ts : List (Trial X)} (mem : t ∈ ts)
    (enough : Covers lamp (L b ∘ L a) (L t.signal (L a a)) t.pauses.length)
    (p : List (Device X)) (y : X) :
    let q := train L lamp a b p ts
    report L lamp q (L t.signal (L a a)) = report L lamp q (L y (L a a)) ↔
      L t.signal (L a a) = L y (L a a) := by
  exact ⟨unique lamp law single _ (accumulated lamp a b law ha hb mem enough p),
    congrArg (report L lamp _)⟩

end UHM.ContactTrace.Panel
