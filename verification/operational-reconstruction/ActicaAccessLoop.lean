import ActicaAccessProfile
set_option autoImplicit false

/-! Repeat a loop in the space of predictions. No return of microscopic
state, finite alphabet or finite index is needed for this direction. -/
namespace UHM.AccessLoop
open StockScale StockPool StockReturn MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection
variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d)

/-- Read the two amounts of the specified command, including commands
other than self-application. The trial still executes the original action. -/
def panel : System X X (X × Fin d) (Q × Q) :=
  ⟨P.act,fun p x => (debit P p.1 x p.2,credit P p.1 x p.2)⟩

abbrev Same := Equivalent (panel P)

theorem runPanel (w : List X) (x : X) : run (panel P) w x = run (lab P) w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (P.act a x)

theorem reading {x y : X} (h : Same P x y) (a : X) (i : Fin d) :
    debit P a x i = debit P a y i ∧ credit P a x i = credit P a y i :=
  let e := h _ (.seed (a,i))
  ⟨congrArg Prod.fst e,congrArg Prod.snd e⟩

theorem tail {x y : X} (h : Same P x y) (t : List X) :
    Same P (run (lab P) t x) (run (lab P) t y) ∧
    spent P t x = spent P t y ∧ made P t x = made P t y := by
  induction t generalizing x y with
  | nil => exact ⟨h,rfl,rfl⟩
  | cons a t ih =>
    obtain ⟨e,l,r⟩ := ih (equivalent_step _ h a)
    refine ⟨e,funext fun i => ?_,funext fun i => ?_⟩
    · change debit P a x i + spent P t ((panel P).step a x) i =
        debit P a y i + spent P t ((panel P).step a y) i
      rw [(reading P h a i).1,l]
    change credit P a x i + made P t ((panel P).step a x) i =
      credit P a y i + made P t ((panel P).step a y) i
    rw [(reading P h a i).2,r]

variable (o : X)

theorem loopIff (u v : List X) :
    atWord (panel P) o u = atWord (panel P) o (u++v) ↔
      Same P (run (lab P) v (run (lab P) u o)) (run (lab P) u o) := by
  rw [eq_comm,AccessProfile.same,runPanel,runPanel,appendRun]

/-- Only circuits reached and completed within the stated number of
steps. Equality of classes can itself be checked by finiteTest. -/
def Circuits (n : Nat) := ∀ (u v : List X), 0 < v.length → u.length + v.length ≤ n →
  atWord (panel P) o u = atWord (panel P) o (u++v) →
  spent P v (run (lab P) u o) = made P v (run (lab P) u o)

def Short (n : Nat) (B : Fin d → Q) := ∀ (w : List X), w.length < n → ∀ a i,
  Fits (spent P w o i + debit P a (run (lab P) w o) i) (B i + made P w o i)

variable (s : Scale Q)
include s

theorem pump (x : X) (v : List X) (e : Same P (run (lab P) v x) x) (n : Nat) :
    ∃ w : List X, ∀ i, spent P w x i = copies (spent P v x i) n ∧
        made P w x i = copies (made P v x i) n := by
  induction n with
  | zero => exact ⟨[],fun _ => ⟨rfl,rfl⟩⟩
  | succ n ih =>
    obtain ⟨w,h⟩ := ih
    obtain ⟨_,l,r⟩ := tail P e w
    refine ⟨v++w,fun i => ?_⟩
    obtain ⟨u,t⟩ := h i
    unfold spent made at *
    rw [join P s,join P s,l,r,u,t]
    exact ⟨rfl,rfl⟩

theorem balance {B : Fin d → Q} (pay : Solvent P o B) (u v : List X)
    (e : Same P (run (lab P) v (run (lab P) u o)) (run (lab P) u o)) :
    spent P v (run (lab P) u o) = made P v (run (lab P) u o) := by
  refine rigid s (fun i => noDebt s _ _ (B i + made P u o i) ?_) (pooledWord P s v _)
  intro n
  obtain ⟨w,h⟩ := pump P s _ v e n
  have a := covered P o B s pay (u++w) i
  obtain ⟨l,r⟩ := h i
  simp only [spent,made] at a l r ⊢
  rw [join P s,join P s,l,r,← s.assoc,s.comm (tally P (debit P) u o i)] at a
  exact s.trans (s.left _ _) a

/-- Removing a paid circuit leaves the solvency test on the remaining
suffix unchanged, even when the intervening microstates cannot coincide. -/
theorem erase (B : Fin d → Q) (u v t : List X)
    (e : Same P (run (lab P) v (run (lab P) u o)) (run (lab P) u o))
    (b : spent P v (run (lab P) u o) = made P v (run (lab P) u o))
    (a : X) (i : Fin d)
    (h : Fits (spent P (u++t) o i + debit P a (run (lab P) (u++t) o) i)
      (B i + made P (u++t) o i)) :
    Fits (spent P (u++(v++t)) o i + debit P a (run (lab P) (u++(v++t)) o) i)
      (B i + made P (u++(v++t)) o i) := by
  obtain ⟨same,l,r⟩ := tail P e t
  have next := (reading P same a i).1
  simp only [spent,made] at h b l r ⊢
  rw [join P s,join P s,appendRun] at h
  rw [join P s _ _ u,join P s _ _ u,join P s _ _ v t,join P s _ _ v t,
    appendRun,appendRun,b,l,r,next]
  have pull (x z y : Q) : x+(z+y) = z+(x+y) := by
    rw [← s.assoc,s.comm x z,s.assoc]
  rw [pull (tally P (debit P) u o i),s.assoc _ (_ + _) (debit P a _ i),
    pull (tally P (credit P) u o i),pull (B i)]
  exact s.add (s.refl _) h

theorem criterion (slots : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o slots)
    (B : Fin d → Q) :
    Solvent P o B ↔ Circuits P o slots.length ∧ Short P o slots.length B := by
  constructor
  · exact fun h => ⟨fun u v _ _ e => balance P o s h u v ((loopIff P o u v).mp e),
      fun w _ => h w⟩
  rintro ⟨loops,small⟩ w a i
  generalize hn : w.length = n
  induction n using Nat.strongRecOn generalizing w with
  | ind n ih =>
    rcases Nat.lt_or_ge w.length slots.length with lt|ge
    · exact small w lt a i
    obtain ⟨u,v,t,rfl,pos,bound,e⟩ := AccessProfile.cut _ slots cover w ge
    have lt : (u++t).length < n := by
      simp only [List.length_append] at hn ⊢
      omega
    exact erase P o s B u v t ((loopIff P o u v).mp e)
      (loops u v pos bound e) a i (ih _ lt _ rfl)

end UHM.AccessLoop
