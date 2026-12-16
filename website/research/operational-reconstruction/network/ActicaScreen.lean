import ActicaDemand
import ActicaWireBirth
set_option autoImplicit false

/-! Unknown routing. Observations license the largest sound acceptance
region on realized data. Exact loss makes it decidable by blind probes. -/
namespace OperationalNetwork.Actica.Wire
open SingleRun.Inquiry
variable {X D I P K A B : Type}

/-- Demand a witness to exclude vacuous authorization on impossible data. -/
def admit (record : X → D) (goal : X → Prop) (d : D) :=
  (∃ x, record x = d) ∧ ∀ x, record x = d → goal x

theorem largest (record : X → D) (goal : X → Prop) (policy : D → Prop) :
    (∀ x, policy (record x) → goal x) ↔ (∀ x, policy (record x) → admit record goal (record x)) := by
  constructor
  · exact fun h x yes => ⟨⟨x,rfl⟩,fun y e => h y (e.symm ▸ yes)⟩
  exact fun h x yes => (h x yes).2 x rfl

variable [DecidableEq K] [DecidableEq I] [DecidableEq A] [DecidableEq B]
  (G : Arena K) (H : Arena A) (f : A → B) (w : List P)

def evidence (s : (P → I → K) × (I → A)) :=
  (survey G s.1 H f w H.names s.2).1

def singleChange (sites : List I) (i : I) (hit : I → Bool) :=
  sites.all fun j => hit j == decide (j = i)

theorem robust (sites : List I) (full : ∀ i, i ∈ sites) (h : Contrast f) (i : I)
    (s : (P → I → K) × (I → A)) :
    admit (evidence G H f w)
      (fun t => CanLose G t.1 H w (fun j => j = i)) (evidence G H f w s) ↔
      Prepare.Blank H ∧ singleChange sites i (evidence G H f w s) = true := by
  constructor
  · intro a
    exact (selection G s.1 H w f h sites full i s.2).mp (a.2 _ rfl)
  rintro ⟨blank,hit⟩
  refine ⟨⟨s,rfl⟩,fun t e => (selection G t.1 H w f h sites full i t.2).mpr ⟨blank,?_⟩⟩
  exact (show singleChange sites i (evidence G H f w t) = true from by rw [e]; exact hit)

namespace Bus
variable (U : Bus P K)

/-- Executed feedback, with no candidate trusted a priori. When a
blank exists, each retained code is necessary and sufficient for
exactly the indicated loss. -/
theorem kept (blank : Prepare.Blank H) (h : Contrast f) (c : Book) (z : Site → A) (i : Site) :
    (U.inspect H f c z).1 i = c i ↔
      CanLose U.G U.port H (word U.letters U.width (c i)) (fun j => j = i) := by
  rw [U.inspectLaw,selection _ _ _ _ f h slots List.mem_finRange i z,and_iff_right blank]
  simp only [learn,trusted]
  have iff (b : Bool) (k : Nat) : (if b then k else k+1) = k ↔ b = true := by
    cases b
    · exact iff_of_false (Nat.succ_ne_self _) Bool.false_ne_true
    exact iff_of_true rfl rfl
  exact iff _ _

/-- No chosen target in the global condition. Every cell must
eventually be disposable on its own. -/
def independent := ∀ i : Site, ∃ w, w.length ≤ U.width ∧
    CanLose U.G U.port H w (fun j => j = i)

omit [DecidableEq B] in
theorem independentIff (h : Contrast f) :
    U.independent H ↔ U.possible ∧ Prepare.Blank H := by
  obtain ⟨a,b,p⟩ := h
  have diff : ∃ u v : A, u ≠ v := ⟨a,b,fun e => p (congrArg f e)⟩
  have link (w : List P) (i : Site) : CanLose U.G U.port H w (fun j => j = i) ↔
      Prepare.Blank H ∧ Selects U.G U.port i w :=
    kernelIff U.G U.port H w (fun j => j = i) ⟨i,rfl⟩ diff
  constructor
  · intro yes
    obtain ⟨v,_,hit⟩ := yes 0
    refine ⟨fun i => ?_,((link v 0).mp hit).1⟩
    obtain ⟨w,t,ok⟩ := yes i
    exact ⟨w,t,((link w i).mp ok).2⟩
  rintro ⟨reach,blank⟩ i
  obtain ⟨w,t,ok⟩ := reach i
  exact ⟨w,t,(link w i).mpr ⟨blank,ok⟩⟩

#print axioms kept
#print axioms independentIff
end Bus
#print axioms largest
#print axioms robust
end OperationalNetwork.Actica.Wire
