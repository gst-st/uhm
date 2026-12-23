import ActicaContactDiscovery
set_option autoImplicit false

/-! A clock step either keeps a separating question, expands the working
set, or rests. Capacities and the proof's count of ambiguous pairs are
absent from the executable decision. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport

variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)
  (base : List (Device X)) (xs : List X)

structure Memory (X : Type) where
  paths : List (Path X)
  questions : List (Question X)

def initial : Memory X := ⟨[[]],[]⟩

def propose (s : Memory X) :=
  ask L lamp a base s.questions (xs.map (capture L a (a,a))) s.paths

/-- Operational entry point. Capture the input stream once. All later
rounds take retained pairs only, without a channel back to the source. -/
def step (seen : Path X) (s : Memory X) : Memory X :=
  match ask L lamp a base s.questions seen s.paths with
  | some t => {s with questions := t :: s.questions}
  | none =>
    let pool := seen ++ seen.map Prod.swap
    if closed L lamp a pool s.paths then s
    else {s with paths := expand L lamp a pool s.paths}

def tick := step L lamp a base (xs.map (capture L a (a,a)))

theorem decision (s : Memory X) :
    tick L lamp a base xs s =
      match propose L lamp a base xs s with
      | some t => {s with questions := t :: s.questions}
      | none => if closed L lamp a (bank L a xs) s.paths then s
        else {s with paths := expand L lamp a (bank L a xs) s.paths} := rfl

def Rest (s : Memory X) :=
  propose L lamp a base xs s = none ∧ closed L lamp a (bank L a xs) s.paths = true

def learner (n : Nat) := Nat.repeat (tick L lamp a base xs) n initial

def collisions (qs : List (Question X)) :=
  let ps := xs.map (capture L a (a,a))
  (ps.flatMap fun p => ps.map fun q => (p,q)).filter fun r =>
    decide (read L lamp a base qs r.1 = read L lamp a base qs r.2)

variable {L lamp a base xs} {s : Memory X} {t : Question X}

theorem fixedMemory (halt : Rest L lamp a base xs s) : tick L lamp a base xs s = s := by
  rw [decision,halt.1]
  exact ite_eq_left halt.2

theorem retain (n : Nat) (p q : X × X)
    (same : read L lamp a base (Nat.repeat (tick L lamp a base xs) n s).questions p =
            read L lamp a base (Nat.repeat (tick L lamp a base xs) n s).questions q) :
    read L lamp a base s.questions p = read L lamp a base s.questions q := by
  induction n with
  | zero => exact same
  | succ n ih =>
    apply ih
    rw [Nat.repeat,decision] at same
    split at same
    · exact preserves same
    split at same <;> exact same

theorem pathHistory (L : X → X → X) (lamp : X → Bool) (a : X)
    (base : List (Device X)) (xs : List X) (n : Nat) :
    ∃ k, (learner L lamp a base xs n).paths = layer L lamp a (bank L a xs) k := by
  induction n with
  | zero => exact ⟨0,rfl⟩
  | succ n ih =>
    obtain ⟨k,e⟩ := ih
    change ∃ _, (tick L lamp a base xs (learner L lamp a base xs n)).paths = _
    rw [decision]
    split
    · exact ⟨k,e⟩
    split
    · exact ⟨k,e⟩
    · exact ⟨k+1,congrArg (expand L lamp a (bank L a xs)) e⟩

variable (h : Bench L lamp a)
include h

theorem fewer (found : propose L lamp a base xs s = some t) :
    (collisions L lamp a base xs (t::s.questions)).length <
    (collisions L lamp a base xs s.questions).length := by
  obtain ⟨_,m,q,g,same,diff⟩ := witnessed h found
  have eq : collisions L lamp a base xs (t::s.questions) =
      (collisions L lamp a base xs s.questions).filter (fun r =>
        decide (read L lamp a base (t::s.questions) r.1 = read L lamp a base (t::s.questions) r.2)) := by
    unfold collisions
    rw [List.filter_filter]
    apply congrArg (fun f => List.filter f _)
    funext r
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.and_eq_true,decide_eq_true_eq]
    exact ⟨fun e => ⟨e,preserves e⟩,And.left⟩
  rw [eq,List.length_filter_lt_length_iff_exists]
  exact ⟨(t.2,q),List.mem_filter.mpr ⟨List.mem_flatMap.mpr
    ⟨t.2,m,List.mem_map.mpr ⟨q,g,rfl⟩⟩,decide_eq_true same⟩,fun e => diff (of_decide_eq_true e)⟩

/-- On at most m reachable preparations the total remaining work in
rounds is bounded, even if the ambient carrier is infinite. -/
theorem settles {m : Nat} (cap : Limit L a (bank L a xs) m) (fuel : Nat)
    (budget : m - s.paths.length + (collisions L lamp a base xs s.questions).length ≤ fuel)
    (history : ∃ k, s.paths = layer L lamp a (bank L a xs) k) :
    Rest L lamp a base xs (Nat.repeat (tick L lamp a base xs) fuel s) := by
  induction fuel generalizing s with
  | zero =>
    obtain ⟨k,e⟩ := history
    have stop : closed L lamp a (bank L a xs) s.paths = true := by
      by_cases done : closed L lamp a (bank L a xs) s.paths = true
      · exact done
      rw [e] at done budget
      have up := cap _ (distinct h (bank L a xs) (k+1)) (by
        intro z mem
        obtain ⟨w,mw,rfl⟩ := List.mem_map.mp mem
        exact ⟨w,(actual mw).1,rfl⟩)
      rw [List.length_map] at up
      have := progress h done
      omega
    refine ⟨?_,stop⟩
    change propose L lamp a base xs s = none
    cases found : propose L lamp a base xs s with
    | none => rfl
    | some t => have := fewer h found; omega
  | succ n ih =>
    rw [← Panel.join _ n 1]
    change Rest L lamp a base xs (Nat.repeat (tick L lamp a base xs) n (tick L lamp a base xs s))
    cases found : propose L lamp a base xs s with
    | some t =>
      have lower := fewer h found
      rw [decision,found]
      apply ih (s := {s with questions := t :: s.questions}) _ history
      dsimp only
      omega
    | none =>
      by_cases done : closed L lamp a (bank L a xs) s.paths = true
      · have stop : Rest L lamp a base xs s := ⟨found,done⟩
        rw [fixedMemory stop]
        suffices Nat.repeat (tick L lamp a base xs) n s = s by rw [this];exact stop
        clear ih budget
        induction n with
        | zero => rfl
        | succ n ih => rw [Nat.repeat,ih,fixedMemory stop]
      obtain ⟨k,e⟩ := history
      rw [e] at done
      have inc := progress h done
      have up := cap _ (distinct h (bank L a xs) (k+1)) (by
        intro z mem
        obtain ⟨w,mw,rfl⟩ := List.mem_map.mp mem
        exact ⟨w,(actual mw).1,rfl⟩)
      rw [List.length_map] at up
      rw [decision,found]
      dsimp only
      rw [ite_eq_right (show ¬ closed L lamp a (bank L a xs) s.paths = true by rw [e];exact done)]
      apply ih _ ⟨k+1,congrArg (expand L lamp a (bank L a xs)) e⟩
      dsimp only
      rw [e] at budget ⊢
      change m - (layer L lamp a (bank L a xs) (k+1)).length + _ ≤ n
      omega

end UHM.ContactTrace.Panel.Echo
