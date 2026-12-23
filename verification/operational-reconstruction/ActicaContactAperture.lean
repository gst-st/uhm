import ActicaContactDiversity
set_option autoImplicit false

/-! Detect precisely when a fresh contact opens new preparations.
The old archive need not be discarded when its questions saturate. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport

variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)

def contained (ws : List (Path X)) (p : X × X) :=
  ws.all fun w => knows L lamp a ws (p::w) && knows L lamp a ws (p.swap::w)

def reopen (s : Memory X) : Memory X := ⟨[[]],s.questions⟩

variable {L lamp a} {xs : List X} {x : X} {k : Nat}

theorem oldOrNew {p : X × X} :
    p ∈ bank L a (x::xs) ↔ p = capture L a (a,a) x ∨
      p = (capture L a (a,a) x).swap ∨ p ∈ bank L a xs := by
  simp only [bank,List.map_cons,List.mem_append,List.mem_cons]
  constructor
  · rintro ((m|m)|(m|m))
    · exact .inl m
    · exact .inr (.inr (.inl m))
    · exact .inr (.inl m)
    exact .inr (.inr (.inr m))
  rintro (m|m|m|m)
  · exact .inl (.inl m)
  · exact .inr (.inl m)
  · exact .inl (.inr m)
  exact .inr (.inr m)

theorem carry {z : X} (m : Accessible L a (bank L a xs) z) :
    Accessible L a (bank L a (x::xs)) z := by
  obtain ⟨w,legal,e⟩ := m
  exact ⟨w,fun p mp => oldOrNew.mpr (.inr (.inr (legal p mp))),e⟩

theorem oldRead (s : Memory X) (base : List (Device X)) (n : Nat) (p q : X × X)
    (e : read L lamp a base (Nat.repeat (tick L lamp a base (x::xs)) n (reopen s)).questions p =
      read L lamp a base (Nat.repeat (tick L lamp a base (x::xs)) n (reopen s)).questions q) :
    read L lamp a base s.questions p = read L lamp a base s.questions q :=
  retain (xs := x::xs) (s := reopen s) n p q e

variable (h : Bench L lamp a)
include h

theorem gate (done : closed L lamp a (bank L a xs) (layer L lamp a (bank L a xs) k) = true) :
    contained L lamp a (layer L lamp a (bank L a xs) k) (capture L a (a,a) x) = true ↔
      ∀ z, Accessible L a (bank L a (x::xs)) z ↔ Accessible L a (bank L a xs) z := by
  let ps := bank L a xs
  let paths := layer L lamp a ps k
  have back {w : Path X} (m : w ∈ paths) : Accessible L a (bank L a (x::xs)) (point L a w) :=
    carry ⟨w,(actual m).1,rfl⟩
  constructor
  · intro ok z
    refine ⟨?_,carry⟩
    rintro ⟨w,legal,rfl⟩
    induction w with
    | nil => exact ⟨[],fun _ e => False.elim (List.not_mem_nil e),rfl⟩
    | cons p w ih =>
      have prev := ih (fun q m => legal _ (List.mem_cons_of_mem _ m))
      have next := oldOrNew.mp (legal p List.mem_cons_self)
      obtain ⟨v,m,e⟩ := (fixed h).mp done _ prev
      have tests := (Bool.and_eq_true _ _).mp ((List.all_eq_true.mp ok) v m)
      have backIn (hit : knows L lamp a paths (p::v) = true) :
          Accessible L a ps (point L a (p::w)) := by
        obtain ⟨u,g,eq⟩ := (recognized h).mp hit
        exact ⟨u,(actual g).1,eq.trans (congrArg (effect L p) e)⟩
      rcases next with rfl|rfl|prior
      · exact backIn tests.1
      · exact backIn tests.2
      exact follow prior prev
  intro eq
  apply List.all_eq_true.mpr
  intro w m
  have inside (p : X × X) (hp : p ∈ bank L a (x::xs)) :
      knows L lamp a paths (p::w) = true := by
    apply (recognized h).mpr
    exact (fixed h).mp done _ ((eq _).mp (follow hp (back m)))
  exact (Bool.and_eq_true _ _).mpr
    ⟨inside _ (oldOrNew.mpr (.inl rfl)),inside _ (oldOrNew.mpr (.inr (.inl rfl)))⟩

end UHM.ContactTrace.Panel.Echo
