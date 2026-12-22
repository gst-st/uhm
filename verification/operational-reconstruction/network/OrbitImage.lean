import EncounterScan
set_option autoImplicit false

/-! The same table moves the marker and supplies both routes.
Only the support of one step is required to admit a common action.
No choice of independent changes on the two outputs is postulated. -/
namespace UHM.OrbitImage
open ContactTransport OpenContact EncounterRecurrence OperationalNetwork.Actica Autonomy

variable {X : Type} (L : X → X → X)

inductive Walk (L : X → X → X) (x : X) : X → Prop where
  | start : Walk L x x
  | act (s : X) {y} : Walk L x y → Walk L x (L s y)

def Active := ∀ x y, Walk L x y
def Central (z : X) := ∀ t, L t ∘ L z = L z ∘ L t
def Quiet := ∀ z, Central L z
def OrderEffect := ∃ z t, L t ∘ L z ≠ L z ∘ L t
def Rows := ∀ s, Permutes (L s)

theorem cyclicOfOnto (xs : List X) (cover : ∀ x, x ∈ xs)
    {F : X → X} (onto : Function.Surjective F) : Cyclic F := by
  have earlier (n : Nat) (x : X) : ∃ y, run F n y = x := by
    induction n generalizing x with
    | zero => exact ⟨x,rfl⟩
    | succ n ih =>
      obtain ⟨z,rfl⟩ := onto x
      obtain ⟨y,e⟩ := ih z
      exact ⟨y,by rw [append,e]; rfl⟩
  obtain ⟨p,pos,period⟩ := Recall.commonPeriod xs cover F
  intro x
  obtain ⟨y,rfl⟩ := earlier (Recall.horizon xs) x
  refine ⟨p-1,?_⟩
  rw [Nat.sub_add_cancel pos,← append]
  exact period y _ (Nat.le_refl _)

theorem rowPair {L : X → X → X} (rev : Rows L) (p : X × X) : Permutes (effect L p) :=
  ⟨(rev p.2).1.comp (rev p.1).1,(rev p.2).2.comp (rev p.1).2⟩

variable [DecidableEq X]

def joint (z s : X) := EncounterScan.step (L s) id
  (effect L (z,s)) (effect L (renew L (z,s)))

def Seen (z s d x : X) := ∃ w, joint L z s w = (d,x)
def Closed := ∀ z s d x, Seen L z s d x → ∀ t, Seen L z s (L t d) (L t x)
def Repeats := ∀ z s, Cyclic (joint L z s)

variable {L} (h : Closed L)

include h in
theorem rows (xs : List X) (full : ∀ x, x ∈ xs) (mov : Active L) : Rows L := by
  intro s
  apply invertible
  apply cyclicOfOnto xs full
  intro d
  suffices ∃ x, Seen L s s d x by
    obtain ⟨_,w,e⟩ := this
    exact ⟨w.1,congrArg Prod.fst e⟩
  induction mov (L s s) d with
  | start => exact ⟨(joint L s s (s,s)).2,(s,s),rfl⟩
  | @act t y _ ih =>
    obtain ⟨x,v⟩ := ih
    exact ⟨_,h s s y x v t⟩

/-- The reference output at the marked input has only one possible
preimage, since both the marker row and the reference route cancel. -/
theorem missing (rev : Rows L) (z s d : X) :
    Seen L z s (L s d) (L s (L z d)) ↔ L (L s z) (L s d) = L s (L z d) := by
  constructor
  · rintro ⟨⟨m,x⟩,e⟩
    have marker : m = d := (rev s).1 (congrArg Prod.fst e)
    subst m
    have out : (if x = d then L (L s z) (L s x) else L s (L z x)) = L s (L z d) :=
      congrArg Prod.snd e
    split at out
    · rename_i same
      subst x
      exact out
    · rename_i apart
      exact False.elim (apart ((rev z).1 ((rev s).1 out)))
  · intro hit
    exact ⟨(d,d),by simp [joint,EncounterScan.step,effect,renew,hit]⟩

theorem other (rev : Rows L) {z s d x : X} (ne : x ≠ L s (L z d)) :
    Seen L z s (L s d) x := by
  obtain ⟨y,e⟩ := (rowPair rev (z,s)).2 x
  have apart : y ≠ d := fun a => ne (e.symm.trans (congrArg (effect L (z,s)) a))
  exact ⟨(d,y),by simp only [joint,EncounterScan.step,id_eq,ite_eq_right apart,e]⟩

variable (rev : Rows L) (mov : Active L)
include h rev mov

/-- A full fibre propagates under a common stimulus. -/
theorem complete {z s d : X} (here : L (L s z) (L s d) = L s (L z d)) :
    ∀ q x, Seen L z s q x := by
  intro q
  induction mov (L s d) q with
  | start =>
    intro x
    by_cases e : x = L s (L z d)
    · rw [e]
      exact (missing rev z s d).mpr here
    · exact other rev e
  | @act t y _ ih =>
    intro x
    obtain ⟨u,rfl⟩ := (rev t).2 x
    exact h _ _ _ _ (ih u) t

/-- With any gap there is one missing output per marker position.
Common stimuli must carry the graph of these holes into itself. -/
theorem carry {z s d : X} (gap : L (L s z) (L s d) ≠ L s (L z d))
    (t x y : X) (step : L t (L s x) = L s y) :
    L t (L s (L z x)) = L s (L z y) := by
  obtain ⟨w,p⟩ := (rev t).2 (L s (L z y))
  by_cases same : w = L s (L z x)
  · rwa [same] at p
  have seen := h z s _ _ (other rev same) t
  rw [step,p] at seen
  have atY := (missing rev z s y).mp seen
  exact False.elim (gap ((missing rev z s d).mp (complete h rev mov atY _ _)))

theorem central {z s d : X} (gap : L (L s z) (L s d) ≠ L s (L z d)) :
    Central L z := by
  have commute (x : X) : L s (L z x) = L z (L s x) :=
    (rev s).1 (carry h rev mov gap s x (L s x) rfl)
  intro t
  funext w
  obtain ⟨x,rfl⟩ := (rev s).2 w
  obtain ⟨y,p⟩ := (rev s).2 (L t (L s x))
  have e := carry h rev mov gap t x y p.symm
  rw [commute,commute y,p] at e
  exact e

theorem preserves {z : X} (loud : ¬ Central L z) (s x : X) :
    L (L s z) (L s x) = L s (L z x) := by
  by_cases e : L (L s z) (L s x) = L s (L z x)
  · exact e
  · exact False.elim (loud (central h rev mov e))

theorem spread {z : X} (loud : ¬ Central L z) (s : X) : ¬ Central L (L s z) := by
  intro quiet
  have eq : L (L s z) = L z := by
    funext x
    apply (rev s).1
    exact (congrFun (quiet s) x).trans (preserves h rev mov loud s x)
  unfold Central at quiet
  rw [eq] at quiet
  exact loud quiet

theorem transport (clash : OrderEffect L) : Law L := by
  obtain ⟨z,t,ne⟩ := clash
  have all (w : X) : ¬ Central L w := by
    induction mov z w with
    | start => exact fun quiet => ne (quiet t)
    | act s _ ih => exact spread h rev mov ih s
  exact ⟨fun s => (rev s).2,fun s => (rev s).1,
    (overlap L).mpr (fun s w x => preserves h rev mov (all w) s x)⟩

end UHM.OrbitImage
