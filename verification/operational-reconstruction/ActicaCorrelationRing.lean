import ActicaCorrelationAge
import ActicaFluctuation
import ActicaIssuedContact
set_option autoImplicit false

/-! A finite environment recirculates without a reset. The elementary
collision is a reversible controlled flip. No independence axiom or
additional intake after the launch occurs in the transition. -/
namespace UHM.CorrelationRing
open OrientationBias CorrelationAge

abbrev Site := Bool × List Bool

def tick : Site → Site
  | (s,[]) => (s,[])
  | (s,b::l) => (s ^^ b, l ++ [b])

def turn (x : Site) : Site := (x.1,x.2.reverse)

def ring : Motion Site where
  step := tick
  turn := turn
  back := turn ∘ tick ∘ turn
  invol := by intro x; simp [turn]
  flip := by intro x; simp [turn]
  undo := by
    rintro ⟨s,_|⟨b,l⟩⟩
    · rfl
    cases s <;> cases b <;> simp [tick,turn]

def width (x : Site) := x.2.length

theorem stable (x : Site) : width (tick x) = width x := by
  rcases x with ⟨s,_|⟨b,l⟩⟩
  · rfl
  simp [tick,width]

def parity : List Bool → Bool
  | [] => false
  | b::l => b ^^ parity l

theorem sweep (s : Bool) (l tail : List Bool) :
    Nat.repeat tick l.length (s,l ++ tail) = (s ^^ parity l, tail ++ l) := by
  induction l generalizing s tail with
  | nil => simp [parity,Nat.repeat]
  | cons b l ih =>
    rw [List.length_cons,Nat.add_comm,join]
    change Nat.repeat tick l.length (s ^^ b, (l ++ tail) ++ [b]) = _
    rw [List.append_assoc,ih,parity,List.append_assoc]
    cases s <;> cases b <;> cases parity l <;> rfl

theorem lap (s : Bool) (l : List Bool) :
    Nat.repeat tick l.length (s,l) = (s ^^ parity l,l) := by
  simpa using sweep s l []

theorem echo (x : Site) :
    Nat.repeat tick (width x + width x) x = x := by
  rcases x with ⟨s,l⟩
  rw [join]
  change Nat.repeat tick l.length (Nat.repeat tick l.length (s,l)) = _
  rw [lap,lap]
  cases s <;> cases parity l <;> rfl

/-- After a complete lap the old prefix cancels on renewed contact. -/
theorem replaySuffix (s : Bool) (l tail : List Bool) :
    Nat.repeat tick ((l ++ tail).length + l.length) (s,l ++ tail) =
      (s ^^ parity tail,tail ++ l) := by
  have add : parity (l ++ tail) = (parity l ^^ parity tail) := by
    induction l with
    | nil => simp [parity]
    | cons b l ih =>
      rw [List.cons_append,parity,ih,parity]
      cases b <;> cases parity l <;> cases parity tail <;> rfl
  rw [join,lap,sweep,add]
  cases s <;> cases parity l <;> cases parity tail <;> rfl

/-- Gap of the two masses is a complete concentration statistic for
a binary observation at fixed total. Rows are spins, columns contacts. -/
theorem disperse (a b c d : Nat) :
    gap (a+d) (b+c) ≤ gap (a+b) (c+d) ↔
      (c ≤ a ∧ d ≤ b) ∨ (a ≤ c ∧ b ≤ d) := by
  unfold gap
  constructor
  · intro h
    rcases Nat.lt_trichotomy a c with less|same|more
    · exact .inr ⟨by omega,by omega⟩
    · rcases Nat.le_total b d with le|le
      · exact .inr ⟨Nat.le_of_eq same,le⟩
      · exact .inl ⟨Nat.le_of_eq same.symm,le⟩
    · exact .inl ⟨by omega,by omega⟩
  rintro (⟨_,_⟩|⟨_,_⟩) <;> omega

theorem strict (a b c d : Nat) :
    gap (a+d) (b+c) < gap (a+b) (c+d) ↔
      (c < a ∧ d < b) ∨ (a < c ∧ b < d) := by
  unfold gap
  constructor
  · intro h
    rcases Nat.lt_or_ge a c with less|le
    · exact .inr ⟨less,by omega⟩
    · exact .inl ⟨by omega,by omega⟩
  rintro (⟨_,_⟩|⟨_,_⟩) <;> omega

def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => ((words n).map (false :: ·)) ++ ((words n).map (true :: ·))

def sites (n : Nat) : List Site :=
  ((words n).map (false,·)) ++ ((words n).map (true,·))

theorem lengthWord (n : Nat) (l : List Bool) : l ∈ words n ↔ l.length = n := by
  induction n generalizing l with
  | zero => simp [words]
  | succ n ih =>
    rw [words,List.mem_append,List.mem_map,List.mem_map]
    constructor
    · rintro (⟨v,h,rfl⟩|⟨v,h,rfl⟩) <;> exact congrArg Nat.succ ((ih v).mp h)
    intro len
    cases l with
    | nil => exact False.elim (Nat.succ_ne_zero n len.symm)
    | cons b v =>
      have mem := (ih v).mpr (Nat.succ.inj len)
      cases b
      · exact .inl ⟨v,mem,rfl⟩
      · exact .inr ⟨v,mem,rfl⟩

theorem lengthSite (n : Nat) (x : Site) : x ∈ sites n ↔ width x = n := by
  rw [sites,List.mem_append,List.mem_map,List.mem_map]
  constructor
  · rintro (⟨v,h,rfl⟩|⟨v,h,rfl⟩) <;> exact (lengthWord n v).mp h
  intro len
  rcases x with ⟨s,l⟩
  have mem := (lengthWord n l).mpr len
  cases s
  · exact .inl ⟨l,mem,rfl⟩
  · exact .inr ⟨l,mem,rfl⟩

private theorem double {A B : Type} {l : List A} (nd : l.Nodup) (f g : A → B)
    (i : Function.Injective f) (j : Function.Injective g) (sep : ∀ a b, f a ≠ g b) :
    (l.map f ++ l.map g).Nodup := by
  rw [List.Nodup,List.pairwise_append]
  refine ⟨List.Pairwise.map _ (fun _ _ ne eq => ne (i eq)) nd,
    List.Pairwise.map _ (fun _ _ ne eq => ne (j eq)) nd,?_⟩
  intro a ha b hb
  obtain ⟨x,_,rfl⟩ := List.mem_map.mp ha
  obtain ⟨y,_,rfl⟩ := List.mem_map.mp hb
  exact sep x y

theorem catalogue (n : Nat) : (sites n).Nodup ∧ Closed (sites n) ring.step ∧
    Closed (sites n) ring.turn := by
  have nd : (words n).Nodup := by
    induction n with
    | zero => simp [words]
    | succ n ih =>
      rw [words]
      exact double ih _ _ (by intro x y; simp) (by intro x y; simp) (by simp)
  have once : (sites n).Nodup :=
    double nd _ _ (by intro x y; simp) (by intro x y; simp) (by simp)
  have perm (f g : Site → Site) (inv : ∀ x, g (f x) = x) (st : ∀ x, width (f x) = width x) :
      Closed (sites n) f := by
    apply Fluctuation.reorder _ _ (List.length_map _)
    · exact List.Pairwise.map _ (fun x y ne h =>
        ne ((inv x).symm.trans ((congrArg g h).trans (inv y)))) once
    · intro y mem
      obtain ⟨x,h,rfl⟩ := List.mem_map.mp mem
      rw [lengthSite,st]
      exact (lengthSite n x).mp h
  exact ⟨once,perm _ _ ring.undo stable,perm _ _ ring.invol (by simp [width,ring,turn])⟩

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact

/-- The parity law concerns completed activations of this same
self-application, including if some offers were refused. -/
theorem issued (s : Bool) (l tail : List Bool) (r : Nat → Nat) (t : Nat)
    (time : paid r t = l.length) :
    let x := (s,l ++ tail)
    let R := Rooted.rooted tick x
    let A := Rooted.realization tick width
    let C := Rooted.certificate tick width stable
    let y := (s ^^ parity l,tail ++ l)
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc x) ∧
    (Nat.repeat (update C) (paid r t) (⟨x,trivial⟩ : State A)).val = y ∧
    Nat.repeat (fun a => R.act a a) (paid r t) (Loom.loc x) = Loom.loc y ∧
    A.sem y = A.sem x := by
  have eq : IssuedContact.trace tick width (s,l ++ tail) r t =
      (s ^^ parity l,tail ++ l) := by
    rw [count,time]
    exact sweep s l tail
  have h := bridge tick width (s,l ++ tail) r stable t
  rw [eq] at h
  exact h

end UHM.CorrelationRing
