import ActicaLimits

/-!
Depth of operational distinctions in the action-observation closure.
The separating subword theorem needs neither enumeration of the actions
nor finiteness of the raw state space. Only the decision procedure at the
end needs exhaustive lists of actions and questions.
-/

set_option autoImplicit false
namespace UHM.ObservationDepth

open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Origin
open UHM.ActicaLimits

universe u v w
variable {S : Type u} {A : Type v} {O : Type w} {m : System S A O Bool}
    {x y : S} {n k : Nat}

/-- Depth counts actions before the final reading. -/
def Same (m : System S A O Bool) (n : Nat) (x y : S) : Prop :=
  ∀ o t, t.length ≤ n → m.read o (run m t x) = m.read o (run m t y)

theorem antitone (h : Same m n x y) (le : k ≤ n) : Same m k x y :=
  fun o t ht => h o t (Nat.le_trans ht le)

theorem initial : Same m 0 x y ↔ ∀ o, m.read o x = m.read o y := by
  refine ⟨fun h o => h o [] (Nat.le_refl _), ?_⟩
  intro h o t ht
  cases t with
  | nil => exact h o
  | cons => simp at ht

theorem successor : Same m (n+1) x y ↔
    Same m 0 x y ∧ ∀ a, Same m n (m.step a x) (m.step a y) := by
  refine ⟨fun h => ⟨antitone h (Nat.zero_le _), ?_⟩, ?_⟩
  · exact fun a o t ht => h o (a::t) (Nat.succ_le_succ ht)
  · rintro ⟨now,next⟩ o (_|⟨a,t⟩) ht
    · exact initial.mp now o
    · exact next a o t (Nat.le_of_succ_le_succ ht)

theorem limit : (∀ n, Same m n x y) ↔ Equivalent m x y := by
  rw [equivalent_iff_all_words]
  exact ⟨fun h o t => h t.length o t (Nat.le_refl _), fun h _ o t _ => h o t⟩

/-- Stopping is global on the states under study. A single pair may give
the same answers for many rounds before splitting. -/
theorem stop : (∀ x y, Same m n x y → Same m (n+1) x y) ↔
    (∀ x y, Same m n x y ↔ Equivalent m x y) := by
  constructor
  · intro h x y
    refine ⟨?_, fun e => limit.mpr e n⟩
    rw [equivalent_iff_all_words]
    intro e o t
    induction t generalizing x y with
    | nil => exact initial.mp (antitone e (Nat.zero_le _)) o
    | cons a t ih => exact ih _ _ ((successor.mp (h x y e)).2 a)
  · exact fun h x y e => limit.mpr ((h x y).mp e) _

/-- An upper bound on the number of distinguishable histories. No
assumption that observational equality decides equality of raw states. -/
def Capacity (m : System S A O Bool) (n : Nat) : Prop :=
  ∀ l : List S, l.Pairwise (@ApartnessSpace.apart S (witnessed m)) → l.length ≤ n

private def subwords : List A → List (List A)
  | [] => [[]]
  | a::t => subwords t ++ (subwords t).map (a :: ·)

private theorem listed {t s : List A} : s ∈ subwords t ↔ s.Sublist t := by
  induction t generalizing s with
  | nil => simp [subwords]
  | cons a t ih =>
    simp only [subwords, List.mem_append, List.mem_map, ih, List.sublist_cons_iff]
    constructor
    · rintro (h|⟨w,hw,rfl⟩)
      · exact .inl h
      · exact .inr ⟨_,rfl,hw⟩
    · rintro (h|⟨w,rfl,hw⟩)
      · exact .inl h
      · exact .inr ⟨_,hw,rfl⟩

def Split (m : System S A O Bool) (o : O) (t : List A) (x y : S) :=
  m.read o (run m t x) ≠ m.read o (run m t y)

private abbrev ApartBy (m : System S A O Bool) (o : O) (t : List A) (x y : S) :=
  ∃ v ∈ subwords t, m.read o (run m v x) ≠ m.read o (run m v y)

private theorem representatives {o : O} {t : List A}
    (h : Split m o t x y)
    (irr : ∀ s : List A, s.Sublist t → s.length < t.length →
      m.read o (run m s x) = m.read o (run m s y)) :
    ∃ l : List S, l.length = t.length + 2 ∧ l.Pairwise (ApartBy m o t) := by
  induction t generalizing x y with
  | nil =>
    exact ⟨[x,y], rfl, List.pairwise_pair.mpr ⟨[],List.mem_cons_self,h⟩⟩
  | cons a t ih =>
    obtain ⟨l,len,pw⟩ := ih (x:=m.step a x) (y:=m.step a y) h
      (fun s sub lt => irr (a::s) (sub.cons_cons a) (Nat.succ_lt_succ lt))
    have old : l.Pairwise (ApartBy m o (a::t)) :=
      pw.imp (by
        rintro z w ⟨s,hs,e⟩
        exact ⟨s, listed.mpr ((listed.mp hs).cons _),e⟩)
    have free : ∃ z, ∀ b ∈ l, ApartBy m o (a::t) z b := by
      by_cases f : ∃ b ∈ l, ¬ ApartBy m o (a::t) x b
      · obtain ⟨b, hb, xb⟩ := f
        refine ⟨y, fun c hc => ?_⟩
        by_cases e : ApartBy m o (a::t) y c
        · exact e
        exfalso
        have matchX (s : List A) (hs : s.Sublist (a::t)) :
            m.read o (run m s x) = m.read o (run m s b) :=
          Decidable.byContradiction (fun ne => xb ⟨s,listed.mpr hs,ne⟩)
        have matchY (s : List A) (hs : s.Sublist (a::t)) :
            m.read o (run m s y) = m.read o (run m s c) :=
          Decidable.byContradiction (fun ne => e ⟨s,listed.mpr hs,ne⟩)
        have either : b = c ∨ ApartBy m o t b c := by
          apply List.Pairwise.forall_of_forall_of_flip
            (R := fun b c => b = c ∨ ApartBy m o t b c) (fun _ _ => .inl rfl)
            (pw.imp (fun e => .inr e)) _ hb hc
          exact pw.imp (by
            rintro _ _ ⟨s,hs,ne⟩
            exact .inr ⟨s,hs,Ne.symm ne⟩)
        rcases either with rfl | ⟨s,hs,ne⟩
        · exact h ((matchX _ (.refl _)).trans (matchY _ (.refl _)).symm)
        · have sub := (listed.mp hs).cons a
          exact ne ((matchX s sub).symm.trans
            ((irr s sub (Nat.lt_succ_of_le (listed.mp hs).length_le)).trans (matchY s sub)))
      · exact ⟨x,fun b hb => Decidable.byContradiction (fun g => f ⟨b,hb,g⟩)⟩
    obtain ⟨z,hz⟩ := free
    exact ⟨z::l, by simp [len], List.pairwise_cons.mpr ⟨hz,old⟩⟩

/-- A distinguishing experiment of length k irreducible under deletion
forces at least k+2 distinguishable classes even for that same question. -/
theorem deletionBound {o : O} {t : List A} (cap : Capacity m n)
    (h : Split m o t x y)
    (irr : ∀ s : List A, s.Sublist t → s.length < t.length →
      m.read o (run m s x) = m.read o (run m s y)) :
    t.length + 2 ≤ n := by
  obtain ⟨l,len,pw⟩ := representatives h irr
  rw [← len]
  exact cap l (pw.imp (by
    rintro _ _ ⟨s,_,e⟩
    exact ⟨o,s,e⟩))

/-- No arbitrary minimizer, decidable state equality or list of all actions
is required. Shortening keeps the same final question and action order. -/
theorem shorten {o : O} {t : List A} (cap : Capacity m n)
    (h : Split m o t x y) :
    ∃ s : List A, s.Sublist t ∧ s.length + 2 ≤ n ∧ Split m o s x y := by
  induction len : t.length using Nat.strongRecOn generalizing t with
  | ind k ih =>
    by_cases more : ∃ s ∈ subwords t, s.length < k ∧
        m.read o (run m s x) ≠ m.read o (run m s y)
    · obtain ⟨s,hs,lt,ne⟩ := more
      obtain ⟨u,hu,small,e⟩ := ih s.length lt ne rfl
      exact ⟨u,hu.trans (listed.mp hs),small,e⟩
    · refine ⟨t,.refl _,deletionBound cap h ?_,h⟩
      intro s hs lt
      exact Decidable.byContradiction
        (fun ne => more ⟨s,listed.mpr hs,len ▸ lt,ne⟩)

theorem saturated (cap : Capacity m n) :
    Same m (n-2) x y ↔ Equivalent m x y := by
  refine ⟨?_, fun e => limit.mpr e _⟩
  intro h
  rw [equivalent_iff_all_words]
  intro o t
  apply Decidable.byContradiction
  intro ne
  obtain ⟨s,_,le,e⟩ := shorten (x:=x) (y:=y) (o:=o) (t:=t) cap ne
  exact e (h o s (by omega))

/-- Split the roster at a witnessed member. This avoids a classical
decidable equality on an arbitrary hidden state space. -/
private theorem lengthBound {α : Type u} {l r : List α} (nd : l.Nodup)
    (sub : l ⊆ r) : l.length ≤ r.length := by
  induction l generalizing r with
  | nil => exact Nat.zero_le _
  | cons x l ih =>
    obtain ⟨u,v,rfl⟩ := List.mem_iff_append.mp (sub List.mem_cons_self)
    obtain ⟨hx,hl⟩ := List.nodup_cons.mp nd
    have bound := ih hl (r:=u++v) (by
      intro y hy
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem x hy)) with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with rfl|h
      · exact False.elim (hx hy)
      exact .inr h)
    simp only [List.length_cons, List.length_append] at bound ⊢
    omega

theorem finiteStates (m : System S A O Bool) (states : List S) (all : ∀ s, s ∈ states) :
    Capacity m states.length := by
  intro l pw
  have nd : l.Nodup := pw.imp (by
    rintro _ _ ⟨o,t,e⟩ rfl
    exact e rfl)
  exact lengthBound nd (fun s _ => all s)

section Panel
open OperationalNetwork.ChangeSpectrum
variable {p : S → BitVec k} {B : Support k}

/-- The closure of a chosen panel need not be assumed as an infinite list
of experiments. The criterion checks raw seed answers and single steps. -/
theorem panelCriterion (panel : Panel m p B) :
    (∀ x y, p x = p y → Equivalent m x y) ↔
    ∀ x y, p x = p y →
      (∀ o, m.read o x = m.read o y) ∧ (∀ a, p (m.step a x) = p (m.step a y)) := by
  constructor
  · intro h x y eq
    exact ⟨fun o => h x y eq _ (.seed o),
      fun a => panelDescends panel (equivalent_step m (h x y eq) a)⟩
  · intro h x y eq
    rw [equivalent_iff_all_words]
    intro o t
    induction t generalizing x y with
    | nil => exact (h x y eq).1 o
    | cons a t ih => exact ih _ _ ((h x y eq).2 a)

private theorem realize (panel : Panel m p B) (l : List (BitVec k))
    (seen : ∀ b ∈ l, B b = true) :
    ∃ r : List S, r.map p = l := by
  induction l with
  | nil => exact ⟨[],rfl⟩
  | cons b l ih =>
    obtain ⟨s,hs⟩ := (panel.image b).mp (seen b List.mem_cons_self)
    obtain ⟨r,hr⟩ := ih (fun t ht => seen t (List.mem_cons_of_mem _ ht))
    exact ⟨s::r,by simp [hs,hr]⟩

/-- An observed panel of size N certifies N classes from below. It gives
the upper bound exactly when it loses no future distinctions. -/
theorem panelExact (panel : Panel m p B) :
    Capacity m (size B) ↔ ∀ x y, p x = p y → Equivalent m x y := by
  constructor
  · intro cap x y eq
    rw [equivalent_iff_all_words]
    intro o t
    apply Decidable.byContradiction
    intro diff
    have dist (a b : S) (h : p a ≠ p b) : @ApartnessSpace.apart S (witnessed m) a b := by
      -- The panel consists of a finite family of actual Boolean experiments.
      by_cases e : ∃ i : Fin k, (p a).getLsbD i ≠ (p b).getLsbD i
      · obtain ⟨i,hi⟩ := e
        obtain ⟨q,w,hq⟩ := closure_has_word m (panel.question i)
        exact ⟨q,w,by change (fun s => m.read q (run m w s)) a ≠
                            (fun s => m.read q (run m w s)) b
                      rw [← hq]; exact hi⟩
      · apply False.elim
        apply h
        apply BitVec.eq_of_getLsbD_eq
        exact fun i hi => Decidable.byContradiction (fun ne => e ⟨⟨i,hi⟩,ne⟩)
    have occ := (listed_iff B (p x)).mpr ((panel.image _).mpr ⟨x,rfl⟩)
    obtain ⟨l,tmp⟩ := List.mem_iff_append.mp occ
    obtain ⟨r,split⟩ := tmp
    have nd : (p x :: (l ++ r)).Nodup := by
      have perm : (l ++ p x :: r).Perm (p x :: l ++ r) := List.perm_middle
      exact perm.nodup_iff.mp (split ▸ listedOnce B)
    obtain ⟨u,hu⟩ := realize panel (l++r) (by
      intro b hb
      apply (listed_iff B _).mp
      rw [split]
      simpa only [List.mem_append, List.mem_cons] using
        (List.mem_append.mp hb).imp_right (Or.inr (a:=b=p x)))
    rw [← hu] at nd
    obtain ⟨apart,distinct⟩ := List.nodup_cons.mp nd
    have pw : u.Pairwise (@ApartnessSpace.apart S (witnessed m)) :=
      (List.pairwise_map.mp distinct).imp (by intro a b h; exact dist a b h)
    have ne (s : S) (hs : s ∈ u) : p x ≠ p s :=
      fun e => apart (List.mem_map.mpr ⟨s,hs,e.symm⟩)
    have bound := cap (x::y::u) (List.pairwise_cons.mpr ⟨by
      intro s hs
      rcases List.mem_cons.mp hs with rfl|hs
      · exact ⟨o,t,diff⟩
      · exact dist x s (ne s hs), List.pairwise_cons.mpr
      ⟨fun s hs => dist y s (eq ▸ ne s hs),pw⟩⟩)
    rw [← census, split] at bound
    have len := congrArg List.length hu
    simp only [List.length_map,List.length_append,List.length_cons] at bound len
    omega
  · intro complete l pw
    have nd : (l.map p).Nodup := List.pairwise_map.mpr (pw.imp (by
      rintro a b ⟨o,t,diff⟩ eq
      exact diff (complete a b eq _ (closure_word m o t))))
    have le := lengthBound nd (r:=roster B) (by
      intro b hb
      obtain ⟨s,_,rfl⟩ := List.mem_map.mp hb
      exact (listed_iff B _).mpr ((panel.image _).mpr ⟨s,rfl⟩))
    rwa [List.length_map,census] at le

end Panel

section Search
variable (m : System S A O Bool) (questions : List O) (actions : List A)

/-- Depth-first search. Success records a real question and the ordered
actions that witness the distinction. It need not be the shortest word. -/
def search : Nat → S → S → Option (O × List A)
  | n, x, y =>
    match questions.find? (fun o => m.read o x != m.read o y) with
    | some o => some (o, [])
    | none =>
      match n with
      | 0 => none
      | k+1 => actions.findSome? (fun a =>
          (search k (m.step a x) (m.step a y)).map (fun e => (e.1, a::e.2)))

/-- Sound even for a laboratory with incomplete action or question lists. -/
theorem searchSound {o : O} {t : List A}
    (found : search m questions actions n x y = some (o,t)) :
    t.length ≤ n ∧ Split m o t x y := by
  induction n generalizing x y o t with
  | zero =>
    rw [search] at found
    split at found
    · rename_i q h
      have e := List.find?_some h
      cases found
      exact ⟨Nat.le_refl _, bne_iff_ne.mp e⟩
    · contradiction
  | succ n ih =>
    rw [search] at found
    split at found
    · rename_i q h
      have e := List.find?_some h
      cases found
      exact ⟨Nat.zero_le _, bne_iff_ne.mp e⟩
    · obtain ⟨a,_,ha⟩ := List.exists_of_findSome?_eq_some found
      obtain ⟨⟨q,u⟩,hu,eq⟩ := Option.map_eq_some_iff.mp ha
      cases eq
      obtain ⟨le,ne⟩ := ih hu
      exact ⟨Nat.succ_le_succ le,ne⟩

private theorem scanNone {α : Type u} {β : Type v} (f : α → Option β)
    (l : List α) (h : l.findSome? f = none) :
    ∀ a ∈ l, f a = none := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.findSome?_cons] at h
    cases e : f a with
    | some => simp [e] at h
    | none =>
      intro b hb
      rcases List.mem_cons.mp hb with rfl|hb
      · exact e
      exact ih (by simpa [e] using h) _ hb

theorem searchNone (hq : ∀ o, o ∈ questions) (ha : ∀ a, a ∈ actions) :
    search m questions actions n x y = none ↔ Same m n x y := by
  constructor
  · intro noneFound
    induction n generalizing x y with
    | zero =>
      rw [search] at noneFound
      split at noneFound
      · contradiction
      · rename_i h
        apply initial.mpr
        intro o
        simpa using List.find?_eq_none.mp h o (hq o)
    | succ n ih =>
      rw [search] at noneFound
      split at noneFound
      · contradiction
      · rename_i h
        apply successor.mpr
        refine ⟨initial.mpr (fun o => ?_), fun a => ih ?_⟩
        · simpa using List.find?_eq_none.mp h o (hq o)
        · exact Option.map_eq_none_iff.mp (scanNone _ _ noneFound a (ha a))
  · intro eq
    cases h : search m questions actions n x y with
    | none => rfl
    | some witness =>
      obtain ⟨q,t⟩ := witness
      obtain ⟨ht,split⟩ := searchSound _ _ _ h
      exact False.elim (split (eq q t ht))

theorem searchExact (cap : Capacity m n)
    (hq : ∀ o, o ∈ questions) (ha : ∀ a, a ∈ actions) :
    search m questions actions (n-2) x y = none ↔ Equivalent m x y :=
  (searchNone m questions actions hq ha).trans (saturated cap)

end Search

/-- A reversible seven-cycle seen by a single lamp at one position. -/
def cycle : System (Fin 7) Unit Unit Bool where
  step _ x := x + 1
  read _ x := x.val == 0

theorem fiveSharp :
    Capacity cycle 7 ∧ ¬ Capacity cycle 6 ∧ Same cycle 4 1 2 ∧
      search cycle [()] [()] 5 1 2 = some ((),List.replicate 5 ()) ∧
      ¬ Equivalent cycle 1 2 := by
  have bound := finiteStates cycle (List.finRange 7) List.mem_finRange
  rw [List.length_finRange] at bound
  have short : Same cycle 4 1 2 := by
    apply (searchNone cycle [()] [()] (by intro o; cases o; simp)
      (by intro a; cases a; simp)).mp
    rfl
  have found : search cycle [()] [()] 5 1 2 = some ((),List.replicate 5 ()) := by rfl
  have apart : ¬ Equivalent cycle 1 2 :=
    fun h => (searchSound _ _ _ found).2 (h _ (closure_word _ _ _))
  exact ⟨bound,fun cap => apart ((saturated cap).mp short),short,found,apart⟩

open OperationalNetwork.ChangeSpectrum

/-- The local test on a panel with seven realized codes supplies the
capacity certificate. No bound on the number of hidden states is used. -/
theorem sevenPanel {p : S → BitVec k} {B : Support k} (panel : Panel m p B)
    (sizeB : size B = 7)
    (localTest : ∀ x y, p x = p y →
      (∀ o, m.read o x = m.read o y) ∧ (∀ a, p (m.step a x) = p (m.step a y))) :
    (Same m 5 x y ↔ Equivalent m x y) ∧ (Equivalent m x y ↔ p x = p y) := by
  have complete := (panelCriterion panel).mpr localTest
  have cap := (panelExact panel).mpr complete
  rw [sizeB] at cap
  exact ⟨saturated cap, panelDescends panel, complete x y⟩


/-- Six questions pulled back from one lamp on an eight-cycle. -/
def wheel : System (Fin 8) Unit Unit Bool where
  step _ x := x + 1
  read _ x := x.val == 0

def strip (s : Fin 8) : BitVec 6 :=
  BitVec.ofBoolListLE ((List.finRange 6).map
    (fun i => wheel.read () (run wheel (List.replicate i.val ()) s)))

def seen : Support 6 := fun b =>
  (List.finRange 8).any (fun s => (strip s).toNat == b.toNat)

/-- Seven measured profiles may still hide an eighth operational state.
A comparison through depth five then gives the wrong verdict. -/
theorem incompleteSeven :
    Panel wheel strip seen ∧ size seen = 7 ∧ strip 1 = strip 2 ∧
      Same wheel 5 1 2 ∧ search wheel [()] [()] 6 1 2 = some ((),List.replicate 6 ()) ∧
      ¬ Equivalent wheel 1 2 ∧ ¬ Capacity wheel 7 := by
  have panel : Panel wheel strip seen := by
    constructor
    · intro i
      have bit : (fun s => (strip s).getLsbD i) =
          fun s => wheel.read () (run wheel (List.replicate i.val ()) s) := by
        funext s
        show (BitVec.ofBoolListLE _).getLsbD _ = _
        rw [BitVec.getLsbD_ofBoolListLE]
        simp [List.getD, i.isLt, List.getElem_finRange]
      rw [bit]
      exact closure_word wheel () _
    · intro b
      simp only [seen, List.any_eq_true, beq_iff_eq, BitVec.toNat_inj,
        List.mem_finRange, true_and]
  have short : Same wheel 5 1 2 := by
    apply (searchNone wheel [()] [()] (by intro o; cases o; simp)
      (by intro a; cases a; simp)).mp
    rfl
  have found : search wheel [()] [()] 6 1 2 = some ((),List.replicate 6 ()) := by rfl
  have apart : ¬ Equivalent wheel 1 2 :=
    fun h => (searchSound _ _ _ found).2 (h _ (closure_word _ _ _))
  exact ⟨panel,by rfl,by rfl,short,found,apart,fun cap => apart ((saturated cap).mp short)⟩

open Lean Elab Command in
run_cmd
  for decl in [``antitone, ``initial, ``successor, ``limit, ``stop,
      ``deletionBound, ``shorten, ``saturated, ``finiteStates, ``panelCriterion,
      ``panelExact, ``searchSound, ``searchNone, ``searchExact, ``fiveSharp, ``sevenPanel,
      ``incompleteSeven] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms stop
#print axioms shorten
#print axioms saturated
#print axioms panelExact
#print axioms searchExact
#print axioms fiveSharp
#print axioms sevenPanel
#print axioms incompleteSeven

end UHM.ObservationDepth
