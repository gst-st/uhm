import ActicaAccessTour
set_option autoImplicit false

/-! The observer of the embedded action and the reserve of its classes.
No representative history is chosen and no quotient equality is assumed
decidable. -/
namespace UHM.AccessLaw
open StockScale StockPool StockReturn AccessLoop AccessTour
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d) (o : X)

/-- Instrument the free joint realization, including words of commands
off the self-application orbit. -/
def instrument : System (Nat × Option X) X (X × Fin d) (Q × Q) where
  step := (applied P).step
  read i z := match z.2 with
  | none => (0,0)
  | some x => (panel P).read i x

theorem embedded : FreeLaw.Joint (FreeLaw.lift P.act) ∧
    ∀ x y, Equivalent (instrument P) (FreeLaw.embed x) (FreeLaw.embed y) ↔ Same P x y := by
  obtain ⟨j,h⟩ := sector P
  have e (w : List X) (x : X) :
      run (instrument P) w (FreeLaw.embed x) = FreeLaw.embed (run (panel P) w x) := by
    have equal (z) : run (instrument P) w z = run (applied P) w z := by
      induction w generalizing z with
      | nil => rfl
      | cons a w ih => exact ih _
    rw [equal,h,runPanel]
  refine ⟨j,fun x y => ?_⟩
  rw [Same,equivalent_iff_all_words,equivalent_iff_all_words]
  exact ⟨fun h i w => by have t := h i w; rw [e,e] at t; exact t,
    fun h i w => by rw [e,e]; exact h i w⟩

variable (B : Fin d → Q)

/-- The candidate relation uses only complete observed histories. -/
def Stock (z : Reach (panel P) o) (i : Fin d) (p : Q) := ∃ w,
  atWord (panel P) o w = z ∧ spent P w o i + p = B i + made P w o i

def Law :=
  (∀ z i, ∃ p, Stock P o B z i p ∧ ∀ q, Stock P o B z i q → p = q) ∧
  ∀ z i a p q, Stock P o B z i p → Stock P o B (push (panel P) o a z) i q →
    let response := see (panel P) o (a,i) z
    Fits response.1 p ∧ response.1 + q = p + response.2

variable (s : Scale Q)
include s

theorem criterion (back : Recovery o P) : Solvent P o B ↔ Law P o B := by
  constructor
  · intro pay
    have unique (z i p q) (a : Stock P o B z i p) (b : Stock P o B z i q) : p = q := by
      obtain ⟨u,e,l⟩ := a
      obtain ⟨v,f,r⟩ := b
      exact residual o P s pay back u v (e.trans f.symm) i p q l r
    constructor
    · intro z
      refine Quotient.inductionOn z fun w i => ?_
      obtain ⟨p,e⟩ := covered P o B s pay w i
      have a : Stock P o B (atWord (panel P) o w) i p := ⟨w,rfl,e.symm⟩
      exact ⟨p,a,fun q => unique _ _ _ q a⟩
    intro z i a p q l r
    obtain ⟨w,rfl,e⟩ := l
    have draw := s.subtract (show Fits (spent P w o i + debit P a (run (lab P) w o) i)
      (spent P w o i + p) by rw [e]; exact pay w a i)
    let x := run (lab P) w o
    obtain ⟨t,h⟩ := draw
    have next : Stock P o B (push (panel P) o a (atWord (panel P) o w)) i
        (t + credit P a x i) := by
      refine ⟨w++[a],rfl,?_⟩
      unfold spent made at e ⊢
      rw [join P s,join P s]
      simp only [tally,s.rightEmpty]
      unfold x
      rw [s.assoc,← s.assoc (debit P a _ i),← h,← s.assoc,e,s.assoc]
    have val := unique _ _ _ _ next r
    change Fits (debit P a (run (panel P) w o) i) p ∧
      debit P a (run (panel P) w o) i + q = p + credit P a (run (panel P) w o) i
    rw [runPanel,← val]
    exact ⟨⟨t,h⟩,by unfold x; rw [h,s.assoc]⟩
  intro law
  have continuation (u : List X) (a : X) (i : Fin d) (p : Q)
      (l : spent P u o i + p = B i + made P u o i) :
      Fits (debit P a (run (lab P) u o) i) p ∧
        ∃ q, spent P (u++[a]) o i + q = B i + made P (u++[a]) o i := by
    obtain ⟨q,r,_⟩ := law.1 (push (panel P) o a (atWord (panel P) o u)) i
    have f := law.2 _ i a p q ⟨u,rfl,l⟩ r
    change Fits (debit P a (run (panel P) u o) i) p ∧
      debit P a (run (panel P) u o) i + q = p + credit P a (run (panel P) u o) i at f
    rw [runPanel] at f
    refine ⟨f.1,q,?_⟩
    unfold spent made at l ⊢
    rw [join P s,join P s]
    simp only [tally,s.rightEmpty]
    rw [s.assoc,f.2,← s.assoc,l,s.assoc]
  intro w a i
  have existsR (u t : List X) (p : Q) (l : spent P u o i + p = B i + made P u o i) :
      ∃ q, spent P (u++t) o i + q = B i + made P (u++t) o i := by
    induction t generalizing u p with
    | nil => rw [List.append_nil]; exact ⟨p,l⟩
    | cons c t ih =>
      obtain ⟨q,e⟩ := (continuation u c i p l).2
      have r := ih _ _ e
      rw [List.append_assoc] at r
      exact r
  obtain ⟨p,h⟩ := existsR [] w (B i) ((s.empty _).trans (s.rightEmpty _).symm)
  rw [List.nil_append] at h
  rw [← h]
  exact s.add (s.refl _) (continuation w a i p h).1

end UHM.AccessLaw
