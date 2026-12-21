import ActicaAccessibleGrowth
import ActicaParityCycle
set_option autoImplicit false

/-! A fixed, reversible contact advancing across three input tracks.
The last output track is the only display. High zeroes are implicit,
so a natural number holds a finite word with zero continuation. -/
namespace UHM.CorrelationFront
open RecordLift AccessibleGrowth FibreCost

abbrev Bank := Nat × Nat × Nat
abbrev Source := Bank × Bank

def lo (n : Nat) := decide (n % 2 = 1)
def push (b : Bool) (n : Nat) := 2*n + b.toNat

@[simp] theorem pop (b : Bool) (n : Nat) : push b n / 2 = n := by
  cases b <;> simp [push] <;> omega

@[simp] theorem low (b : Bool) (n : Nat) : lo (push b n) = b := by
  cases b <;> simp [push,lo] <;> omega

@[simp] theorem recover (n : Nat) : push (lo n) (n/2) = n := by
  by_cases h : n % 2 = 1 <;> simp [push,lo,h] <;> omega

def heads (p : Bank) : ParityCycle.Site := (lo p.1,lo p.2.1,lo p.2.2)
def tail (p : Bank) : Bank := (p.1/2,p.2.1/2,p.2.2/2)
def pack (z : ParityCycle.Site) (p : Bank) : Bank :=
  (push z.1 p.1,push z.2.1 p.2.1,push z.2.2 p.2.2)

@[simp] theorem first (z : ParityCycle.Site) (p : Bank) : heads (pack z p) = z := by
  simp [heads,pack]

@[simp] theorem rest (z : ParityCycle.Site) (p : Bank) : tail (pack z p) = p := by
  simp [tail,pack]

@[simp] theorem restore (p : Bank) : pack (heads p) (tail p) = p := by
  simp [pack,heads,tail]

def step (s : Source) : Source := (tail s.1,pack (ParityCycle.tick (heads s.1)) s.2)
def back (s : Source) : Source :=
  (pack (ParityCycle.tick (ParityCycle.tick (heads s.2))) s.1,tail s.2)

def motion : Shuffle Source where
  run := step
  undo := back
  left := by intro s; simp [back,step,ParityCycle.cycle]
  right := by intro s; simp [back,step,ParityCycle.cycle]

def read (s : Source) := s.2.2.2
def prev (v : Nat) := v/2

theorem contact (s : Source) :
    heads (step s).2 = ParityCycle.tick (heads s.1) ∧
    read (step s) = push (ParityCycle.diff (heads s.1)) (read s) :=
  ⟨first _ _,rfl⟩

theorem lift : Lifts read prev motion.run := fun s => pop (ParityCycle.diff (heads s.1)) (read s)

theorem supply : Supply read motion.run := by
  apply (criterion motion (o := read) (fun v => ((0,0,0),0,0,v)) (fun _ => rfl) lift).mpr
  intro u
  exact ⟨push false u,push true u,pop _ _,pop _ _,fun e => Nat.succ_ne_self _ e.symm⟩

theorem capacity (s : Source) (n : Nat) :
    ∃ l : List (Fibre read (read s)), l.length = 2^n ∧
      (l.map Subtype.val).Nodup ∧
      ((l.map Subtype.val).map (PersistentCuts.now step read n)).Nodup :=
  within motion lift supply s n

/-- With the same port, reversal actually erases the new distinctions. -/
theorem direction : Retains read step ∧ ¬ Retains read back := by
  refine ⟨retains lift,?_⟩
  intro h
  exact Bool.noConfusion (congrArg lo
    (h ((0,0,0),0,0,0) ((0,0,0),0,0,1) rfl))

theorem scan (l : List ParityCycle.Site) (p q : Bank) :
    Nat.repeat step l.length (l.foldr pack p,q) =
      (p,l.foldl (fun v z => pack (ParityCycle.tick z) v) q) := by
  induction l generalizing q with
  | nil => rfl
  | cons z l ih =>
    rw [List.length_cons,Nat.add_comm,CorrelationAge.join]
    change Nat.repeat step l.length (step (pack z _,q)) = _
    simp only [step,first,rest,List.foldl_cons]
    exact ih _

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact

theorem issued (s : Source) (r : Nat → Nat) (t : Nat) :
    let tag := fun _ : Source => ()
    let R := Rooted.rooted step s
    let M := Rooted.realization step tag
    let C := Rooted.certificate step tag (fun _ => rfl)
    let z := Nat.repeat step (paid r t) s
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc s) ∧
    (Nat.repeat (update C) (paid r t) (⟨s,trivial⟩ : State M)).val = z ∧
    Nat.repeat (fun a => R.act a a) (paid r t) (Loom.loc s) = Loom.loc z ∧
    IssuedContact.trace step tag s r t = z := by
  let tag := fun _ : Source => ()
  have h := bridge step tag s r (fun _ => rfl) t
  rw [count] at h
  exact ⟨h.1,h.2.1,h.2.2.1,h.2.2.2.1,h.2.2.2.2.1,count step tag s r t⟩

end UHM.CorrelationFront
