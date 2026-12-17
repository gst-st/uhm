import InquirySurvey
import ActicaReach
set_option autoImplicit false

/-! An address must work on every initial state with the same word.
A finite reference decision procedure runs the whole table in parallel.
The worst-case bound counts transformations, not individual states. -/
namespace OperationalNetwork.Inquiry.Access
open Cuts
variable {X A B : Type}

/-- All maps on the named points. Used in the bound proof only. -/
private def tables [DecidableEq X] (base : X) (xs : List X) : List X → List (X → X)
  | [] => [fun _ => base]
  | i::is => xs.flatMap fun t =>
      (tables base xs is).map fun f j => if j = i then t else f j

private theorem covers [DecidableEq X] (base : X) (xs : List X)
    (all : ∀ x, x ∈ xs) (f : X → X) : f ∈ tables base xs xs := by
  have onList (l : List X) : ∃ g ∈ tables base xs l, ∀ j ∈ l, g j = f j := by
    induction l with
    | nil => exact ⟨_,List.mem_cons_self,fun _ h => by cases h⟩
    | cons i is ih =>
      obtain ⟨g,h,ok⟩ := ih
      refine ⟨_,List.mem_flatMap.mpr ⟨f i,all _,List.mem_map.mpr ⟨g,h,rfl⟩⟩,?_⟩
      intro j hj
      by_cases eq : j = i
      · simp [eq]
      exact (ite_eq_right eq).trans (ok j ((List.mem_cons.mp hj).resolve_left eq))
  obtain ⟨g,h,ok⟩ := onList xs
  exact (funext fun j => ok j (all j)) ▸ h

private theorem size [DecidableEq X] (base : X) (xs l : List X) :
    (tables base xs l).length = xs.length ^ l.length := by
  induction l with
  | nil => simp [tables]
  | cons i is ih =>
    let next := fun (t : X) =>
      (tables base xs is).map fun f j => if j = i then t else f j
    have total (m : List X) : (m.flatMap next).length = m.length * xs.length ^ is.length := by
      induction m with
      | nil => simp
      | cons t m step =>
        have each : (next t).length = xs.length ^ is.length := by simp only [next,List.length_map,ih]
        rw [List.flatMap_cons,List.length_append,each,step,List.length_cons,Nat.succ_mul,Nat.add_comm]
    exact (total xs).trans (by rw [List.length_cons,Nat.pow_succ,Nat.mul_comm])

def follow (op : B → X → X) (b : B) (f : X → X) := op b ∘ f

theorem execute (op : B → X → X) (w : List B) (f : X → X) (x : X) :
    Actica.Bond.effect f (follow op) w x = run op w (f x) := by
  induction w generalizing f with
  | nil => rfl
  | cons b w ih => exact ih (follow op b f)

variable (s : Survey X A) (op : B → X → X)

def bound := s.points.length ^ s.points.length

theorem short [DecidableEq X] (word : List B) :
    ∃ w, w.length < bound s ∧ ∀ x, run op w x = run op word x := by
  letI : DecidableEq (X → X) := fun f g =>
    if h : (s.points.all fun x => decide (f x = g x)) = true then
      isTrue (funext fun x => of_decide_eq_true (List.all_eq_true.mp h x (s.allPoints x)))
    else isFalse (fun e => h (by simp [e]))
  obtain ⟨w,small,eq⟩ := Actica.Bond.shortenStrict
    (covers s.base s.points s.allPoints) id (follow op) word
  rw [size] at small
  refine ⟨w,small,fun x => ?_⟩
  simpa only [execute,id] using congrFun eq x

abbrev Effect (I : Type) := (I → Bool) → I → Bool

def realizes (F : Effect s.Port) (w : List B) :=
  ∀ x, s.code (run op w x) = F (s.code x)

def Available (F : Effect s.Port) := ∃ w, realizes s op F w

theorem compose {F G : Effect s.Port} (hf : Available s op F) (hg : Available s op G) :
    Available s op (G ∘ F) := by
  obtain ⟨u,hu⟩ := hf
  obtain ⟨v,hv⟩ := hg
  exact ⟨u ++ v,fun x => by rw [append,hv,hu]; rfl⟩

/-- The comparison is compiled once, using distinct ports and every
input. During search only equality of the resulting states is tested. -/
structure Target (F : Effect s.Port) where
  data : List (X × Option X)
  exactAt : data = s.points.map (fun x => (x,s.readBack (F (s.code x))))

def decode (ps : List s.Port) (v : s.Port → Bool) :=
  let bits := ps.map fun i => (i,v i)
  s.points.find? fun x => bits.all fun pair => s.code x pair.1 == pair.2

theorem decode_eq (ps : List s.Port) (all : ∀ i, i ∈ ps) (v : s.Port → Bool) :
    decode s ps v = s.readBack v := by
  have eq : (fun x => (ps.map fun i => (i,v i)).all fun p => s.code x p.1 == p.2) =
      (fun x => s.ports.all fun i => s.code x i == v i) := by
    funext x
    apply Bool.eq_iff_iff.mpr
    simp only [List.all_map,List.all_eq_true,Function.comp_apply,all,List.mem_attach,
      Survey.ports,forall_const]
  exact congrArg (fun f => s.points.find? f) eq

@[noinline] def target (F : Effect s.Port) : Target s F :=
  let ps := s.ports.eraseDups
  ⟨s.points.map (fun x => (x,decode s ps (F (s.code x)))),by
    have all (i : s.Port) : i ∈ ps := List.mem_eraseDups.mpr (List.mem_attach _ _)
    simp only [decode_eq s ps all]⟩

variable (letters : List B) (F : Effect s.Port) (goal : Target s F) [DecidableEq X]

def check (f : X → X) :=
  goal.data.all fun pair => decide (pair.2 = some (f pair.1))

theorem check_iff (f : X → X) :
    check s F goal f = true ↔ ∀ x, s.code (f x) = F (s.code x) := by
  simp only [check,goal.exactAt,List.all_map,List.all_eq_true,Function.comp_apply,
    decide_eq_true_iff,Survey.exact_read,s.allPoints,forall_const]

def search : Nat → (X → X) → Option (List B)
  | 0,f => if check s F goal f then some [] else none
  | n+1,f => if check s F goal f then some [] else
      letters.findSome? fun b => (search n (follow op b f)).map (b :: ·)

theorem success (n : Nat) {f : X → X} {w : List B}
    (h : search s op letters F goal n f = some w) :
    ∀ x, s.code (run op w (f x)) = F (s.code x) := by
  induction n generalizing f w with
  | zero =>
    rw [search] at h
    split at h
    · rename_i ok
      cases h
      exact (check_iff s F goal f).mp ok
    cases h
  | succ n ih =>
    rw [search] at h
    split at h
    · rename_i ok
      cases h
      exact (check_iff s F goal f).mp ok
    obtain ⟨_,b,_,_,hb,_⟩ := List.findSome?_eq_some_iff.mp h
    obtain ⟨v,yes,rfl⟩ := Option.map_eq_some_iff.mp hb
    exact ih (f := follow op b f) (w := v) yes

theorem failure (all : ∀ b, b ∈ letters) (n : Nat) {f : X → X}
    (miss : search s op letters F goal n f = none) (w : List B) (small : w.length ≤ n) :
    ¬ ∀ x, s.code (run op w (f x)) = F (s.code x) := by
  induction n generalizing f w with
  | zero =>
    have nil := List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero small)
    subst w
    intro h
    rw [search,ite_eq_left ((check_iff s F goal f).mpr h)] at miss
    cases miss
  | succ n ih =>
    rw [search] at miss
    split at miss
    · cases miss
    rename_i bad
    cases w with
    | nil => exact fun h => bad ((check_iff s F goal f).mpr h)
    | cons b w =>
      have no := Option.map_eq_none_iff.mp ((List.findSome?_eq_none_iff.mp miss) b (all b))
      exact ih no w (Nat.le_of_succ_le_succ small)

/-- A positive result contains an actual common word. A negative result
rules out every length. The table count is a completeness bound, not a
recommendation for large systems. -/
def deepen : Nat → Nat → Option (List B)
  | k,0 => search s op letters F goal k id
  | k,n+1 =>
    match search s op letters F goal k id with
    | some w => some w
    | none => deepen (k+1) n

theorem success_length (n : Nat) {f : X → X} {w : List B}
    (h : search s op letters F goal n f = some w) : w.length ≤ n := by
  induction n generalizing f w with
  | zero =>
    rw [search] at h
    split at h
    · cases h; exact Nat.le_refl _
    cases h
  | succ n ih =>
    rw [search] at h
    split at h
    · cases h; exact Nat.zero_le _
    obtain ⟨_,b,_,_,hb,_⟩ := List.findSome?_eq_some_iff.mp h
    obtain ⟨v,yes,rfl⟩ := Option.map_eq_some_iff.mp hb
    exact Nat.succ_le_succ (ih yes)

theorem early (all : ∀ b, b ∈ letters) (k n : Nat) {w : List B}
    (hit : deepen s op letters F goal k n = some w) :
    realizes s op F w ∧ ∀ v, realizes s op F v → w.length ≤ max k v.length := by
  have atK (yes : search s op letters F goal k id = some w) :
      realizes s op F w ∧ ∀ v, realizes s op F v → w.length ≤ max k v.length :=
    ⟨success s op letters F goal k yes, fun _ _ =>
      Nat.le_trans (success_length s op letters F goal k yes) (Nat.le_max_left _ _)⟩
  induction n generalizing k with
  | zero => exact atK hit
  | succ n ih =>
    rw [deepen] at hit
    split at hit
    · rename_i h
      cases hit
      exact atK h
    rename_i no
    obtain ⟨ok,opt⟩ := ih _ hit (fun yes => ⟨success s op letters F goal _ yes, fun _ _ =>
      Nat.le_trans (success_length s op letters F goal _ yes) (Nat.le_max_left _ _)⟩)
    refine ⟨ok,fun v hv => ?_⟩
    have gt := Nat.lt_of_not_ge (fun le => failure s op letters F goal all _ no v le hv)
    exact Nat.le_trans (opt v hv) (by omega)

theorem exhausted (k n : Nat) (miss : deepen s op letters F goal k n = none) :
    search s op letters F goal (k+n) id = none := by
  induction n generalizing k with
  | zero => exact miss
  | succ n ih =>
    rw [deepen] at miss
    split at miss
    · cases miss
    rw [show k+n.succ=k+1+n by omega]
    exact ih _ miss

/-- First reject any impossible one-state transport. This finite test
also rejects requested images outside the observed state language.
Passing it is necessary, never a substitute for a common word. -/
def supported :=
  goal.data.all fun pair => match pair.2 with
    | none => false
    | some y => (Survey.distance? op s.points letters pair.1 y).isSome

theorem supported_iff (all : ∀ b, b ∈ letters) :
    supported s op letters F goal = true ↔ ∀ x, ∃ w, s.code (run op w x) = F (s.code x) := by
  simp only [supported,goal.exactAt,List.all_map,Function.comp_def]
  constructor
  · intro h x
    have hit := List.all_eq_true.mp h x (s.allPoints x)
    cases eq : s.readBack (F (s.code x)) with
    | none => rw [eq] at hit; cases hit
    | some y =>
      rw [eq] at hit
      obtain ⟨w,e⟩ := (Survey.reachable_iff op s.points s.allPoints letters all x y).mp hit
      exact ⟨w,e.symm ▸ (s.exact_read _ _).mp eq⟩
  intro h
  apply List.all_eq_true.mpr
  intro x _
  obtain ⟨w,e⟩ := h x
  rw [(s.exact_read _ _).mpr e]
  exact (Survey.reachable_iff op s.points s.allPoints letters all x _).mpr ⟨w,rfl⟩

def plan :=
  let g := target s F
  if supported s op letters F g then deepen s op letters F g 0 (bound s - 1) else none

theorem optimal (all : ∀ b, b ∈ letters) {w : List B} (hit : plan s op letters F = some w) :
    realizes s op F w ∧ ∀ v, realizes s op F v → w.length ≤ v.length := by
  simp only [plan] at hit
  split at hit
  · simpa only [Nat.zero_max] using early s op letters F (target s F) all 0 _ hit
  contradiction

theorem plan_iff (all : ∀ b, b ∈ letters) :
    (plan s op letters F).isSome = true ↔ Available s op F := by
  constructor
  · intro h
    obtain ⟨w,hit⟩ := Option.isSome_iff_exists.mp h
    exact ⟨w,(optimal s op letters F all hit).1⟩
  rintro ⟨w,h⟩
  obtain ⟨v,lt,same⟩ := short s op w
  cases e : plan s op letters F with
  | some => rfl
  | none =>
    have ok := (supported_iff s op letters F (target s F) all).mpr (fun x => ⟨w,h x⟩)
    simp only [plan,ok,ite_true] at e
    exact False.elim (failure s op letters F (target s F) all _ (exhausted s op letters F (target s F) 0 _ e) v
      (by omega) (fun x => by change s.code (run op v x) = _; rw [same,h]))

/-! Even a transitive reversible action need not implement a chosen
rewiring. Translations of a square can individually move each corner to
its transpose, but a translation fixing the origin is the identity. -/
namespace Control
abbrev Corner := Bool × Bool
def slide (a x : Corner) : Corner := (x.1 ^^ a.1,x.2 ^^ a.2)

theorem separate :
    (∀ x, ∃ w, run slide w x = x.swap) ∧ ¬ ∃ w, ∀ x, run slide w x = x.swap := by
  constructor
  · rintro ⟨x,y⟩
    refine ⟨[(x ^^ y,x ^^ y)],?_⟩
    cases x <;> cases y <;> rfl
  rintro ⟨w,all⟩
  have sum (l : List Corner) (x : Corner) :
      run slide l x = slide (run slide l (false,false)) x := by
    induction l generalizing x with
    | nil => simp [run,slide]
    | cons a l ih =>
      rw [run,run,ih (slide a x),ih (slide a (false,false))]
      simp [slide]
  have eq := sum w (false,true)
  rw [all,all] at eq
  contradiction
end Control

#print axioms Control.separate
#print axioms supported_iff
#print axioms optimal
#print axioms short
#print axioms success
#print axioms failure
#print axioms plan_iff
end OperationalNetwork.Inquiry.Access
