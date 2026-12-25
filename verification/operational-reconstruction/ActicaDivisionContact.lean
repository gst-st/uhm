import ActicaDivisionAccess
import ActicaDivisionService
set_option autoImplicit false

/-! A comparison resolves every attained cut. Neither side carries
a label into the next step. An unresolved tie returns the intact
quantity. An explicit erasure instead has a different predictive law. -/
namespace UHM.DivisionContact
open StockScale Necessity DivisionRule DivisionAccess
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)
variable {Q X A I Y : Type} [Zero Q] [Add Q]

def Record (G : Q → Prop) (back : Bool) (W : Q → Q → Prop) (c z : Q) :=
  ∃ x y, Reach G back (c+c) x y ∧
    ((W x y ∧ z = x) ∨ (W y x ∧ z = y) ∨ (x = y ∧ z = x+y))

def Erasing (G : Q → Prop) (back : Bool) (W : Q → Q → Prop) (c : Q) (v : Option Q) :=
  ∃ x y, Reach G back (c+c) x y ∧
    ((W x y ∧ v = some x) ∨ (W y x ∧ v = some y) ∨ (x = y ∧ v = none))

/-- Reach either order. Withholding the location of the winning port
can reduce the transfer requirements compared with full accessibility. -/
def Available (G : Q → Prop) (back : Bool) (c : Q) :=
  ∀ z r, z+r = c+c → Strict z r → Reach G back (c+c) z r ∨ Reach G back (c+c) r z

variable (s : Scale Q) {G : Q → Prop} {back : Bool} {W : Q → Q → Prop} {c z : Q}
include s

theorem oneDirection :
    Available G false c ↔ ∀ z r, z+r = c+c → Strict z r → Generated G r ∨ Generated G z := by
  constructor
  · intro access z r total win
    exact (access z r total win).imp (fun h => ((oneWay _ _ s _ _).mp h).2)
      (fun h => ((oneWay _ _ s _ _).mp h).2)
  intro gen z r total win
  exact (gen z r total win).imp (realize _ _ _ s total)
    (realize _ _ _ s ((s.comm r z).trans total))

omit s in
theorem allCuts (h : Saturated G back (c+c)) : Available G back c :=
  fun x y total _ => .inl (h x y total)

variable (v : Verdict W) (pool : Unopposed W)
include v pool

theorem exactRange (p : c ≠ 0) :
    (∀ z, Record G back W c z ↔ Band c c z) ↔ Available G back c := by
  constructor
  · intro reach z r h win
    have inside : Band c c z := (NecessityReturn.division s).mpr ⟨r,h.symm,win⟩
    obtain ⟨x,y,k,choice⟩ := (reach z).mpr inside
    have t := conserved G back (c+c) s k
    rcases choice with ⟨_,rfl⟩|⟨_,rfl⟩|⟨_,rfl⟩
    · rw [s.cancel z _ _ (t.trans h.symm)] at k
      exact .inl k
    · rw [s.cancel z _ _ (((s.comm _ _).trans t).trans h.symm)] at k
      exact .inr k
    · have z0 := s.cancel (x+y) r 0 (h.trans (t.symm.trans (s.rightEmpty _).symm))
      rw [t,z0]
      exact .inl .start
  intro access z
  rw [NecessityReturn.division s]
  constructor
  · rintro ⟨x,y,k,choice⟩
    have t := conserved G back (c+c) s k
    rcases choice with ⟨u,rfl⟩|⟨u,rfl⟩|⟨_,rfl⟩
    · exact ⟨y,t.symm,(forced s v pool _ _).mp u⟩
    · exact ⟨x,t.symm.trans (s.comm _ _),(forced s v pool _ _).mp u⟩
    · rw [t]
      exact (NecessityReturn.division s).mp (high s c p)
  rintro ⟨r,e,h⟩
  have f := (forced s v pool _ _).mpr h
  rcases access z r e.symm h with k|k
  · exact ⟨z,r,k,.inl ⟨f,rfl⟩⟩
  exact ⟨r,z,k,.inr (.inl ⟨f,rfl⟩)⟩

/-- Avoid assuming independence of the two outputs or imposing a
distribution. Equality is of sets of possible retained records. -/
theorem records (p : c ≠ 0) (a : Available G back c) :
    Record G back W c = Band c c :=
  funext fun z => propext ((exactRange s v pool p).mpr a z)

omit s v pool in
theorem commonErasure {S : System X A I Y} {o : X} {f : List A → Q}
    {D : Device (Option Q) A I Y}
    (h : Reliable S o (fun p => Erasing G back W (f p)) D)
    (ties : ∀ p, Reach G back (f p+f p) (f p) (f p)) : Size S o 1 := by
  have blank (p) : Erasing G back W (f p) none :=
    ⟨_,_,ties p,.inr (.inr ⟨rfl,rfl⟩)⟩
  refine ⟨[atWord S o []],rfl,fun p => List.mem_singleton.mpr ?_⟩
  exact h.same ⟨none,blank p,blank []⟩

omit v pool

/-- The same physical records serve as the input to the receiver and
as the target of an actual return. Neither the interval law nor the
endpoint inequality is a field of this model. -/
def Transfer (S : System X A I Y) (o : X) (R : Q → Q → Prop) (a b : Q) :=
  ∃ f : List A → Q, f [] = a ∧ (∀ p, f p ≠ 0 ∧ Fits (f p+f p) b) ∧
    ∃ D, Reliable S o (fun p => R (f p)) D ∧
      ∀ p z, R (f p) z → DivisionBatch.Service D (R (f [])) z

variable {S : System X A I Y} {o : X} {a b : Q} {n : Nat}
    {R : Q → Q → Prop} (valid : ∀ c, c ≠ 0 → Fits (c+c) b → R c = Band c c)

theorem reduction (rangeLaw : ∀ c, c ≠ 0 → Fits (c+c) b → R c = Band c c) :
    Transfer S o R a b ↔ DivisionBatch.Sustained S o a b := by
  have eq (f : List A → Q) (h : ∀ p, f p ≠ 0 ∧ Fits (f p+f p) b) :
      (fun p => R (f p)) = NecessityReturn.signal f :=
    funext fun p => rangeLaw _ (h p).1 (h p).2
  constructor
  · rintro ⟨f,init,h,D,ok,run⟩
    rw [eq f h] at ok
    rw [rangeLaw _ (h []).1 (h []).2,init] at run
    exact ⟨f,init,fun p => (h p).2,D,ok,fun p z k => run p z
      (by rw [rangeLaw _ (h p).1 (h p).2]; exact k)⟩
  rintro ⟨f,init,h,D,ok,run⟩
  have out (p) : f p ≠ 0 ∧ Fits (f p+f p) b := by
    refine ⟨?_,h p⟩
    obtain ⟨_,bad,e⟩ := ok.present p
    intro m
    apply bad
    rw [m,s.empty] at e
    rw [m]
    exact e
  rw [← eq f out] at ok
  refine ⟨f,init,out,D,ok,?_⟩
  intro p z k
  rw [rangeLaw _ (out []).1 (out []).2,init]
  rw [rangeLaw _ (out p).1 (out p).2] at k
  exact run p z k

include valid in
theorem criterion [DecidableEq Y] (pa : a ≠ 0) (lim : NecessityReturn.Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Transfer S o R a b ↔ Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] :=
  (reduction s valid).trans (DivisionBatch.classification s pa lim cs menu is tests)

end UHM.DivisionContact
