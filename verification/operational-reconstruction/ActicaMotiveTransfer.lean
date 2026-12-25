import ActicaMotiveSelection
set_option autoImplicit false

/-! What the surviving signal licenses at the NEXT encounter. Neither a
tie nor a total loss singles out a command. The transfer condition
mentions the effect of a new contact, never a similarity metric. -/
namespace UHM.Motive
open NecessityBirth OwnGoal IndividuationBus

def tag (s : Slots) : Option Bool :=
  if s.1.isSome then (if s.2.isSome then none else some false)
  else (if s.2.isSome then some true else none)

theorem tagIff (s : Slots) (b : Bool) :
    tag s = some b ↔ (∃ x, arm s b = some x) ∧ arm s (!b) = none := by
  obtain ⟨_|i,_|j⟩ := s <;> cases b <;> simp [tag,arm]

def retained (x : Nat) (es : List Event) := tag (screen es (filled x))

theorem acquired (x : Nat) (es : List Event) (b : Bool) :
    retained x es = some b ↔ covers es b ∧ ∃ e ∈ es, decisive e b := by
  have seed (a : Bool) : arm (filled x) a = some x := by cases a <;> rfl
  rw [retained,tagIff,lost,seed]
  constructor
  · rintro ⟨⟨y,h⟩,failure⟩
    have ok := ((kept _ _ _ _).mp h).2
    obtain ⟨e,m,no⟩ := failure.resolve_left (fun h => by contradiction)
    exact ⟨ok,e,m,ok e m,no⟩
  rintro ⟨ok,e,m,_,no⟩
  exact ⟨⟨x,(kept _ _ _ _).mpr ⟨seed b,ok⟩⟩,.inr ⟨e,m,no⟩⟩

theorem reproductive (x : Nat) (es : List Event) :
    retained x es = some true ↔ pressure es := by
  simp only [acquired,pressure,decisive,Bool.not_true,positive]

/-- Having a transmitted copying command is exactly what makes the
availability of an arbitrary later response sensitive to preparation,
on the same tests, except on a one-state orbit. -/
theorem instrumental (x : Nat) (a : Cell) (hx : x < a.period) (es : List Event) :
    (∃ i j, possibleReply es a x x i ∧ ¬possibleReply es a x x j) ↔
      retained x es = some true ∧ 1 < span a := by
  rw [endogenous es a x hx,reproductive]

/-- A correction goal appears only through the use made of the port.
For the surviving copying trace all response deadlines and preparation
deadlines coincide, also away from the starting phase. -/
theorem inherited (es : List Event) (x : Nat) (h : retained x es = some true)
    (a : Cell) (z n : Nat) :
    ready a x (iterate (seek a x) z n) ↔ possibleReply es a x z n :=
  (attain _ _ _ _).trans (reduced es ((reproductive x es).mp h) a x z n).symm

theorem transport (x : Nat) (es more : List Event) (b : Bool)
    (h : retained x es = some b) :
    retained x (es ++ more) = some b ↔ covers more b := by
  obtain ⟨old,e,m,why⟩ := (acquired x es b).mp h
  rw [acquired]
  constructor
  · exact fun h f mem => h.1 f (List.mem_append_right _ mem)
  intro next
  refine ⟨?_,e,List.mem_append_left _ m,why⟩
  intro f mem
  exact (List.mem_append.mp mem).elim (old f) (next f)

/-- Permanent loss is different from a revised judgment. Replaying a
filter with the old survivors alone cannot produce the opposite bit. -/
theorem irreversible (x : Nat) (es more : List Event) (b : Bool)
    (h : retained x es = some b) : retained x (es ++ more) ≠ some (!b) := by
  obtain ⟨_,e,m,_,no⟩ := (acquired x es b).mp h
  intro flip
  exact Bool.false_ne_true (no.symm.trans
    (((acquired x _ _).mp flip).1 e (List.mem_append_left _ m)))

/-- For any finite training history with a winner, a single other
contact is sufficient to destroy the winner, while a fresh comparison
on that very same contact selects the opposite action. -/
theorem renewal (x : Nat) (es : List Event) (b : Bool) (h : retained x es = some b)
    (e : Event) (opposite : decisive e (!b)) :
    screen (es ++ [e]) (filled x) = (none,none) ∧ retained x [e] = some (!b) := by
  obtain ⟨_,f,m,_,no⟩ := (acquired x es b).mp h
  have lose := opposite.2
  rw [Bool.not_not] at lose
  have absent (c : Bool) : arm (screen (es ++ [e]) (filled x)) c = none := by
    apply (lost _ _ _).mpr
    right
    by_cases eq : c = b
    · exact ⟨e,List.mem_append_right _ List.mem_cons_self,eq.symm ▸ lose⟩
    have eq' : c = !b := by cases c <;> cases b <;> first | rfl | contradiction
    exact ⟨f,List.mem_append_left _ m,eq'.symm ▸ no⟩
  refine ⟨Prod.ext (absent false) (absent true),(acquired _ _ _).mpr
    ⟨?_,e,List.mem_cons_self,opposite⟩⟩
  intro y k
  rw [List.mem_singleton.mp k]
  exact opposite.1

end UHM.Motive
