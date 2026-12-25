import ActicaReceiverBound
set_option autoImplicit false

namespace UHM.Receiver
open StockScale Necessity NecessityReturn DivisionRule DivisionProbe DivisionBatch
open DivisionAccess (Generated)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {Q X A I Y : Type} [Zero Q] [Add Q]
variable {G : Q → Prop} {a b c d z r : Q} {n : Nat}
    {S : System X A I Y} {o : X} {D : Device Q A I Y}

/-- The optional last address lies below the initial calibration. -/
def Slot (G : Q → Prop) (a : Q) (n i : Nat) (c : Q) :=
  (i < n ∧ c = tier a i) ∨
    (i = n ∧ c ≠ 0 ∧ c+c = a ∧ Generated G c ∧ (∀ z, Probe G c z → z = a) ∧ Thin G a)

variable (s : Scale Q) {i j : Nat}
include s

theorem valid (pa : a ≠ 0) (ga : Generated G a) (cap : Fits (a+a) b)
    (room : Fits (tier a n) b) (k : Slot G a n i c) :
    c ≠ 0 ∧ Fits (c+c) b ∧ Generated G c ∧
      (c = a ∨ Fits (a+a) c ∨ ((∀ z, Probe G c z → z = a) ∧ Thin G a)) := by
  rcases k with ⟨l,rfl⟩|⟨_,pc,e,g,u⟩
  · refine ⟨positive s pa i,s.trans (mono s a (i:=i+1) l) room,runTier s ga i,?_⟩
    cases i with
    | zero => exact .inl rfl
    | succ i => exact .inr (.inl (mono s a (i:=1) (Nat.succ_le_succ (Nat.zero_le i))))
  exact ⟨pc,by rw [e]; exact s.trans (s.left a a) cap,g,.inr (.inr u)⟩

theorem unique (k : Slot G a n i c) (l : Slot G a n j d)
    (x : Band c c z) (y : Band d d z) : i = j := by
  rcases k with ⟨_,rfl⟩|⟨rfl,_,u,_⟩ <;> rcases l with ⟨_,rfl⟩|⟨eq,_,v,_⟩
  · exact apartLevels s x y
  · exact False.elim (x.1 (s.trans (v ▸ y.2 : Fits z a) (mono s a (Nat.zero_le i))))
  · exact False.elim (y.1 (s.trans (u ▸ x.2 : Fits z a) (mono s a (Nat.zero_le j))))
  exact eq.symm

private theorem assign [DecidableEq Y] {m : Nat} (pa : a ≠ 0) (ga : Generated G a)
    (cap : Fits (a+a) b) (room : Fits (tier a n) b)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o m) (k : Nat → Q) (start : k 0 = a) (slots : ∀ i, i < m → Slot G a n i (k i)) :
    ∃ f : List A → Q, f [] = a ∧ (∀ p, f p ≠ 0 ∧ Fits (f p+f p) b ∧ Generated G (f p) ∧
      (f p = a ∨ Fits (a+a) (f p) ∨ ((∀ z, Probe G (f p) z → z = a) ∧ Thin G a))) ∧
      (∀ p q, Touch (signal f) p q → atWord S o p = atWord S o q) ∧
      (∀ p q, atWord S o p = atWord S o q → f p = f q) := by
  obtain ⟨u,h,v⟩ := numbering cs menu is tests size
  obtain ⟨g,e,lt,inj⟩ := renumber (atWord S o []) u h v
  refine ⟨fun p => k (g (atWord S o p)),(congrArg k e).trans start,
    fun _ => valid s pa ga cap room (slots _ (lt _)),?_,fun _ _ t => congrArg (fun x => k (g x)) t⟩
  rintro p q ⟨_,x,y⟩
  exact inj (unique s (slots _ (lt _)) (slots _ (lt _)) x y)

theorem table [DecidableEq Y] (pa : a ≠ 0) (ga : Generated G a)
    (cap : Fits (a+a) b) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n ∨ (Extra G a ∧ Size S o (n+1))) :
    ∃ f : List A → Q, f [] = a ∧ (∀ p, f p ≠ 0 ∧ Fits (f p+f p) b ∧ Generated G (f p) ∧
      (f p = a ∨ Fits (a+a) (f p) ∨ ((∀ z, Probe G (f p) z → z = a) ∧ Thin G a))) ∧
      (∀ p q, Touch (signal f) p q → atWord S o p = atWord S o q) ∧
      (∀ p q, atWord S o p = atWord S o q → f p = f q) := by
  rcases size with ordinary|⟨⟨c,extra⟩,spare⟩
  · exact assign s pa ga cap lim.1 cs menu is tests ordinary (tier a) rfl
      (fun _ l => .inl ⟨l,rfl⟩)
  have ne : 0 < n := Nat.pos_of_ne_zero fun z => lim.2 (by rw [z]; exact cap)
  refine assign s pa ga cap lim.1 cs menu is tests spare (fun i => if i < n then tier a i else c)
    (ite_eq_left ne) ?_
  intro i h
  rcases Nat.lt_or_ge i n with lt|le
  · exact .inl ⟨lt,ite_eq_left lt⟩
  rw [ite_eq_right (Nat.not_lt.mpr le)]
  exact .inr ⟨Nat.le_antisymm (Nat.le_of_lt_succ h) le,extra⟩

end UHM.Receiver
