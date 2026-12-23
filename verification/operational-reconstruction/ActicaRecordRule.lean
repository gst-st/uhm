import ActicaSelectionCost
import ActicaRuleBell
set_option autoImplicit false

/-! A choice of reversible record updates need not be specified as a
choice of local strategies. The latter follow from preservation of the
action and the two setting labels. -/
namespace UHM.RecordRule
open RecordOrder SelectionCost
def label (s : Slot) := s.map Prod.fst
def key (x : State) := (label x.1,label x.2)

def turn (f : Bool → Bool) (s : Slot) : Slot :=
  s.map fun (i,a) => (i,a ^^ f i)
def change (w : Strategy) (x : State) : State := (turn w.1 x.1,turn w.2 x.2)

structure Preserves (f : State → State) : Prop where
  labels : ∀ x, key (f x) = key x
  inj : Function.Injective f
  law : ∀ x y, f (join x y) = join (f x) (f y)

theorem twice (w : Strategy) (x : State) : change w (change w x) = x := by
  have h (a : Bool → Bool) (s : Slot) : turn a (turn a s) = s := by
    rcases s with _|⟨i,b⟩
    · rfl
    cases b <;> simp [turn]
  exact Prod.ext (h _ _) (h _ _)

theorem preserves (w : Strategy) : Preserves (change w) := by
  have h (a : Bool → Bool) (s : Slot) : label (turn a s) = label s := by cases s <;> rfl
  have e (a : Bool → Bool) (s t : Slot) : turn a (write s t) = write (turn a s) (turn a t) := by
    cases t <;> rfl
  exact ⟨fun _ => Prod.ext (h _ _) (h _ _),
    Function.LeftInverse.injective (g := change w) (twice w),
    fun _ _ => Prod.ext (e _ _ _) (e _ _ _)⟩

def bit (s : Slot) := (s.map Prod.snd).getD false
def decoder (f : State → State) : Strategy :=
  (fun i => bit (f (left i false)).1,fun j => bit (f (right j false)).2)

private theorem coordinates (s : Slot) : label s = none → s = none := by
  cases s <;> simp [label]

private theorem one (g : Slot → Slot) (ok : ∀ s, label (g s) = label s)
    (inj : Function.Injective g) (s : Slot) :
    g s = turn (fun i => bit (g (some (i,false)))) s := by
  have val (i a : Bool) :
      g (some (i,a)) = some (i,bit (g (some (i,a)))) := by
    have v := ok (some (i,a))
    rcases e : g (some (i,a)) with _|⟨j,b⟩
    · rw [e] at v; contradiction
    rw [e] at v
    have ji : j = i := Option.some.inj v
    rw [ji]; rfl
  rcases s with _|⟨i,_|_⟩
  · exact coordinates _ (ok none)
  · simpa [turn] using val i false
  · have ne : bit (g (some (i,true))) ≠ bit (g (some (i,false))) := by
      intro h
      have eq := val i true
      rw [h,← val] at eq
      have bad : true = false := congrArg Prod.snd (Option.some.inj (inj eq))
      contradiction
    have neg (a b : Bool) (h : a ≠ b) : a = (true ^^ b) := by
      cases a <;> cases b <;> first | rfl | contradiction
    exact (val i true).trans (congrArg (fun v => some (i,v)) (neg _ _ ne))

theorem reconstruction {f : State → State} (ok : Preserves f) : f = change (decoder f) := by
  have l (s : Slot) : (f (s,none)).2 = none :=
    coordinates _ (congrArg Prod.snd (ok.labels (s,none)))
  have r (s : Slot) : (f (none,s)).1 = none :=
    coordinates _ (congrArg Prod.fst (ok.labels (none,s)))
  have a (s : Slot) : f (s,none) = (turn (decoder f).1 s,none) := by
    refine Prod.ext (one (fun t => (f (t,none)).1)
      (fun t => congrArg Prod.fst (ok.labels (t,none))) ?_ s) (l s)
    exact fun u v e => congrArg Prod.fst (ok.inj (Prod.ext e ((l u).trans (l v).symm)))
  have b (s : Slot) : f (none,s) = (none,turn (decoder f).2 s) := by
    refine Prod.ext (r s) (one (fun t => (f (none,t)).2)
      (fun t => congrArg Prod.snd (ok.labels (none,t))) ?_ s)
    exact fun u v e => congrArg Prod.snd (ok.inj (Prod.ext ((r u).trans (r v).symm) e))
  have glue (u v : Slot) : join (u,none) (none,v) = (u,v) := by cases v <;> rfl
  funext x
  obtain ⟨u,v⟩ := x
  rw [← glue u v,ok.law,a,b,glue,glue]; rfl

theorem decoded (w : Strategy) : decoder (change w) = w := by
  apply Prod.ext <;> funext i <;> simp [decoder,change,turn,left,right,bit]

theorem classification (f : State → State) :
    Preserves f ↔ ∃ w, f = change w :=
  ⟨fun h => ⟨_,reconstruction h⟩,fun ⟨w,e⟩ => e.symm ▸ preserves w⟩

/-- A reversible operation that uses both settings. Its readout at the
left slot alone cannot detect the dependence of the right slot. -/
def coupled (x : State) : State :=
  (x.1,turn (fun j => (label x.1).getD false && j) x.2)

theorem boundary :
    (∀ x, key (coupled x) = key x) ∧ (∀ x, coupled (coupled x) = x) ∧
    ∀ a b, coupled (join (left true a) (right true b)) ≠
      join (coupled (left true a)) (coupled (right true b)) := by
  refine ⟨?_,?_,?_⟩
  · rintro ⟨u,_|v⟩ <;> rfl
  · rintro ⟨u,_|⟨i,b⟩⟩
    · rfl
    cases b <;> cases i <;> simp [coupled,turn]
  · intro a b
    have bad : bit (coupled (join (left true a) (right true b))).2 ≠
        bit (join (coupled (left true a)) (coupled (right true b))).2 := by
      cases b <;> decide +revert
    exact fun e => bad (congrArg (fun x => bit x.2) e)

end UHM.RecordRule
