import ActicaContactExhaustion
set_option autoImplicit false

/-! A question consists of a preparation and a reference trace. The
controller receives no distinguished pair of stimuli, state names,
success oracle or catalogue of candidate observers. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport

abbrev Question (X : Type) := Path X × (X × X)
variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)

def answer (t : Question X) (p : X × X) := echo L lamp a (t.2 :: t.1) (p :: t.1)

def read (base : List (Device X)) (learned : List (Question X)) (p : X × X) :=
  (report L lamp base (effect L p a),learned.map fun t => answer L lamp a t p)

def ask (base : List (Device X)) (learned : List (Question X)) (seen : Path X)
    (ws : List (Path X)) :=
  (ws.flatMap fun w => seen.map fun p => (w,p)).find? fun t =>
    seen.any fun q => decide (read L lamp a base learned t.2 = read L lamp a base learned q)
      && !answer L lamp a t q

def discover (base : List (Device X)) (learned : List (Question X)) (xs : List X) (n : Nat) :=
  ask L lamp a base learned (xs.map (capture L a (a,a))) (layer L lamp a (bank L a xs) n)

def Split (base : List (Device X)) (learned : List (Question X))
    (p q : X × X) (w : Path X) :=
  read L lamp a base learned p = read L lamp a base learned q ∧
  effect L p (point L a w) ≠ effect L q (point L a w)

variable {L lamp a} {base : List (Device X)} {learned : List (Question X)}
    {p q : X × X} {t : Question X} {xs : List X} {ws : List (Path X)}
    {seen : Path X} {n : Nat}

/-- Old reports are projected out exactly, also on unencountered inputs. -/
theorem preserves (same : read L lamp a base (t :: learned) p =
    read L lamp a base (t :: learned) q) :
    read L lamp a base learned p = read L lamp a base learned q :=
  congrArg (fun r => (r.1,r.2.tail)) same

variable (h : Bench L lamp a)
include h

theorem observation (t : Question X) (p : X × X) :
    answer L lamp a t p = true ↔
      effect L t.2 (point L a t.1) = effect L p (point L a t.1) :=
  matchesPoint h _ _

theorem criterion :
    (ask L lamp a base learned seen ws).isSome = true ↔
      ∃ w ∈ ws, ∃ p ∈ seen, ∃ q ∈ seen, Split L lamp a base learned p q w := by
  rw [ask,List.find?_isSome]
  constructor
  · rintro ⟨t,m,e⟩
    obtain ⟨w,mw,u⟩ := List.mem_flatMap.mp m
    obtain ⟨p,hp,rfl⟩ := List.mem_map.mp u
    obtain ⟨q,hq,f⟩ := List.any_eq_true.mp e
    obtain ⟨same,d⟩ := (Bool.and_eq_true _ _).mp f
    refine ⟨w,mw,p,hp,q,hq,of_decide_eq_true same,?_⟩
    intro eq
    exact Bool.noConfusion (((observation h (w,p) q).mpr eq).symm.trans ((Bool.not_eq_true' _).mp d))
  rintro ⟨w,m,p,hp,q,hq,same,d⟩
  refine ⟨(w,p),List.mem_flatMap.mpr ⟨w,m,List.mem_map.mpr ⟨p,hp,rfl⟩⟩,?_⟩
  apply List.any_eq_true.mpr
  refine ⟨q,hq,(Bool.and_eq_true _ _).mpr ⟨decide_eq_true same,?_⟩⟩
  cases e : answer L lamp a (w,p) q with
  | false => rfl
  | true => exact False.elim (d ((observation h _ _).mp e))

theorem witnessed (found : ask L lamp a base learned seen ws = some t) :
    t.1 ∈ ws ∧ t.2 ∈ seen ∧ ∃ q ∈ seen,
      read L lamp a base learned t.2 = read L lamp a base learned q ∧
      read L lamp a base (t::learned) t.2 ≠ read L lamp a base (t::learned) q := by
  unfold ask at found
  obtain ⟨w,m,u⟩ := List.mem_flatMap.mp (List.mem_of_find?_eq_some found)
  obtain ⟨p,hp,rfl⟩ := List.mem_map.mp u
  have accepted := List.find?_some found
  obtain ⟨q,hq,f⟩ := List.any_eq_true.mp accepted
  obtain ⟨same,d⟩ := (Bool.and_eq_true _ _).mp f
  refine ⟨m,hp,q,hq,of_decide_eq_true same,?_⟩
  intro eq
  have first := (List.cons.inj (congrArg Prod.snd eq)).1
  have yes := (observation h (w,p) p).mpr rfl
  exact Bool.noConfusion (yes.symm.trans (first.trans ((Bool.not_eq_true' _).mp d)))

theorem complete :
    (discover L lamp a base learned xs n).isSome = true ↔
      ∃ w, Legal (bank L a xs) w ∧ w.length ≤ n ∧
        ∃ x ∈ xs, ∃ y ∈ xs, Split L lamp a base learned
          (capture L a (a,a) x) (capture L a (a,a) y) w := by
  rw [discover,criterion h]
  constructor
  · rintro ⟨w,m,p,hp,q,hq,split⟩
    obtain ⟨x,mx,rfl⟩ := List.mem_map.mp hp
    obtain ⟨y,my,rfl⟩ := List.mem_map.mp hq
    exact ⟨w,(actual m).1,(actual m).2,x,mx,y,my,split⟩
  rintro ⟨w,legal,len,x,mx,y,my,split⟩
  obtain ⟨v,m,e⟩ := exhaustive h legal len
  refine ⟨v,m,_,List.mem_map.mpr ⟨x,mx,rfl⟩,_,List.mem_map.mpr ⟨y,my,rfl⟩,split.1,?_⟩
  rw [e]
  exact split.2

/-- Silence about rewards is not a stopping certificate. Closure of
preparations is what turns a failed search into an impossibility. -/
theorem exhausted (done : closed L lamp a (bank L a xs) (layer L lamp a (bank L a xs) n) = true)
    (miss : discover L lamp a base learned xs n = none)
    (mx : p ∈ xs.map (capture L a (a,a))) (my : q ∈ xs.map (capture L a (a,a)))
    (same : read L lamp a base learned p = read L lamp a base learned q)
    (z : X) (hit : Accessible L a (bank L a xs) z) : effect L p z = effect L q z := by
  obtain ⟨w,m,e⟩ := (fixed h).mp done _ hit
  by_cases test : answer L lamp a (w,p) q = true
  · rw [← e]
    exact (observation h _ _).mp test
  have eq : effect L p (point L a w) ≠ effect L q (point L a w) := fun hit =>
    test ((observation h (w,p) q).mpr hit)
  have hit' : (discover L lamp a base learned xs n).isSome = true :=
    (criterion h).mpr ⟨w,m,p,mx,q,my,same,eq⟩
  rw [miss] at hit'
  cases hit'

end UHM.ContactTrace.Panel.Echo
