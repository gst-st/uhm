import ActicaWireCalibration
set_option autoImplicit false

/-! A cold source contains no compiled circuit and no table of readings.
Its two stocks of prior structure are explicit: the search law over an
ordered action alphabet and the physical three-site interface. -/
namespace OperationalNetwork.Actica.Wire
open SingleRun.Inquiry SingleRun.Inquiry.Engine Autonomy

inductive Stage (A B : Type) where
  | grow (payload : Site → A) (book : Book) (depth : Nat)
  | active (circuit : Circuit A B) (s : Panel A B)

namespace Bus
variable {K P A B : Type} [DecidableEq K] [DecidableEq A] [DecidableEq B]
  (U : Bus P K) (H : Arena A) (f : A → B)

def attach (z : Site → A) (c : Book) (n : Nat) : Stage A B :=
  let data := U.train H f c n z
  match data.1 with
  | none => .grow data.2 c (n+1)
  | some d => .active d ⟨.clean d.wipe,false,data.2,c⟩

def react : Stage A B → Option (List B) × Stage A B
  | .grow z c n =>
    let (b,y) := U.inspect H f c z
    (none, if agrees b c then U.attach H f y b n else .grow y b n)
  | .active d s =>
    let event := U.operate d f s
    (event.1,.active d event.2)

def next (s : Stage A B) := (U.react H f s).2

def Viable := U.possible ∧ Prepare.Blank H ∧ Won H f (demands H f)

def Rooted (x b : A) (s : Stage A B) :=
  ∃ d p k, s = Stage.active d p ∧ compile H f k = some d ∧ U.ready p.book ∧
    view p = root d x (view p).work b

local notation "F" => U.next H f
local notation "L" => learn U.letters U.G U.port H f slots U.width

variable (h : Contrast f)
include h

omit h in
theorem cold (z : Site → A) (c : Book) (n : Nat) :
    F (.grow z c n) = if agrees (L z c) c then U.attach H f z c n
      else .grow z (L z c) n := by
  simp only [next,react,inspectLaw]
  split
  next eq => rw [(agreeIff ..).mp eq]
  rfl

theorem enabled (z : Site → A) (c : Book) :
    agrees (L z c) c = true ↔ U.ready c :=
  (agreeIff ..).trans (fixed U.letters U.G U.port H f slots U.width List.mem_finRange h z c)

theorem wire (z : Site → A) (c : Book) (n : Nat) (cover : U.possible) :
    ∃ j ≤ U.widthTime, ∃ b, U.ready b ∧ run F j (.grow z c n) = .grow z b n := by
  have aim (l : Nat) :
      (∃ j ≤ l, ∃ b, U.ready b ∧ run F j (.grow z c n) = .grow z b n) ∨
      run F l (.grow z c n) = .grow z (run (L z) l c) n := by
    induction l with
    | zero => exact .inr rfl
    | succ l ih =>
      rcases ih with ⟨j,lt,ok⟩|eq
      · exact .inl ⟨j,Nat.le_succ_of_le lt,ok⟩
      cases e : agrees (L z (run (L z) l c)) (run (L z) l c) with
      | true => exact .inl ⟨l,Nat.le_succ _,_,(U.enabled H f h _ _).mp e,eq⟩
      | false =>
        right
        rw [append,eq,append]
        change F (.grow _ _ _) = _
        rw [U.cold H f,e]
        rfl
  rcases aim U.widthTime with hit|eq
  · exact hit
  exact ⟨_,Nat.le_refl _,_,settles U.letters U.G U.port H f slots U.width U.full
    List.mem_finRange h z c cover,eq⟩

theorem attempt (z : Site → A) (c : Book) (n : Nat) (link : U.ready c) :
    (Rooted U H f (z 0) (z 2) (F (.grow z c n))) ∨
    (compile H f n = none ∧ ∃ y, y 0 = z 0 ∧ y 2 = z 2 ∧
      F (.grow z c n) = .grow y c (n+1)) := by
  obtain ⟨eq,a,b⟩ := U.trained H f c link n z
  rw [U.cold H f,(U.enabled H f h z c).mpr link]
  simp only [↓reduceIte,attach,eq]
  cases hit : compile H f n with
  | none => exact .inr ⟨rfl,_,a,b,rfl⟩
  | some d =>
    left
    refine ⟨d,_,n,rfl,hit,link,?_⟩
    change Cell.mk _ ((U.train H f c n z).2 0) _ ((U.train H f c n z).2 2) = _
    rw [a,b]
    rfl

omit h [DecidableEq K] in
theorem sufficient (blank : Prepare.Blank H) (yes : Won H f (demands H f))
    (n : Nat) (late : horizon H ≤ n) : (compile H f n).isSome := by
  apply compilationIff.mpr
  refine ⟨blank,decision.mp ?_⟩
  induction late with
  | refl => exact saturation.mpr yes
  | step _ ih => exact extend ih

theorem grow (blank : Prepare.Blank H) (yes : Won H f (demands H f))
    (c : Book) (link : U.ready c) (z : Site → A) (n : Nat) :
    ∃ j ≤ horizon H + 1, Rooted U H f (z 0) (z 2) (run F j (.grow z c n)) := by
  have seek (t : Nat) (y : Site → A) (i : Nat) (l : horizon H ≤ i+t) :
      ∃ j ≤ t+1, Rooted U H f (y 0) (y 2) (run F j (.grow y c i)) := by
    induction t generalizing y i with
    | zero =>
      rcases U.attempt H f h y c i link with ok|⟨miss,_⟩
      · exact ⟨1,Nat.le_refl _,ok⟩
      have p := sufficient H f blank yes i l
      rw [miss] at p
      contradiction
    | succ t ih =>
      rcases U.attempt H f h y c i link with ok|⟨_,v,a,b,eq⟩
      · exact ⟨1,by omega,ok⟩
      obtain ⟨j,le,ok⟩ := ih v (i+1) (by omega)
      refine ⟨j+1,by omega,?_⟩
      rw [run,eq,← a,← b]
      exact ok
  exact seek _ z n (by omega)

theorem ignition (viable : Viable U H f) (z : Site → A) (c : Book) (n : Nat) :
    ∃ j ≤ U.widthTime + (horizon H + 1),
      Rooted U H f (z 0) (z 2) (run F j (.grow z c n)) := by
  obtain ⟨i,lt,b,link,atB⟩ := U.wire H f h z c n viable.1
  obtain ⟨j,le,done⟩ := U.grow H f h viable.2.1 viable.2.2 b link z n
  exact ⟨i+j,Nat.add_le_add lt le,by rw [append,atB]; exact done⟩

/-- Necessity is checked on actual entry into the active mode, with
no certificate of readiness or correctness assumed of the endpoint. -/
theorem enterIff (z : Site → A) (c : Book) (n : Nat) :
    (∃ j d p, run F j (.grow z c n) = .active d p) ↔ Viable U H f := by
  constructor
  · rintro ⟨j,d,p,eq⟩
    induction j generalizing z c n with
    | zero => cases eq
    | succ j ih =>
      rw [run] at eq
      cases flag : agrees (L z c) c with
      | false =>
        rw [U.cold H f z c n,flag] at eq
        exact ih _ _ _ eq
      | true =>
        have link := (U.enabled H f h z c).mp flag
        rcases U.attempt H f h z c n link with ⟨_,_,k,_,ok,_⟩|⟨_,_,_,_,more⟩
        · have success := compilationIff.mp (Option.isSome_iff_exists.mpr ⟨_,ok⟩)
          obtain ⟨blank,C,q,_,exactQ⟩ := success
          exact ⟨U.necessary link,blank,C,q,exactQ⟩
        rw [more] at eq
        exact ih _ _ _ eq
  intro yes
  obtain ⟨j,_,d,p,_,eq,_⟩ := U.ignition H f h yes z c n
  exact ⟨j,d,p,eq⟩

#print axioms enterIff
#print axioms ignition
end Bus
end OperationalNetwork.Actica.Wire
