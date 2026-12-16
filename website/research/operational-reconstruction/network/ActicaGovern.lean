import ActicaLoop
set_option autoImplicit false

/-! Exact synthesis for a declared memory width. The search includes
unseen windows because the controller itself can generate them. -/
namespace OperationalNetwork.Actica.Policy
open Autonomy Recall
variable {S B A : Type} (D : Plant S B A) [DecidableEq B] (n : Nat)

def Agrees (p : List B → A) :=
  ∀ x, Fits D (run D.T n x) (p (window D.T D.f n x))

def Valid (p : List B → A) :=
  (∀ w ∈ words D (n+1), p w ∈ D.menu) ∧ Agrees D n p ∧ Settles D n p

theorem recorded (x : S) : window D.T D.f n x ∈ words D (n+1) := by
  induction n generalizing x with
  | zero =>
    exact (allowed _ _ _).mpr ⟨rfl,fun _ h => by rw [List.mem_singleton.mp h]; exact symbol _ _⟩
  | succ n ih =>
    exact List.mem_flatMap.mpr ⟨_,ih (D.T x),List.mem_map.mpr ⟨_,symbol D x,rfl⟩⟩

theorem common {p : List B → A} (h : Valid D n p) : Common D n := by
  intro x
  refine ⟨_,h.1 _ (recorded D n x),?_⟩
  intro y eq
  rw [eq]
  exact h.2.1 y

/-- A total extension outside the sensor alphabet is never used. -/
def policies (a : A) : List (List B) → List (List B → A)
  | [] => [fun _ => a]
  | w::l => (policies a l).flatMap fun p =>
    D.menu.map fun b v => if v = w then b else p v

theorem legal {a : A} {p : List B → A} {l : List (List B)}
    (hit : p ∈ policies D a l) : ∀ w ∈ l, p w ∈ D.menu := by
  induction l generalizing p with
  | nil => exact fun _ h => False.elim (List.not_mem_nil h)
  | cons w l ih =>
    obtain ⟨q,hq,m⟩ := List.mem_flatMap.mp hit
    obtain ⟨b,hb,rfl⟩ := List.mem_map.mp m
    intro v hv
    dsimp only
    split
    · exact hb
    next no => exact ih hq v ((List.mem_cons.mp hv).resolve_left no)

theorem represents (a : A) (l : List (List B)) (p : List B → A)
    (uses : ∀ w ∈ l, p w ∈ D.menu) :
    ∃ q ∈ policies D a l, ∀ w ∈ l, p w = q w := by
  induction l with
  | nil => exact ⟨_,List.mem_cons_self,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons w l ih =>
    obtain ⟨q,hq,eq⟩ := ih fun t m => uses _ (List.mem_cons_of_mem _ m)
    refine ⟨_,List.mem_flatMap.mpr ⟨q,hq,List.mem_map.mpr
      ⟨_,uses w List.mem_cons_self,rfl⟩⟩,?_⟩
    intro t m
    split
    · next h => rw [h]
    next no => exact eq _ ((List.mem_cons.mp m).resolve_left no)

theorem transport {p q : List B → A} (ok : Valid D n p)
    (eq : ∀ w ∈ words D (n+1), p w = q w) : Valid D n q := by
  refine ⟨fun w m => by rw [← eq w m]; exact ok.1 w m,fun x => ?_,fun s => ?_⟩
  · rw [← eq _ (recorded D n x)]
    exact ok.2.1 x
  have stepEq : (control (D := D) (n := n) p) = control q := by
    funext v
    unfold control
    rw [eq _ (current _)]
  obtain ⟨t,h⟩ := ok.2.2 s
  refine ⟨t,fun k l => ?_⟩
  dsimp only
  rw [← stepEq,← eq _ (current _)]
  exact h k l

variable [DecidableEq S]

def pass (p : List B → A) :=
  (D.states.all fun x => decide (D.act (p (window D.T D.f n x)) (run D.T n x)
    = D.T (run D.T n x))) && accepts D n p

theorem passed (p : List B → A) :
    pass D n p = true ↔ Agrees D n p ∧ Settles D n p := by
  simp only [pass,Bool.and_eq_true,acceptsIff,List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun h => ⟨fun x => h.1 x (D.full x),h.2⟩,fun h => ⟨fun x _ => h.1 x,h.2⟩⟩

def synthesize (a : A) :=
  (policies D a (words D (n+1))).find? (pass D n)

theorem sound {a : A} {p : List B → A} (hit : synthesize D n a = some p) : Valid D n p :=
  ⟨legal D (List.mem_of_find?_eq_some hit),(passed D n p).mp (List.find?_some hit)⟩

theorem synthesis (a : A) : (synthesize D n a).isSome ↔ ∃ p, Valid D n p := by
  constructor
  · intro h
    obtain ⟨_,hit⟩ := Option.isSome_iff_exists.mp h
    exact ⟨_,sound D n hit⟩
  rintro ⟨p,v⟩
  obtain ⟨q,hit,eq⟩ := represents D a _ p v.1
  exact List.find?_isSome.mpr ⟨q,hit,(passed D n _).mpr (transport D n v eq).2⟩

#print axioms synthesis
#print axioms common
end OperationalNetwork.Actica.Policy
