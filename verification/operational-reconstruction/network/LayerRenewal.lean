import Std

/-! How many hidden states are needed to erase the same distinction
repeatedly? A round consists of one available intervention followed by
the fixed production step. The intervention can depend on the layer
and the requested address. It must work on the whole input fibre.
Production has no access to that request except via the prepared state. -/
set_option autoImplicit false

namespace UHM.LayerRenewal

variable {A : Type} {F : A → A}

structure Source (F : A → A) where
  State : Nat → Type
  port : (t : Nat) → State t → A
  step : (t : Nat) → State t → State (t+1)
  next : ∀ t x, port (t+1) (step t x) = F (port t x)
  Command : Type
  fire : (t : Nat) → Command → State t → Option (State t)

namespace Source

variable (L : Source F) {t n b : Nat} {a u : A}

abbrev Fibre (t : Nat) (a : A) := {x : L.State t // L.port t x = a}

/-- A bound on distinct physical states at one address.
No bound on the number of addresses or on earlier layers is required. -/
def Room (t : Nat) (a : A) (b : Nat) :=
  ∀ xs : List (L.Fibre t a), xs.Nodup → xs.length ≤ b

/-- A single executable control takes all preparations at a to i.
Only distinctions within the original fibre have to survive the control. -/
def Can (t : Nat) (a i : A) :=
  ∃ (c : L.Command) (g : L.Fibre t a → L.Fibre t i),
    (∀ x, L.fire t c x.val = some (g x).val) ∧ Function.Injective g

inductive Reach (seed : L.State t) : (k : Nat) → L.State (t+k) → Prop where
  | start : Reach seed 0 seed
  | more {k : Nat} {x z : L.State (t+k)} (c : L.Command) :
      Reach seed k x → L.fire (t+k) c x = some z →
      Reach seed (k+1) (L.step (t+k) z)

/-- Different branches have different addresses just before production.
Keep the actual command and its result as witnesses for each output. -/
private theorem branches (keep : Function.Injective (L.step t))
    (xs : List (L.Fibre t a)) (once : xs.Nodup)
    (inputs : List A) (distinct : inputs.Nodup)
    (same : ∀ i ∈ inputs, F i = u) (can : ∀ i ∈ inputs, L.Can t a i) :
    ∃ ys : List (L.Fibre (t+1) u), ys.Nodup ∧ ys.length = inputs.length * xs.length ∧
      ∀ y ∈ ys, ∃ x ∈ xs, ∃ c z, L.fire t c x.val = some z ∧
        L.port t z ∈ inputs ∧ L.step t z = y.val := by
  induction inputs with
  | nil => exact ⟨[], by simp⟩
  | cons i is ih =>
    obtain ⟨fresh,nd⟩ := List.nodup_cons.mp distinct
    obtain ⟨ys,unique,len,path⟩ := ih nd
      (fun j e => same j (List.mem_cons_of_mem _ e))
      (fun j e => can j (List.mem_cons_of_mem _ e))
    obtain ⟨c,g,issued,inj⟩ := can i List.mem_cons_self
    let f : L.Fibre t a → L.Fibre (t+1) u := fun x =>
      ⟨L.step t (g x).val, by rw [L.next,(g x).property,same i List.mem_cons_self]⟩
    have faithful : Function.Injective f :=
      fun _ _ eq => inj (Subtype.ext (keep (congrArg Subtype.val eq)))
    refine ⟨xs.map f ++ ys, List.pairwise_append.mpr
      ⟨List.Pairwise.map f (fun _ _ ne e => ne (faithful e)) once,unique,?_⟩,?_,?_⟩
    · intro y hy z hz eq
      obtain ⟨x,_,rfl⟩ := List.mem_map.mp hy
      obtain ⟨_,_,_,v,_,hv,h⟩ := path z hz
      have e : v = (g x).val := keep (h.trans (congrArg Subtype.val eq.symm))
      rw [e,(g x).property] at hv
      exact fresh hv
    · rw [List.length_append,List.length_map,len,List.length_cons,Nat.succ_mul,Nat.add_comm]
    intro y hy
    rcases List.mem_append.mp hy with left|right
    · obtain ⟨x,hx,rfl⟩ := List.mem_map.mp left
      exact ⟨x,hx,c,_,issued x,List.mem_cons.mpr (.inl (g x).property),rfl⟩
    obtain ⟨x,hx,d,z,run,tag,hit⟩ := path y right
    exact ⟨x,hx,d,z,run,List.mem_cons_of_mem _ tag,hit⟩

/-- Starting at any age and any single preparation, an r-way merger
gives r^n physically distinct endpoints at u. Only the first round
needs access from the seed's address. Later rounds all start at u. -/
theorem growth (seed : L.State t) (inputs : List A) (distinct : inputs.Nodup)
    (same : ∀ i ∈ inputs, F i = u)
    (keep : ∀ k < n, Function.Injective (L.step (t+k)))
    (can : ∀ k < n, ∀ i ∈ inputs, L.Can (t+k) (if k = 0 then L.port t seed else u) i) :
    ∃ xs : List (L.Fibre (t+n) (if n = 0 then L.port t seed else u)),
      xs.Nodup ∧ xs.length = inputs.length ^ n ∧ ∀ x ∈ xs, L.Reach seed n x.val := by
  induction n with
  | zero =>
    exact ⟨[⟨seed,rfl⟩],by simp,rfl,fun _ e => by
      obtain rfl := List.mem_singleton.mp e
      exact .start⟩
  | succ n ih =>
    obtain ⟨xs,nd,len,old⟩ := ih (fun k hk => keep k (Nat.lt_succ_of_lt hk))
      (fun k hk => can k (Nat.lt_succ_of_lt hk))
    obtain ⟨ys,unique,count,path⟩ := L.branches (keep n (Nat.lt_succ_self n)) xs nd
      inputs distinct same (can n (Nat.lt_succ_self n))
    refine ⟨ys,unique,?_,?_⟩
    · exact count.trans (by rw [len,Nat.pow_succ'])
    intro y hy
    obtain ⟨x,hx,c,z,fire,_,hit⟩ := path y hy
    rw [← hit]
    exact .more c (old x hx) fire

theorem cost (seed : L.State t) (pos : 0 < n)
    (inputs : List A) (distinct : inputs.Nodup) (same : ∀ i ∈ inputs, F i = u)
    (keep : ∀ k < n, Function.Injective (L.step (t+k)))
    (can : ∀ k < n, ∀ i ∈ inputs, L.Can (t+k) (if k = 0 then L.port t seed else u) i)
    (room : L.Room (t+n) u b) : inputs.length ^ n ≤ b := by
  obtain ⟨xs,nd,len,_⟩ := L.growth seed inputs distinct same keep can
  rw [← len]
  exact (show L.Room (t+n) (if n = 0 then L.port t seed else u) b by
    rw [ite_eq_right (Nat.ne_of_gt pos)]
    exact room) xs nd

/-- Test only the capacity at the end of the chosen window. A bound
strictly below one extra binary digit per round forbids any merger. -/
theorem noMerge [DecidableEq A] (seed : L.State t) (pos : 0 < n)
    (keep : ∀ k < n, Function.Injective (L.step (t+k)))
    (can : ∀ k < n, ∀ a i, L.Can (t+k) a i)
    (small : ∀ a, ∃ b, L.Room (t+n) a b ∧ b < 2^n) : Function.Injective F := by
  intro i j eq
  by_cases e : i = j
  · exact e
  obtain ⟨bound,room,lt⟩ := small (F j)
  have le : 2^n ≤ bound := L.cost seed pos [i,j] (by simp [e]) (by simp [eq])
    keep (fun k hk a _ => can k hk _ a) room
  exact False.elim (Nat.not_lt_of_ge le lt)

end Source

/-- Count against any covering list without a decision procedure
for equality of the physical states. -/
theorem fit {X : Type} {xs ys : List X} (nd : xs.Nodup) (sub : xs ⊆ ys) :
    xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    have shorter : xs ⊆ l ++ r := by
      intro y e
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem x e)) with h|h
      · exact List.mem_append_left _ h
      exact List.mem_append_right _ ((List.mem_cons.mp h).resolve_left (fun eq => miss (eq ▸ e)))
    have le := ih tail shorter
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

/-! The bound is attained at every age. One fresh tape cell receives
the entire old address. All interventions are permutations of physical
states at fixed age. The visible autonomous update is a constant. -/
namespace Tape

variable {r n b : Nat}

abbrev Word (r n : Nat) := {w : List (Fin r) // w.length = n}

def push (i : Fin r) (w : Word r n) : Word r (n+1) :=
  ⟨i :: w.val, by rw [List.length_cons,w.property]⟩

def exchange (a i x : Fin r) := if x = a then i else if x = i then a else x

theorem twice (a i x : Fin r) : exchange a i (exchange a i x) = x := by
  by_cases e : x = a
  · subst x
    by_cases h : i = a <;> simp [exchange,h]
  by_cases h : x = i
  · subst x
    simp [exchange,e]
  simp [exchange,e,h]

def tape (u : Fin r) : Source (fun _ => u) where
  State k := Fin r × Word r k
  port _ := Prod.fst
  step _ x := (u,push x.1 x.2)
  next _ _ := rfl
  Command := Fin r × Fin r
  fire _ c x := some (exchange c.1 c.2 x.1,x.2)

theorem keeps (u : Fin r) (n : Nat) : Function.Injective ((tape u).step n) := by
  intro x y eq
  have e : x.1 :: x.2.val = y.1 :: y.2.val := congrArg (fun z => z.2.val) eq
  obtain ⟨a,b⟩ := List.cons.inj e
  exact Prod.ext a (Subtype.ext b)

theorem access (u : Fin r) (n : Nat) (a i : Fin r) : (tape u).Can n a i := by
  let g : (tape u).Fibre n a → (tape u).Fibre n i := fun x => ⟨(i,x.val.2),rfl⟩
  refine ⟨(a,i),g,?_,?_⟩
  · intro x
    have e : x.val.1 = a := x.property
    change some (exchange a i x.val.1,x.val.2) = some (i,x.val.2)
    simp [e,exchange]
  intro x y eq
  exact Subtype.ext (Prod.ext (x.property.trans y.property.symm)
    (congrArg (fun z => z.val.2) eq))

def words (r : Nat) : (n : Nat) → List (Word r n)
  | 0 => [⟨[],rfl⟩]
  | n+1 => (List.finRange r).flatMap fun i => (words r n).map (push i)

theorem count (r n : Nat) : (words r n).length = r^n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [words,List.length_flatMap,List.length_map,ih,List.map_const',
      List.sum_replicate_nat,List.length_finRange,Nat.pow_succ']

theorem covers (w : Word r n) : w ∈ words r n := by
  induction n with
  | zero =>
    obtain ⟨xs,h⟩ := w
    obtain rfl := List.eq_nil_of_length_eq_zero h
    exact List.mem_cons_self
  | succ n ih =>
    obtain ⟨_ | ⟨i,xs⟩,h⟩ := w
    · contradiction
    let v : Word r n := ⟨xs,Nat.succ.inj h⟩
    exact List.mem_flatMap.mpr ⟨i,List.mem_finRange _,List.mem_map.mpr ⟨v,ih v,rfl⟩⟩

/-- Even at the reset address itself exactly r^n preparations fit.
At positive ages the lower bound is witnessed from a single blank tape. -/
theorem sharp (u : Fin r) (n b : Nat) : (tape u).Room n u b ↔ r^n ≤ b := by
  constructor
  · intro room
    let seed : (tape u).State 0 := (u,⟨[],rfl⟩)
    cases n with
    | zero => exact room [⟨seed,rfl⟩] (by simp)
    | succ n =>
      have bound := (tape u).cost (n := n+1) (u := u) seed (Nat.succ_pos _)
        (List.finRange r) (List.nodup_finRange _) (fun _ _ => rfl)
        (fun k _ => keeps u _) (fun k _ i _ => access u _ _ i)
        (by rw [Nat.zero_add]; exact room)
      rwa [List.length_finRange] at bound
  intro le xs nd
  let place : Word r n → (tape u).Fibre n u := fun w => ⟨(u,w),rfl⟩
  have sub : xs ⊆ (words r n).map place := by
    intro x _
    exact List.mem_map.mpr ⟨x.val.2,covers _,Subtype.ext (Prod.ext x.property.symm rfl)⟩
  have bound := fit nd sub
  rw [List.length_map,count] at bound
  exact Nat.le_trans bound le

end Tape

/-! All visible addresses can be prepared, even at arbitrarily late
layers, while the autonomous step only ever produces false. Production
increments the physical index injectively. Rewriting the address from
outside discards the old index, so the cohort cannot be doubled. -/
namespace Counter

def reset (_ : Bool) := false

def write (n : Nat) (i : Bool) : Fin (n+2) :=
  if i then ⟨0,by omega⟩ else ⟨1,by omega⟩

def device : Source reset where
  State n := Fin (n+2)
  port _ x := decide (x.val = 0)
  step _ x := x.succ
  next _ _ := rfl
  Command := Bool
  fire n i _ := some (write n i)

theorem external (n : Nat) (i : Bool) :
    ∃ c, ∀ x, ∃ z, device.fire n c x = some z ∧ device.port n z = i := by
  refine ⟨i,fun _ => ⟨write n i,rfl,?_⟩⟩
  cases i <;> rfl

theorem keeps (n : Nat) : Function.Injective (device.step n) :=
  fun _ _ eq => Fin.ext (Nat.succ.inj (congrArg Fin.val eq))

theorem linear (n : Nat) (a : Bool) : device.Room n a (n+2) := by
  intro xs nd
  let index : device.Fibre n a → Fin (n+2) := Subtype.val
  have once : (xs.map index).Nodup :=
    List.Pairwise.map index (fun _ _ ne eq => ne (Subtype.ext eq)) nd
  have sub : xs.map index ⊆ List.finRange (n+2) := fun _ _ => List.mem_finRange _
  simpa only [List.length_map,List.length_finRange] using fit once sub

theorem erases : ¬ device.Can 1 false true := by
  rintro ⟨c,g,h,inj⟩
  let x : device.Fibre 1 false := ⟨⟨1,by decide⟩,rfl⟩
  let y : device.Fibre 1 false := ⟨⟨2,by decide⟩,rfl⟩
  have e : g x = g y := Subtype.ext (Option.some.inj ((h x).symm.trans (h y)))
  exact (by decide : (1 : Nat) ≠ 2) (congrArg (fun z => z.val.val) (inj e))

theorem control :
    (∀ a, ∃ b, device.Room 3 a b ∧ b < 2^3) ∧ ¬ Function.Injective reset :=
  ⟨fun a => ⟨5,linear 3 a,by decide⟩,
   fun inj => Bool.noConfusion (inj (a₁ := false) (a₂ := true) rfl)⟩

end Counter

end UHM.LayerRenewal
