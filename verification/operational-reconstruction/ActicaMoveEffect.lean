import ActicaMoveFlow
set_option autoImplicit false

/-! A contact is a directed opportunity to move one unit into a vacancy.
The list of contacts is fixed throughout the trial. Equal entries represent
distinct opportunities. The count concerns the next step only. -/
namespace UHM.MoveEffect
open BondTree MoveFlow

variable {V : Type}

def Ready (x : Field V) (e : Edge V) :=
  x e.1 = true ∧ x e.2 = false

def Enabled (es : List (Edge V)) (x : Field V) (e : Edge V) :=
  e ∈ es ∧ Ready x e

def Separate (e f : Edge V) :=
  e.1 ≠ f.1 ∧ e.1 ≠ f.2 ∧ e.2 ≠ f.1 ∧ e.2 ≠ f.2

variable {es : List (Edge V)} {x : Field V} {e f : Edge V}

theorem Separate.symm (s : Separate e f) : Separate f e :=
  ⟨Ne.symm s.1,Ne.symm s.2.2.1,Ne.symm s.2.1,Ne.symm s.2.2.2⟩

theorem Ready.apart (a : Ready x e) : e.1 ≠ e.2 := by
  intro equal
  have eq := congrArg x equal
  rw [a.1,a.2] at eq
  contradiction

variable [DecidableEq V]

private theorem unchanged {v : V} (x : Field V) (a : e.1 ≠ v) (b : e.2 ≠ v) :
    exchange e x v = x v := by
  simp [exchange,Ne.symm a,Ne.symm b]

theorem preserve (b : Ready x f) (s : Separate e f) : Ready (exchange e x) f := by
  unfold Ready
  rw [unchanged x s.1 s.2.2.1,unchanged x s.2.1 s.2.2.2]
  exact b

theorem survives (a : Enabled es x e) (b : Enabled es x f) :
    Enabled es (exchange e x) f ↔ Separate e f := by
  constructor
  · intro h
    refine ⟨?_,?_,?_,?_⟩
    · intro eq
      have no := h.2.1
      rw [← eq,exchange_left,a.2.2] at no
      contradiction
    · intro eq
      have no := congrArg x eq
      rw [a.2.1,b.2.2] at no
      contradiction
    · intro eq
      have no := congrArg x eq
      rw [a.2.2,b.2.1] at no
      contradiction
    intro eq
    have no := h.2.2
    rw [← eq,exchange_right,a.2.1] at no
    contradiction
  exact fun s => ⟨b.1,preserve b.2 s⟩

theorem conflict (a : Enabled es x e) (b : Enabled es x f) (shared : ¬Separate e f) :
    ¬Enabled es (exchange e x) f :=
  fun h => shared ((survives a b).mp h)

theorem commute (s : Separate e f) (x : Field V) :
    exchange f (exchange e x) = exchange e (exchange f x) := by
  funext v
  have t := s.symm
  by_cases a : e.1 = v
  · subst v
    rw [unchanged _ t.1 t.2.2.1,exchange_left,exchange_left,unchanged _ t.2.1 t.2.2.2]
  by_cases b : e.2 = v
  · subst v
    rw [unchanged _ t.2.1 t.2.2.2,exchange_right,exchange_right,unchanged _ t.1 t.2.2.1]
  rw [unchanged _ a b]
  by_cases c : f.1 = v
  · subst v
    rw [exchange_left,exchange_left,unchanged _ s.2.1 s.2.2.2]
  by_cases d : f.2 = v
  · subst v
    rw [exchange_right,exchange_right,unchanged _ s.1 s.2.2.1]
  rw [unchanged _ c d,unchanged _ c d,unchanged _ a b]

/-- The two displayed intermediate states are obtained by legal moves. -/
theorem diamond (a : Enabled es x e) (b : Enabled es x f) (s : Separate e f) :
    let R := fun u v => (u,v) ∈ es
    let y := exchange f (exchange e x)
    Walk R x (exchange e x) 1 ∧ Walk R (exchange e x) y 1 ∧
    Walk R x (exchange f x) 1 ∧ Walk R (exchange f x) y 1 := by
  intro R y
  have real {g : Edge V} {z : Field V} (h : Enabled es z g) :
      Walk R z (exchange g z) 1 :=
    .step h.1 h.2.1 h.2.2 (.stay _)
  refine ⟨real a,real ((survives a b).mpr s),real b,?_⟩
  unfold y
  rw [commute s]
  exact real ((survives b a).mpr s.symm)

def openCount (es : List (Edge V)) (x : Field V) : Nat :=
  (es.map fun g => (x g.1 && !x g.2).toNat).sum

def effect (es : List (Edge V)) (x : Field V) (e f : Edge V) : Int :=
  (openCount es (exchange f (exchange e x)) : Int) -
    openCount es (exchange e x) - openCount es (exchange f x) + openCount es x

private def pin (i j : V) : Int := if i = j then 1 else 0

def delta (e : Edge V) (u : V) := pin e.2 u - pin e.1 u

def mixed (e f g : Edge V) :=
  -(delta e g.1 * delta f g.2) - delta f g.1 * delta e g.2

private theorem shift (a : Ready x e) (v : V) :
    ((exchange e x v).toNat : Int) = (x v).toNat + delta e v := by
  by_cases p : e.1 = v
  · subst v
    rw [exchange_left,a.1,a.2]
    simp [delta,pin,Ne.symm a.apart]
  by_cases q : e.2 = v
  · subst v
    rw [exchange_right,a.1,a.2]
    simp [delta,pin,a.apart]
  rw [unchanged _ p q]
  simp [delta,pin,p,q]

omit [DecidableEq V] in
private theorem rate (x : Field V) (g : Edge V) :
    ((x g.1 && !x g.2).toNat : Int) =
      (x g.1).toNat * (1 - ((x g.2).toNat : Int)) := by
  cases x g.1 <;> cases x g.2 <;> decide

private theorem point (a : Ready x e) (b : Ready x f) (s : Separate e f) (g : Edge V) :
    let A := fun y : Field V => ((y g.1 && !y g.2).toNat : Int)
    A (exchange f (exchange e x)) - A (exchange e x) - A (exchange f x) + A x =
      mixed e f g := by
  intro A
  dsimp only [A]
  rw [rate,rate,rate,rate]
  simp only [shift (preserve b s),shift a,shift b,mixed,Int.mul_sub,Int.add_mul,Int.mul_add]
  omega

theorem expansion (es : List (Edge V)) (a : Ready x e) (b : Ready x f)
    (s : Separate e f) :
    effect es x e f = (es.map (mixed e f)).sum := by
  induction es with
  | nil => rfl
  | cons g gs ih =>
    have p := point a b s g
    have cons (z : Field V) : openCount (g::gs) z =
        (z g.1 && !z g.2).toNat + openCount gs z := by simp [openCount]
    unfold effect at ih ⊢
    rw [List.map_cons,List.sum_cons,cons,cons,cons,cons]
    dsimp only at p
    omega

private def hit (u v : V) (g : Edge V) :=
  decide (u = g.1 ∧ v = g.2 ∨ v = g.1 ∧ u = g.2)

def links (es : List (Edge V)) (u v : V) : Nat :=
  (es.map fun g => (hit u v g).toNat).sum

private theorem products {u v : V} (ne : u ≠ v) (g : Edge V) :
    ((hit u v g).toNat : Int) = pin u g.1 * pin v g.2 + pin v g.1 * pin u g.2 := by
  have count (a b c d : Prop) [Decidable a] [Decidable b] [Decidable c] [Decidable d]
      (opposed : a → c → False) :
      ((decide (a ∧ b ∨ c ∧ d)).toNat : Int) =
      (if a then 1 else 0) * (if b then 1 else 0) + (if c then 1 else 0) * (if d then 1 else 0) := by
    by_cases p : a
    · have q : ¬c := opposed p
      by_cases r : b <;> simp [p,q,r]
    by_cases q : c <;> by_cases r : d <;> simp [p,q,r]
  exact count (u = g.1) (v = g.2) (v = g.1) (u = g.2) (fun a c => ne (a.trans c.symm))

private theorem contribution (s : Separate e f) (g : Edge V) :
    mixed e f g =
      ((hit e.1 f.2 g).toNat : Int) + (hit e.2 f.1 g).toNat -
      (hit e.1 f.1 g).toNat - (hit e.2 f.2 g).toNat := by
  rw [products s.2.1,products s.2.2.1,products s.1,products s.2.2.2]
  simp only [mixed,delta,Int.sub_mul,Int.mul_sub]
  omega

/-- The second difference sees incidences between the two pairs of ends.
Oppositely oriented links contribute equally, including repeated contacts. -/
theorem formula (es : List (Edge V)) (a : Ready x e) (b : Ready x f) (s : Separate e f) :
    effect es x e f = (links es e.1 f.2 : Int) + links es e.2 f.1 -
      links es e.1 f.1 - links es e.2 f.2 := by
  rw [expansion es a b s]
  induction es with
  | nil => rfl
  | cons g gs ih =>
    have cons (u v : V) : links (g::gs) u v =
        (hit u v g).toNat + links gs u v := by simp [links]
    rw [List.map_cons,List.sum_cons,cons,cons,cons,cons,contribution s g]
    omega

/-! A positive mixed count alone does not identify joint creation. A
previously open contact disabled by either move contributes the same sign. -/

def Fresh (x : Field V) (e f g : Edge V) :=
  ¬Ready x g ∧ ¬Ready (exchange e x) g ∧ ¬Ready (exchange f x) g ∧
    Ready (exchange f (exchange e x)) g

def Lost (x : Field V) (e f g : Edge V) :=
  Ready x g ∧ ¬Ready (exchange e x) g ∧ ¬Ready (exchange f x) g ∧
    ¬Ready (exchange f (exchange e x)) g

variable {g : Edge V}

private theorem retreat (a : Ready x e) (after : Ready (exchange e x) g)
    (miss : ¬(g.1 = e.2 ∨ g.2 = e.1)) : Ready x g := by
  have h : e.1 ≠ g.1 := by
    intro eq
    have no := after.1
    rw [← eq,exchange_left,a.2] at no
    contradiction
  have k : e.2 ≠ g.2 := by
    intro eq
    have no := after.2
    rw [← eq,exchange_right,a.1] at no
    contradiction
  unfold Ready at after
  rw [unchanged _ h (fun t => miss (.inl t.symm)),
      unchanged _ (fun t => miss (.inr t.symm)) k] at after
  exact after

private theorem cross (a : Ready x e) (b : Ready x f) (s : Separate e f) :
    Fresh x e f (e.2,f.1) := by
  have u := unchanged x s.1 s.2.2.1
  have v := unchanged x s.symm.2.1 s.symm.2.2.2
  simp only [Fresh,Ready,u,v,exchange_left,exchange_right,a.1,a.2,b.1,b.2]
  simp
  rw [unchanged _ s.symm.2.1 s.symm.2.2.2,exchange_right,
      unchanged _ s.2.1 s.2.2.2,a.1,b.2]
  exact ⟨rfl,rfl⟩

theorem fresh_iff (a : Ready x e) (b : Ready x f) (s : Separate e f) :
    Fresh x e f g ↔ g = (e.2,f.1) ∨ g = (f.2,e.1) := by
  constructor
  · rintro ⟨_,ne,nf,both⟩
    have right : g.1 = f.2 ∨ g.2 = f.1 := by
      by_cases h : g.1 = f.2 ∨ g.2 = f.1
      · exact h
      exact False.elim (ne (retreat (preserve b s) both h))
    rw [commute s] at both
    have left : g.1 = e.2 ∨ g.2 = e.1 := by
      by_cases h : g.1 = e.2 ∨ g.2 = e.1
      · exact h
      exact False.elim (nf (retreat (preserve a s.symm) both h))
    rcases left with l|l <;> rcases right with r|r
    · exact False.elim (s.2.2.2 (l.symm.trans r))
    · exact .inl (Prod.ext l r)
    · exact .inr (Prod.ext r l)
    exact False.elim (s.1 (l.symm.trans r))
  rintro (rfl|rfl)
  · exact cross a b s
  obtain ⟨initial,h,k,fin⟩ := cross b a s.symm
  rw [commute s.symm] at fin
  exact ⟨initial,k,h,fin⟩

private theorem reverse (a : Ready x e) : Ready (exchange e x) e.swap := by
  exact ⟨(exchange_right e x).trans a.1,(exchange_left e x).trans a.2⟩

private theorem undo (e : Edge V) (x : Field V) : exchange e.swap (exchange e x) = x := by
  funext v
  by_cases p : e.1 = v
  · subst v
    exact (exchange_right e.swap _).trans (exchange_right e x)
  by_cases q : e.2 = v
  · subst v
    exact (exchange_left e.swap _).trans (exchange_left e x)
  rw [unchanged _ (show e.swap.1 ≠ v from q) p,unchanged _ p q]

theorem lost_iff (a : Ready x e) (b : Ready x f) (s : Separate e f) :
    Lost x e f g ↔ g = (e.1,f.2) ∨ g = (f.1,e.2) := by
  have rev : Separate f.swap e.swap := ⟨s.symm.2.2.2,s.symm.2.2.1,s.symm.2.1,s.symm.1⟩
  have u := reverse (preserve b s)
  have v := reverse (preserve a s.symm)
  rw [commute s.symm] at v
  have k := fresh_iff (g:=g) u v rev
  unfold Fresh at k
  rw [undo,undo,commute s,undo] at k
  simp only [Prod.fst_swap,Prod.snd_swap] at k
  rw [or_comm,← k]
  exact ⟨fun ⟨l,p,q,r⟩ => ⟨by rw [commute s] at r; exact r,p,q,l⟩,
    fun ⟨r,p,q,l⟩ => ⟨l,p,q,by rw [commute s]; exact r⟩⟩

/-- A third disjoint move cannot be indispensable for the readiness
of one next contact. That contact tests just two endpoint values. -/
theorem two_suffice {t : Edge V} (a : Ready x e) (b : Ready x f) (c : Ready x t)
    (s : Separate e f) (u : Separate e t) (v : Separate f t)
    (after : Ready (exchange t (exchange f (exchange e x))) g) :
    Ready (exchange f (exchange e x)) g ∨ Ready (exchange t (exchange e x)) g ∨
      Ready (exchange t (exchange f x)) g := by
  by_cases p : g.1 = e.2 ∨ g.2 = e.1
  · by_cases q : g.1 = f.2 ∨ g.2 = f.1
    · left
      apply retreat (preserve (preserve c u) v) after
      rintro (r|r) <;> rcases p with p|p <;> rcases q with q|q
      · exact u.2.2.2 (p.symm.trans r)
      · exact u.2.2.2 (p.symm.trans r)
      · exact v.2.2.2 (q.symm.trans r)
      · exact s.1 (p.symm.trans q)
      · exact s.2.2.2 (p.symm.trans q)
      · exact v.1 (q.symm.trans r)
      · exact u.1 (p.symm.trans r)
      · exact u.1 (p.symm.trans r)
    rw [commute v] at after
    exact .inr (.inl (retreat (preserve (preserve b s) v.symm) after q))
  rw [commute s,commute u] at after
  exact .inr (.inr (retreat (preserve (preserve a s.symm) u.symm) after p))

/-- Two networks on the same initial field, with the same two moves and
the same mixed count. In one case a new opportunity appears. In the
other, no opportunity remains at all. -/
theorem contrast :
    let a := (false,false)
    let b := (false,true)
    let c := (true,false)
    let d := (true,true)
    let x : Field (Bool × Bool) := fun i => !i.2
    let e := (a,b)
    let f := (c,d)
    let first := [e,f,(b,a),(d,c),(d,a)]
    let second := [e,f,(a,d)]
    let y := exchange f (exchange e x)
    Separate e f ∧ Enabled first x e ∧ Enabled first x f ∧
    Enabled second x e ∧ Enabled second x f ∧
    effect first x e f = 1 ∧ effect second x e f = 1 ∧
    Fresh x e f (d,a) ∧ Lost x e f (a,d) ∧
    openCount first x = 2 ∧ openCount first (exchange e x) = 2 ∧
    openCount first (exchange f x) = 2 ∧ openCount first y = 3 ∧
    openCount second x = 3 ∧ openCount second (exchange e x) = 1 ∧
    openCount second (exchange f x) = 1 ∧ openCount second y = 0 := by
  dsimp only [Separate,Enabled,Fresh,Lost,Ready]
  repeat' first | decide | constructor

end UHM.MoveEffect
