import Std
set_option autoImplicit false

/-! A configuration records which events occur, without a total order.
The empty configuration is legal. Maximality is a separate postulate
about a completed history. The list in the finite proofs is an inventory.
Its order need not respect causality and it can contain duplicates. -/
namespace UHM.Occasion

structure Site (E : Type) where
  before : E → E → Prop
  clash : E → E → Prop
  refl : ∀ x, before x x
  trans : ∀ {x y z}, before x y → before y z → before x z
  antisymm : ∀ {x y}, before x y → before y x → x = y
  symm : ∀ {x y}, clash x y → clash y x

variable {E : Type} (S : Site E)

def Included (H K : E → Prop) := ∀ x, H x → K x

structure Configuration (H : E → Prop) : Prop where
  down : ∀ {x y}, S.before x y → H y → H x
  free : ∀ {x y}, H x → H y → ¬ S.clash x y

def Maximal (H : E → Prop) :=
  Configuration S H ∧ ∀ K, Configuration S K → Included H K → Included K H

def Initial (e : E) := ∀ p, S.before p e → p = e

/-- A direct clash propagates through both causal pasts, including
the two events themselves. A past can be internally inconsistent. -/
def Conflict (e f : E) :=
  ∃ p q, S.before p e ∧ S.before q f ∧ S.clash p q

def Possible (e : E) := ¬ Conflict S e e

def Allowed (H : E → Prop) (e : E) :=
  Possible S e ∧ ∀ f, H f → ¬ Conflict S e f

/-- One event can be added without first adjoining anything else. -/
def Enabled (H : E → Prop) (e : E) :=
  ¬ H e ∧ (∀ p, S.before p e → H p ∨ p = e) ∧ ¬ S.clash e e ∧
    ∀ q, H q → ¬ S.clash e q

theorem empty : Configuration S (fun _ => False) :=
  ⟨fun _ h => h,fun h => False.elim h⟩

variable {S} {H K : E → Prop} {e f : E}

theorem compatible (h : Configuration S H) (a : H e) (b : H f) : ¬ Conflict S e f := by
  rintro ⟨_,_,p,q,bad⟩
  exact h.free (h.down p a) (h.down q b) bad

theorem possible_iff : Possible S e ↔ ∃ H, Configuration S H ∧ H e := by
  refine ⟨fun ok => ⟨fun p => S.before p e,⟨S.trans,?_⟩,S.refl _⟩,?_⟩
  · exact fun a b bad => ok ⟨_,_,a,b,bad⟩
  rintro ⟨_,h,mem⟩
  exact compatible h mem mem

theorem empty_maximal : Maximal S (fun _ => False) ↔ ∀ e, ¬ Possible S e := by
  constructor
  · intro m e ok
    obtain ⟨H,h,he⟩ := possible_iff.mp ok
    exact m.2 H h (fun _ a => False.elim a) e he
  exact fun none => ⟨empty _,fun _ h _ e he => none e (compatible h he he)⟩

private theorem adjoin (h : Configuration S H) (a : Allowed S H e) :
    Configuration S (fun p => H p ∨ S.before p e) := by
  refine ⟨fun le => Or.imp (h.down le) (S.trans le),?_⟩
  rintro p q (hp|hp) (hq|hq) bad
  · exact h.free hp hq bad
  · exact a.2 p hp ⟨q,p,hq,S.refl _,S.symm bad⟩
  · exact a.2 q hq ⟨p,q,hp,S.refl _,bad⟩
  exact a.1 ⟨p,q,hp,hq,bad⟩

theorem allowed_iff (h : Configuration S H) :
    Allowed S H e ↔ ∃ K, Configuration S K ∧ Included H K ∧ K e := by
  refine ⟨fun a => ⟨_,adjoin h a,fun _ => Or.inl,.inr (S.refl _)⟩,?_⟩
  rintro ⟨_,k,inc,mem⟩
  exact ⟨compatible k mem mem,fun f hf => compatible k mem (inc f hf)⟩

/-- Sufficiency uses neither a finite inventory nor decidability. -/
theorem unopposed (h : Configuration S H) (ok : Allowed S H e)
    (none : ∀ f, Allowed S H f → ¬ Conflict S e f)
    (m : Maximal S K) (inc : Included H K) : K e := by
  have a : Allowed S K e := ⟨ok.1,fun f hf => none f ((allowed_iff h).mpr ⟨K,m.1,inc,hf⟩)⟩
  exact m.2 _ (adjoin m.1 a) (fun _ => Or.inl) e (.inr (S.refl _))

private theorem single (h : Configuration S H) (a : Enabled S H e) :
    Configuration S (fun p => H p ∨ p = e) := by
  constructor
  · rintro p q le (hq|rfl)
    · exact .inl (h.down le hq)
    exact a.2.1 p le
  rintro p q (hp|rfl) (hq|rfl) bad
  · exact h.free hp hq bad
  · exact a.2.2.2 _ hp (S.symm bad)
  · exact a.2.2.2 _ hq bad
  exact a.2.2.1 bad

variable [DecidableRel S.before] [DecidableRel S.clash]
  (xs : List E) (full : ∀ x, x ∈ xs)

omit [DecidableRel S.clash] in
private theorem minimal {P : E → Prop} [DecidablePred P] (he : P e) :
    ∃ r, P r ∧ S.before r e ∧ ∀ p ∈ xs, P p → S.before p r → p = r := by
  induction xs with
  | nil => exact ⟨e,he,S.refl _,fun _ a => False.elim (List.not_mem_nil a)⟩
  | cons a xs ih =>
    obtain ⟨r,hr,le,least⟩ := ih
    rcases Decidable.em (P a ∧ S.before a r) with ⟨ha,ar⟩|skip
    · refine ⟨a,ha,S.trans ar le,?_⟩
      intro p mem hp pa
      rcases List.mem_cons.mp mem with eq|m
      · exact eq
      have pr := least p m hp (S.trans pa ar)
      exact S.antisymm pa (pr.symm ▸ ar)
    refine ⟨r,hr,le,?_⟩
    intro p mem hp pr
    rcases List.mem_cons.mp mem with rfl|m
    · exact False.elim (skip ⟨hp,pr⟩)
    exact least p m hp pr

include full in
omit [DecidableRel S.clash] in
/-- For a finite inventory the global extension test reduces to a
single-event test. This imposes no preferred order among enabled events. -/
theorem maximal_iff [DecidablePred H] (h : Configuration S H) :
    Maximal S H ↔ ∀ e, ¬ Enabled S H e := by
  constructor
  · intro m e a
    exact a.1 (m.2 _ (single h a) (fun _ => Or.inl) e (.inr rfl))
  intro stop
  refine ⟨h,?_⟩
  intro K k inc e he
  by_cases yes : H e
  · exact yes
  have : DecidablePred (fun p => ¬ H p) := fun _ => inferInstance
  obtain ⟨r,missing,le,low⟩ := minimal (S := S) (P := fun p => ¬ H p) xs yes
  have hr := k.down le he
  refine False.elim (stop r ⟨missing,?_,k.free hr hr,fun q hq => k.free hr (inc q hq)⟩)
  intro p pr
  by_cases hp : H p
  · exact .inl hp
  exact .inr (low p (full _) hp pr)

include full in
private theorem scan (todo : List E) [DecidablePred H] (h : Configuration S H) :
    ∃ K, Configuration S K ∧ Included H K ∧ Nonempty (DecidablePred K) ∧
      ∀ L, Configuration S L → Included K L → ∀ x ∈ todo, L x → K x := by
  induction todo generalizing H with
  | nil => exact ⟨H,h,fun _ => id,⟨inferInstance⟩,fun _ _ _ _ mem => False.elim (List.not_mem_nil mem)⟩
  | cons e rest ih =>
    let J := fun p => H p ∨ S.before p e
    have : DecidablePred J := fun p => inferInstanceAs (Decidable (H p ∨ S.before p e))
    rcases Decidable.em (∃ p ∈ xs, ∃ q ∈ xs, J p ∧ J q ∧ S.clash p q) with bad|ok
    · obtain ⟨p,_,q,_,hp,hq,clash⟩ := bad
      obtain ⟨K,k,inc,dec,done⟩ := ih h
      refine ⟨K,k,inc,dec,?_⟩
      intro L l sub x mem hx
      rcases List.mem_cons.mp mem with rfl|later
      · have all : Included J L :=
          fun y hy => hy.elim (fun old => sub y (inc y old)) (fun le => l.down le hx)
        exact False.elim (l.free (all p hp) (all q hq) clash)
      exact done L l sub x later hx
    have j : Configuration S J :=
      ⟨fun le => Or.imp (h.down le) (S.trans le),
       fun {p q} a b c => ok ⟨p,full _,q,full _,a,b,c⟩⟩
    obtain ⟨K,k,inc,dec,done⟩ := ih j
    refine ⟨K,k,fun _ a => inc _ (.inl a),dec,?_⟩
    intro L l sub x mem hx
    rcases List.mem_cons.mp mem with rfl|later
    · exact inc _ (.inr (S.refl _))
    exact done L l sub x later hx

include full in
/-- Inspect every event once. A rejected causal past continues to
contain the same clash in every larger configuration. -/
theorem extend [DecidablePred H] (h : Configuration S H) :
    ∃ K, Maximal S K ∧ Included H K ∧ Nonempty (DecidablePred K) := by
  obtain ⟨K,k,sub,dec,done⟩ := scan xs full xs h
  exact ⟨K,⟨k,fun L l inc x => done L l inc x (full _)⟩,sub,dec⟩

include full in
/-- A fixed observed part may already exclude some competitors.
Only competitors still possible with that part can defeat necessity. -/
theorem forced_after [DecidablePred H] (h : Configuration S H) :
    (∀ K, Maximal S K → Included H K → K e) ↔
      Allowed S H e ∧ ∀ f, Allowed S H f → ¬ Conflict S e f := by
  constructor
  · intro must
    obtain ⟨K,k,inc,_⟩ := extend xs full h
    refine ⟨(allowed_iff h).mpr ⟨K,k.1,inc,must K k inc⟩,?_⟩
    intro f ok
    have : DecidablePred (fun p => H p ∨ S.before p f) := fun _ => inferInstance
    obtain ⟨L,l,sub,_⟩ := extend xs full (adjoin h ok)
    exact compatible l.1 (must L l (fun _ a => sub _ (.inl a))) (sub _ (.inr (S.refl _)))
  rintro ⟨ok,none⟩ K k inc
  exact unopposed h ok none k inc

include full in
theorem forced_iff :
    (∀ H, Maximal S H → H e) ↔ Possible S e ∧ ∀ f, Possible S f → ¬ Conflict S e f := by
  simpa [Allowed,Included] using forced_after (e := e) xs full (empty S)

include full in
/-- A missing possible event has a concrete obstruction inside this
history. It may be a clash with a prerequisite, away from the event. -/
theorem blocked [DecidablePred H] (m : Maximal S H) (ok : Possible S e) :
    ¬ H e ↔ ∃ p q, S.before p e ∧ H q ∧ S.clash p q := by
  constructor
  · intro missing
    rcases Decidable.em (∃ p ∈ xs, ∃ q ∈ xs, S.before p e ∧ H q ∧ S.clash p q) with hit|miss
    · obtain ⟨p,_,q,_,w⟩ := hit
      exact ⟨p,q,w⟩
    have a : Allowed S H e := by
      refine ⟨ok,?_⟩
      rintro f hf ⟨p,q,pe,qf,c⟩
      exact miss ⟨p,full _,q,full _,pe,m.1.down qf hf,c⟩
    exact False.elim (missing (m.2 _ (adjoin m.1 a) (fun _ => Or.inl) e (.inr (S.refl _))))
  rintro ⟨_,_,pe,hq,c⟩ he
  exact m.1.free (m.1.down pe he) hq c

include full in
theorem first [DecidablePred H] (m : Maximal S H) (someEvent : ∃ e, Possible S e) :
    ∃ r, Initial S r ∧ H r := by
  obtain ⟨e,ok⟩ := someEvent
  have occurs : ∃ f, H f := by
    by_cases he : H e
    · exact ⟨e,he⟩
    obtain ⟨_,q,_,hq,_⟩ := (blocked xs full m ok).mp he
    exact ⟨q,hq⟩
  obtain ⟨f,hf⟩ := occurs
  obtain ⟨r,hr,_,low⟩ := minimal (S := S) xs hf
  exact ⟨r,fun p le => low p (full _) (m.1.down le hr) le,hr⟩

include full in
theorem first_iff :
    (∀ H, Maximal S H → Nonempty (DecidablePred H) → ∃ r, Initial S r ∧ H r) ↔
      ∃ e, Possible S e := by
  constructor
  · intro must
    obtain ⟨K,k,_,dec⟩ := extend xs full (empty S)
    obtain ⟨r,_,hr⟩ := must K k dec
    exact ⟨r,compatible k.1 hr hr⟩
  rintro ok H m ⟨dec⟩
  exact first xs full m ok

include full in
theorem alternative (other : Possible S f) (bad : Conflict S e f) :
    ∃ H, Maximal S H ∧ H f ∧ ¬ H e ∧ Nonempty (DecidablePred H) := by
  have past : Configuration S (fun p => S.before p f) :=
    ⟨S.trans,fun a b c => other ⟨_,_,a,b,c⟩⟩
  obtain ⟨H,m,inc,dec⟩ := extend xs full past
  have hf := inc _ (S.refl _)
  exact ⟨H,m,hf,fun he => compatible m.1 he hf bad,dec⟩

namespace Fork

/-- Two copies of a two-event chain. Only their roots clash directly. -/
abbrev fork : Site (Bool × Bool) where
  before p q := p.1 = q.1 ∧ (p.2 = true → q.2 = true)
  clash p q := p.1 ≠ q.1 ∧ p.2 = false ∧ q.2 = false
  refl _ := ⟨rfl,id⟩
  trans a b := ⟨a.1.trans b.1,fun h => b.2 (a.2 h)⟩
  antisymm a b := Prod.ext a.1 (Bool.eq_iff_iff.mpr ⟨a.2,b.2⟩)
  symm a := ⟨Ne.symm a.1,a.2.2,a.2.1⟩

private def events := [(false,true),(true,true),(false,false),(true,false)]

private theorem covers : ∀ x, x ∈ events := by
  rintro ⟨_|_,_|_⟩ <;> decide

theorem possible (e : Bool × Bool) : Possible fork e := by
  rintro ⟨_,_,p,q,bad⟩
  exact bad.1 (p.1.trans q.1.symm)

theorem competing (e : Bool × Bool) : Conflict fork e (!e.1,e.2) := by
  refine ⟨(e.1,false),(!e.1,false),⟨rfl,fun h => Bool.noConfusion h⟩,
    ⟨rfl,fun h => Bool.noConfusion h⟩,?_,rfl,rfl⟩
  change e.1 ≠ !e.1
  cases e.1 <;> decide

theorem symmetric :
    Configuration fork (fun _ => False) ∧
    (∀ H, Maximal fork H → Nonempty (DecidablePred H) → ∃ r, Initial fork r ∧ H r) ∧
    (∀ e, Possible fork e ∧ ∃ H, Maximal fork H ∧ ¬ H e) ∧
    (∀ f, ¬ fork.clash (false,true) f) := by
  refine ⟨empty _,(first_iff (S := fork) events covers).mpr
      ⟨(false,false),possible _⟩,?_,fun _ h => Bool.noConfusion h.2.1⟩
  intro e
  obtain ⟨H,m,_,miss,_⟩ := alternative events covers (possible _) (competing e)
  exact ⟨possible e,H,m,miss⟩

end Fork

namespace Endless

/-- Each event has a strict predecessor. The numbers are labels, with
larger labels earlier in the causal order. -/
abbrev chain : Site Nat where
  before p q := q ≤ p
  clash _ _ := False
  refl := Nat.le_refl
  trans p q := Nat.le_trans q p
  antisymm p q := Nat.le_antisymm q p
  symm := id

theorem no_start :
    (∀ e, Possible chain e) ∧
    (∀ e, ¬ Enabled chain (fun _ => False) e) ∧
    ¬ Maximal chain (fun _ => False) ∧ Maximal chain (fun _ => True) ∧
    ∀ e, ¬ Initial chain e := by
  have ok : ∀ e, Possible chain e := fun _ ⟨_,_,_,_,bad⟩ => bad
  refine ⟨ok,?_,fun m => empty_maximal.mp m 0 (ok _),
    ⟨⟨fun _ _ => trivial,fun _ _ => id⟩,fun _ _ _ _ _ => trivial⟩,?_⟩
  · intro e a
    exact Nat.succ_ne_self e ((a.2.1 _ (Nat.le_succ e)).resolve_left id)
  intro e least
  exact Nat.succ_ne_self e (least _ (Nat.le_succ e))

end Endless
end UHM.Occasion
