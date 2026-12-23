import ActicaContactWitness
set_option autoImplicit false

/-! An exact decoder on an arbitrary probe space. Only a finite cover
of the positive detector sites is required, not equality tests on probes.
The first row reserves silence for unseen inputs. -/
namespace UHM.ContactTrace.Panel.Decoder
open ContactTransport
variable {X : Type}

abbrev Code := List (Bool × Bool)

def lookup : List (Code × Code) → Code → Option Code
  | [], _ => none
  | (u,v)::ts, key => if key = u then some v else lookup ts key

def valid (t : List (Code × Code)) :=
  t.all fun r => decide (lookup t r.1 = some r.2)

theorem check (t : List (Code × Code)) :
    valid t = true ↔ ∀ u v, (u,v) ∈ t → lookup t u = some v := by
  simp only [valid,List.all_eq_true,decide_eq_true_eq,Prod.forall]

theorem recover (t : List (Code × Code)) (u v : Code) (h : (u,v) ∈ t)
    (consistent : ∀ y, (u,y) ∈ t → y = v) : lookup t u = some v := by
  induction t with
  | nil => exact False.elim (List.not_mem_nil h)
  | cons r rs ih =>
    obtain ⟨x,y⟩ := r
    rw [lookup]
    by_cases eq : u = x
    · subst x
      rw [ite_eq_left rfl,consistent y List.mem_cons_self]
    rw [ite_eq_right eq]
    rcases List.mem_cons.mp h with e|m
    · exact False.elim (eq (congrArg Prod.fst e))
    · exact ih m fun z q => consistent z (List.mem_cons_of_mem _ q)

variable (L : X → X → X) (lamp : X → Bool) (marks : List X)

def probes (p : List (Device X)) :=
  p.flatMap fun s => marks.flatMap fun a => [leftProbe L a s, rightProbe L a s]

theorem cost (p : List (Device X)) :
    (probes L marks p).length = p.length * (marks.length * 2) := by
  have per (s : Device X) :
      (marks.flatMap fun a => [leftProbe L a s,rightProbe L a s]).length = marks.length * 2 := by
    induction marks with
    | nil => rfl
    | cons a as ih =>
      rw [List.flatMap_cons,List.length_append,ih]
      change 2 + as.length * 2 = as.length.succ * 2
      rw [Nat.succ_mul,Nat.add_comm]
  induction p with
  | nil => simp only [probes,List.flatMap_nil,List.length_nil,Nat.zero_mul]
  | cons s p ih =>
    unfold probes at *
    rw [List.flatMap_cons,List.length_append,per,ih,List.length_cons,Nat.succ_mul,Nat.add_comm]

def silence (p : List (Device X)) : Code := p.map fun _ => (false,false)

def table (p q : List (Device X)) :=
  (silence q,silence p) :: (probes L marks (p ++ q)).map fun x =>
    (report L lamp q x, report L lamp p x)

theorem zero (p : List (Device X)) (x : X) (off : visible L lamp p x = false) :
    report L lamp p x = silence p := by
  induction p with
  | nil => rfl
  | cons s p ih =>
    simp only [visible,report,List.map_cons,lit,Bool.or_eq_false_iff] at off
    have e : ports L lamp s x = (false,false) := Prod.ext off.1.1 off.1.2
    exact congr (congrArg List.cons e) (ih off.2)

theorem outer (p : List (Device X)) (x : X) (i : Fin 3) (ne : i ≠ 0) :
    report (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) (x,i) = silence p := by
  rw [zero _ _ _ _ (Hidden.hidden L lamp p x i ne)]
  simp only [silence,List.map_map,Function.comp_def]

variable {L lamp marks} {p q : List (Device X)}

theorem listed (a : X) (u v : Code) (m : (u,v) ∈ table L lamp marks p q) :
    ∃ z, report (Hidden.act L) (Hidden.detector lamp) (q.map Hidden.liftRoute) z = u ∧
      report (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) z = v := by
  rcases List.mem_cons.mp m with e|tail
  · obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
    exact ⟨(a,1),outer _ _ _ _ _ (by decide),outer _ _ _ _ _ (by decide)⟩
  obtain ⟨x,_,e⟩ := List.mem_map.mp tail
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
  exact ⟨Hidden.source x,Hidden.same _ _ _ _,Hidden.same _ _ _ _⟩

theorem necessary (a : X) (keep :
    Keeps (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) (q.map Hidden.liftRoute)) :
    valid (table L lamp marks p q) = true := by
  apply (check _).mpr
  intro u v m
  obtain ⟨z,h,k⟩ := listed a _ _ m
  apply recover _ _ _ m
  intro y my
  obtain ⟨w,g,j⟩ := listed a _ _ my
  exact j.symm.trans ((keep _ _ (g.trans h.symm)).trans k)

variable (law : Law L) (cover : ∀ x, lamp x = true → x ∈ marks)
  (ready : ∀ s ∈ p ++ q, Ready L s)
include law cover ready

theorem member (x : X) :
    (report L lamp q x,report L lamp p x) ∈ table L lamp marks p q := by
  have trace (r : List (Device X)) (sub : ∀ s ∈ r, s ∈ p ++ q)
      (yes : visible L lamp r x = true) : x ∈ probes L marks (p ++ q) := by
    obtain ⟨s,m,h⟩ := (triggered _ _).mp yes
    have pos := sub _ m
    apply List.mem_flatMap.mpr
    refine ⟨s,pos,List.mem_flatMap.mpr ?_⟩
    rcases (Bool.or_eq_true _ _).mp h with l|r
    · let a := effect L s.head x
      have eq : x = leftProbe L a s := faithful law _ (witnesses (a := a) (ready _ pos)).1.symm
      exact ⟨a,cover a l,List.mem_cons.mpr (.inl eq)⟩
    · let a := effect L s.drive (effect L s.head x)
      have eq : x = rightProbe L a s :=
        faithful law _ (faithful law _ (witnesses (a := a) (ready _ pos)).2.symm)
      exact ⟨a,cover a r,List.mem_cons.mpr (.inr (List.mem_singleton.mpr eq))⟩
  have recorded (m : x ∈ probes L marks (p ++ q)) :
      (report L lamp q x,report L lamp p x) ∈ table L lamp marks p q :=
    List.mem_cons_of_mem _ (List.mem_map.mpr ⟨x,m,rfl⟩)
  cases u : visible L lamp p x with
  | true => exact recorded (trace p (fun _ h => List.mem_append.mpr (.inl h)) u)
  | false =>
    cases v : visible L lamp q x with
    | true => exact recorded (trace q (fun _ h => List.mem_append.mpr (.inr h)) v)
    | false => rw [zero _ _ _ _ u,zero _ _ _ _ v]; exact List.mem_cons_self

theorem restores (ok : valid (table L lamp marks p q) = true) (z : X × Fin 3) :
    lookup (table L lamp marks p q)
      (report (Hidden.act L) (Hidden.detector lamp) (q.map Hidden.liftRoute) z) =
    some (report (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) z) := by
  apply (check _).mp ok
  obtain ⟨x,i⟩ := z
  by_cases e : i = 0
  · subst i
    rw [show (x,(0 : Fin 3)) = Hidden.source x from rfl,Hidden.same,Hidden.same]
    exact member law cover ready x
  rw [outer _ _ _ _ _ e,outer _ _ _ _ _ e]
  exact List.mem_cons_self

theorem exactTest (a : X) : valid (table L lamp marks p q) = true ↔
    Keeps (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) (q.map Hidden.liftRoute) := by
  refine ⟨?_,necessary a⟩
  intro ok x y eq
  have left := restores law cover ready ok x
  rw [eq, restores law cover ready ok y] at left
  exact (Option.some.inj left).symm

theorem readBack {z : X} (ok : valid (table L lamp marks p q) = true) :
    lookup (table L lamp marks p q) (report L lamp q z) = some (report L lamp p z) :=
  (check _).mp ok _ _ (member law cover ready z)

/-- Only real stimuli count as new distinctions. -/
def observe (L : X → X → X) (lamp : X → Bool) (a : X) (r : List (Device X)) (z : X) :=
  report L lamp r (L z (L a a))

def gain (L : X → X → X) (lamp : X → Bool) (marks : List X) (a : X)
    (p q : List (Device X)) (signals : List X) :=
  valid (table L lamp marks p q) && signals.any fun x => signals.any fun y =>
    decide (observe L lamp a p x = observe L lamp a p y) &&
      decide (observe L lamp a q x ≠ observe L lamp a q y)

theorem strict (a : X) (signals : List X) :
    gain L lamp marks a p q signals = true ↔
      Keeps (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) (q.map Hidden.liftRoute) ∧
      ∃ x ∈ signals, ∃ y ∈ signals,
        observe L lamp a p x = observe L lamp a p y ∧
        observe L lamp a q x ≠ observe L lamp a q y := by
  simp only [gain,Bool.and_eq_true,exactTest law cover ready a,List.any_eq_true,decide_eq_true_eq]

section
open ActicaReturnFamily
omit law cover ready in
theorem overlapFive :
    let detector := fun x : Fin 5 => decide (x = 0 ∨ x = 1)
    let u : Device (Fin 5) := ⟨(3,4),(0,0),(4,0)⟩
    let v : Device (Fin 5) := ⟨(1,2),(3,0),(4,0)⟩
    let w : Device (Fin 5) := ⟨(3,4),(3,2),(1,2)⟩
    let short := [u,w]
    let full := [u,v,w]
    (∀ x, visible reflect detector short x = true) ∧
    audit reflect detector 0 full short = true ∧
    ¬ Keeps reflect detector full short ∧
    valid (table reflect detector [0,1] full short) = false ∧
    gain reflect detector [0,1] 0 short full [0,3] = true := by
  dsimp only
  refine ⟨?_,by decide,?_,by decide,by decide⟩
  · intro x
    rcases (show x = 0 ∨ x = 1 ∨ x = 2 ∨ x = 3 ∨ x = 4 by omega)
      with rfl|rfl|rfl|rfl|rfl <;> decide
  · intro h
    exact absurd (h 0 1 (by decide)) (by decide)
end

end UHM.ContactTrace.Panel.Decoder
