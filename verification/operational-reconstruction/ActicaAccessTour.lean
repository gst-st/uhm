import ActicaReturnWitness
import ActicaAccessReserve
set_option autoImplicit false

/-! An observed closed tour suffices for return. A single tour does
not test the cost of alternatives. Close a prefix with and without
a short circuit, using the same tail. -/
namespace UHM.AccessTour
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open StockScale StockPool StockReturn AccessLoop
variable {X A I Y : Type} (S : System X A I Y) (o : X)

def Visits (w : List A) (x : X) := ∃ u v, w = u++v ∧ run S u o = x

def Tour := ∃ w, run S w o = o ∧ ∀ x, ReachReturn.Reach S o x → Visits S o w x

theorem returns (h : Tour S o) : ReachReturn.Returns S o := by
  obtain ⟨w,back,all⟩ := h
  intro x r
  obtain ⟨u,v,e,rfl⟩ := all x r
  rw [e,append] at back
  exact ⟨v,back⟩

theorem tourIff (xs : List X) (exactList : ∀ x, x ∈ xs ↔ ReachReturn.Reach S o x) :
    Tour S o ↔ ReachReturn.Returns S o := by
  refine ⟨returns S o,fun back => ?_⟩
  have visit (ys : List X) (sub : ∀ y ∈ ys, ReachReturn.Reach S o y) :
      ∃ w, run S w o = o ∧ ∀ x ∈ ys, Visits S o w x := by
    induction ys with
    | nil => exact ⟨[],rfl,fun x h => by contradiction⟩
    | cons y ys ih =>
      have hit := sub y (.head _)
      obtain ⟨p,f⟩ := hit
      obtain ⟨r,b⟩ := back y ⟨p,f⟩
      obtain ⟨w,e,all⟩ := ih (fun x m => sub x (.tail _ m))
      refine ⟨(p++r)++w,by rw [append,append,f,b,e],?_⟩
      intro x m
      rcases List.mem_cons.mp m with m|m
      · exact ⟨p,r++w,List.append_assoc _ _ _,f.trans m.symm⟩
      obtain ⟨u,v,rfl,atX⟩ := all x m
      exact ⟨(p++r)++u,v,(List.append_assoc _ _ _).symm,by rw [append,append,f,b,atX]⟩
  obtain ⟨w,e,h⟩ := visit xs (fun x => (exactList x).mp)
  exact ⟨w,e,fun x m => h x ((exactList x).mpr m)⟩

variable {Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d)

def Recovery := ReachReturn.Returns (ReachReturn.classes (panel P) o) (atWord (panel P) o [])

/-- The strict cutoff counts the whole word including its return. -/
def RootChecks (n : Nat) := ∀ (w : List X), w.length < n →
  Same P (run (lab P) w o) o → spent P w o = made P w o

variable (s : Scale Q)
include s

theorem twoRuns (xs : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o xs)
    (back : Recovery o P) (roots : RootChecks o P (xs.length + xs.length)) :
    Circuits P o xs.length := by
  intro u v _ bound eq
  have all (x) : x ∈ xs := Quotient.inductionOn x cover
  obtain ⟨r,lt,ret⟩ := ReachReturn.shortClassReturn _ _ xs all back u
  rw [runPanel,runPanel] at ret
  have loop := (loopIff P o u v).mp eq
  obtain ⟨same,l,t⟩ := tail P loop r
  have a := roots (u++r) (by rw [List.length_append]; omega) (by rw [appendRun]; exact ret)
  have b := roots (u++(v++r)) (by simp only [List.length_append]; omega)
    (by rw [appendRun,appendRun]; exact equivalent_trans _ same ret)
  funext i
  have e := congrFun a i
  have f := congrFun b i
  simp only [spent,made] at l t e f
  rw [join P s,join P s] at e
  rw [join P s _ _ u,join P s _ _ u,join P s _ _ v r,join P s _ _ v r,l,t,
    s.comm (tally P (debit P) v _ i),s.comm (tally P (credit P) v _ i),
    ← s.assoc,← s.assoc,e] at f
  exact s.cancel _ _ _ f

theorem rooted (xs : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o xs)
    (back : Recovery o P) (B : Fin d → Q) :
    Solvent P o B ↔ RootChecks o P (xs.length + xs.length) ∧ Short P o xs.length B := by
  refine ⟨fun h => ⟨fun w _ e => balance P o s h [] w e,fun w _ => h w⟩,?_⟩
  exact fun h => (criterion P o s xs cover B).mpr ⟨twoRuns o P s xs cover back h.1,h.2⟩

/-- The residual depends on the prediction class alone. The hidden
trajectory need never repeat. -/
theorem residual {B : Fin d → Q} (pay : Solvent P o B) (back : Recovery o P)
    (u v : List X) (eq : atWord (panel P) o u = atWord (panel P) o v)
    (i : Fin d) (p q : Q)
    (a : spent P u o i + p = B i + made P u o i)
    (b : spent P v o i + q = B i + made P v o i) : p = q := by
  obtain ⟨r,ret⟩ := (ReachReturn.classReturn _ _).mp back v
  have h := (AccessProfile.same _ _ _ _).mp eq
  rw [runPanel,runPanel] at h ret
  obtain ⟨same,l,t⟩ := tail P h r
  have settle (w : List X) (z : Q) (e : spent P w o i + z = B i + made P w o i)
      (f : Same P (run (lab P) r (run (lab P) w o)) o) :
      spent P r (run (lab P) w o) i + B i = made P r (run (lab P) w o) i + z := by
    have c := congrFun (balance P o s pay [] (w++r)
      (by rw [appendRun]; exact f)) i
    change spent P (w++r) o i = made P (w++r) o i at c
    unfold spent made at c e ⊢
    rw [join P s,join P s] at c
    apply s.cancel (tally P (debit P) w o i)
    rw [← s.assoc,c,s.assoc,s.comm (tally P (credit P) r _ i) (B i),
      ← s.assoc,s.comm (tally P (credit P) w _ i) (B i),← e,s.assoc,
      s.comm z]
  have left := settle u p a (equivalent_trans _ same ret)
  rw [l,t] at left
  exact s.cancel _ _ _ (left.symm.trans (settle v q b ret))

end UHM.AccessTour
