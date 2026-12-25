import ActicaMotiveRelay
import ActicaOwnGoalWindow
set_option autoImplicit false

/-! A word of local moves and a decision are fixed BEFORE the actual
contact. The test asks for future service, not the presence of a copy.
A finite menu can be empty and contacts need not be equi-probable. -/
namespace UHM.Motive
open IndividuationBus OwnGoal

def covers (es : List Event) (b : Bool) := ∀ e ∈ es, pass e b = true

def possibleReply (es : List Event) (a : Cell) (x z n : Nat) :=
  ∃ (w : List Bool) (b : Bool), w.length = n ∧
    ∀ e ∈ es, relay e b x (pulse a (play (pulse a) w z)) = some x

private theorem hold (e : Event) (x word : Nat) :
    relay e false x word = some x ↔ pass e false = true := by
  have h : relay e false x word = relay e false x x := rfl
  rw [h,transmitted]
  cases pass e false <;> simp

/-- Exact reduction to readiness, including empty menus and impossible
loads. Only the second disjunct consumes production resources. -/
theorem demand (es : List Event) (a : Cell) (x z n : Nat) :
    possibleReply es a x z n ↔
      covers es false ∨ (covers es true ∧ budgets a x z n) := by
  have words : budgets a x z n ↔ ∃ w : List Bool, w.length = n ∧
      ready a x (play (pulse a) w z) :=
    (attain (pulse a) (ready a x) z n).symm.trans (schedules _ _ _ _)
  constructor
  · rintro ⟨w,b,len,ok⟩
    cases b with
    | false => exact .inl (fun e mem => (hold _ _ _).mp (ok e mem))
    | true =>
      cases es with
      | nil => exact .inl (fun e h => by contradiction)
      | cons h t =>
        have tick := ((arrives _ _ _).mp (ok h List.mem_cons_self)).1
        exact .inr ⟨fun e m => ((arrives _ _ _).mp (ok e m)).2,
          words.mpr ⟨w,len,(writes _ _ _).mpr tick⟩⟩
  rintro (keep|⟨safe,fits⟩)
  · exact ⟨List.replicate n false,false,List.length_replicate,
      fun e m => (hold _ _ _).mpr (keep e m)⟩
  obtain ⟨w,len,tick⟩ := words.mp fits
  exact ⟨w,true,len,fun e m => (arrives _ _ _).mpr ⟨(writes _ _ _).mp tick,safe e m⟩⟩

/-- A loss that defeats holding and no contact defeating production.
The test is taken over all contexts including those never yet sampled. -/
def pressure (es : List Event) := covers es true ∧ ∃ e ∈ es, gain e

theorem endogenous (es : List Event) (a : Cell) (x : Nat) (hx : x < a.period) :
    (∃ i j, possibleReply es a x x i ∧ ¬ possibleReply es a x x j) ↔
      pressure es ∧ 1 < span a := by
  constructor
  · rintro ⟨i,j,hit,miss⟩
    have no : ¬ covers es false := fun h => miss ((demand _ _ _ _ _).mpr (.inl h))
    obtain ⟨safe,_⟩ := ((demand _ _ _ _ _).mp hit).resolve_left no
    have witness (l : List Event) (h : ¬ covers l false) : ∃ e ∈ l, pass e false = false := by
      induction l with
      | nil => exact False.elim (h (fun _ m => by contradiction))
      | cons e l ih =>
        cases q : pass e false with
        | false => exact ⟨e,List.mem_cons_self,q⟩
        | true =>
          have t : ¬ covers l false := by
            intro rest
            apply h
            intro f m
            rcases List.mem_cons.mp m with eq|tail
            · exact eq.symm ▸ q
            exact rest _ tail
          obtain ⟨f,m,b⟩ := ih t
          exact ⟨f,List.mem_cons_of_mem _ m,b⟩
    obtain ⟨e,m,bad⟩ := witness es no
    refine ⟨⟨safe,e,m,(positive _).mp ⟨safe e m,bad⟩⟩,Nat.lt_of_not_ge ?_⟩
    intro small
    exact miss ((demand _ _ _ _ _).mpr
      (.inr ⟨safe,(threshold a x j hx).mpr (Nat.le_trans small (Nat.succ_pos j))⟩))
  rintro ⟨⟨safe,e,m,h⟩,large⟩
  refine ⟨span a - 1,0,(demand _ _ _ _ _).mpr (.inr ⟨safe,
    (threshold _ _ _ hx).mpr (by omega)⟩),?_⟩
  intro immediate
  rcases (demand _ _ _ _ _).mp immediate with keep|⟨_,zero⟩
  · exact Bool.false_ne_true (((positive _).mpr h).2.symm.trans (keep e m))
  exact Nat.not_le_of_gt large ((threshold _ _ 0 hx).mp zero)

theorem reduced (es : List Event) (p : pressure es) (a : Cell) (x z n : Nat) :
    possibleReply es a x z n ↔ budgets a x z n := by
  rw [demand]
  obtain ⟨safe,e,m,g⟩ := p
  exact ⟨fun h => (h.resolve_left (fun k =>
    Bool.false_ne_true (((positive _).mpr g).2.symm.trans (k e m)))).2,
    fun b => .inr ⟨safe,b⟩⟩

end UHM.Motive
