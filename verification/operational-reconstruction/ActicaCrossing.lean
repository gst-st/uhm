import Std
set_option autoImplicit false

/-! A crossed preparation holds the observed side fixed and changes
its partner. The reference dynamics is a mathematical test. The actual
trajectory updates both components, with no intermediate reset. -/
namespace UHM.Crossing

variable {X Y O : Type}

/-- Observation after n updates. -/
def ray (f : X → X) (g : X → O) : Nat → X → O
  | 0 => g
  | n+1 => fun x => ray f g n (f x)

variable (F : X × Y → X × Y) (g : X → O) (a : Y)

def localStep (x : X) := (F (x,a)).1

/-- No observed influence in the full crossed panel through step n. -/
def Quiet (n : Nat) :=
  ∀ k ≤ n, ∀ x y z, ray F (g ∘ Prod.fst) k (x,y) = ray F (g ∘ Prod.fst) k (x,z)

/-- Observe the two first exits under the same local continuation. -/
def Test (n : Nat) :=
  ∀ k < n, ∀ x y, ray (localStep F a) g k (F (x,y)).1 =
    ray (localStep F a) g k (localStep F a x)

private theorem replace {n : Nat} (q : Quiet F g n) (k : Nat) (h : k ≤ n) (p : X × Y) :
    ray F (g ∘ Prod.fst) k p = ray (localStep F a) g k p.1 := by
  induction k generalizing p with
  | zero => rfl
  | succ k ih =>
    exact (q _ h p.1 p.2 a).trans (ih (Nat.le_of_succ_le h) (F (p.1,a)))

/-- A single reference value suffices even when the other component
has memory of unbounded size. -/
theorem crossed (n : Nat) : Quiet F g n ↔ Test F g a n := by
  constructor
  · intro q k h x y
    exact (replace F g a q k (Nat.le_of_lt h) (F (x,y))).symm.trans
      (replace F g a q (k+1) h (x,y))
  intro h
  have ref (k : Nat) (hk : k ≤ n) (p : X × Y) :
      ray F (g ∘ Prod.fst) k p = ray (localStep F a) g k p.1 := by
    induction k generalizing p with
    | zero => rfl
    | succ k ih =>
      exact (ih (Nat.le_of_succ_le hk) (F p)).trans (h _ hk p.1 p.2)
  exact fun k hk x y z => (ref k hk (x,y)).trans (ref k hk (x,z)).symm

/-- With a faithful local readout a single round already decides
whether the first projection factors through the local state. -/
theorem factor (a₀ : Y) (faithful : Function.Injective g) :
    Quiet F g 1 ↔ ∃ f : X → X, ∀ x y, (F (x,y)).1 = f x := by
  refine ⟨fun q => ⟨localStep F a₀,fun x y => faithful (q 1 (Nat.le_refl _) x y a₀)⟩,?_⟩
  rintro ⟨f,eq⟩ k hk x y z
  cases k with
  | zero => rfl
  | succ k =>
    have : k = 0 := by omega
    subst k
    exact congrArg g ((eq x y).trans (eq x z).symm)

section Bound
variable (f : X → X) [DecidableEq O]

private def Apart (n : Nat) (x y : X) :=
  ∃ i ∈ List.range (n+1), ray f g i x ≠ ray f g i y

private theorem capacity (xs l : List X) (unique : l.Nodup) (covered : l ⊆ xs) :
    l.length ≤ xs.length := by
  induction l generalizing xs with
  | nil => exact Nat.zero_le _
  | cons x t ih =>
    obtain ⟨left,right,eq⟩ := List.append_of_mem (covered List.mem_cons_self)
    subst xs
    have perm := List.perm_middle (a := x) (l₁ := left) (l₂ := right)
    rw [perm.length_eq]
    apply Nat.succ_le_succ
    obtain ⟨miss,once⟩ := List.nodup_cons.mp unique
    apply ih _ once
    intro y mem
    rcases List.mem_cons.mp (perm.subset (covered (List.mem_cons_of_mem _ mem))) with rfl|h
    · exact False.elim (miss mem)
    exact h

private theorem earlier {n : Nat} {x y : X}
    (diff : ray f g n x ≠ ray f g n y) :
    ∃ k ≤ n, ray f g k x ≠ ray f g k y ∧ ∀ i < k, ray f g i x = ray f g i y := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases h : ∃ i ∈ List.range n, ray f g i x ≠ ray f g i y
    · obtain ⟨i,hi,apart⟩ := h
      obtain ⟨k,lk,w⟩ := ih _ (List.mem_range.mp hi) apart
      exact ⟨k,Nat.le_trans lk (Nat.le_of_lt (List.mem_range.mp hi)),w⟩
    exact ⟨n,Nat.le_refl _,diff,fun i hi =>
      Decidable.byContradiction fun e => h ⟨i,List.mem_range.mpr hi,e⟩⟩

private instance {m : Nat} {x y : X} : Decidable (Apart g f m x y) := by
  unfold Apart
  infer_instance

/-- Each additional unread step costs one more local class, starting
with *all* the distinct initial readings, not just the separating pair. -/
private theorem grow (seeds : List X) (distinct : seeds.Pairwise fun x y => g x ≠ g y)
    {x y : X} {n : Nat} (diff : ray f g n x ≠ ray f g n y)
    (eq : ∀ i < n, ray f g i x = ray f g i y) :
    ∃ l : List X, l.length = seeds.length + n ∧ l.Pairwise (Apart g f n) := by
  induction n generalizing x y with
  | zero =>
    exact ⟨seeds,rfl,distinct.imp fun d => ⟨0,List.mem_range.mpr (by decide),d⟩⟩
  | succ n ih =>
    obtain ⟨l,len,pw⟩ := ih (x := f x) (y := f y) diff
      (fun i lt => eq _ (Nat.succ_lt_succ lt))
    have old : l.Pairwise (Apart g f (n+1)) := pw.imp (by
      rintro _ _ ⟨i,hi,d⟩
      exact ⟨i,List.mem_range.mpr (Nat.lt_succ_of_lt (List.mem_range.mp hi)),d⟩)
    have free : ∃ z, ∀ b ∈ l, Apart g f (n+1) z b := by
      by_cases h : ∃ b ∈ l, ¬ Apart g f (n+1) x b
      · obtain ⟨b,hb,bx⟩ := h
        refine ⟨y,fun c hc => Decidable.byContradiction fun cy => ?_⟩
        have matchB (i) (hi : i ≤ n+1) : ray f g i x = ray f g i b :=
          Decidable.byContradiction fun d => bx ⟨i,List.mem_range.mpr (Nat.lt_succ_of_le hi),d⟩
        have matchC (i) (hi : i ≤ n+1) : ray f g i y = ray f g i c :=
          Decidable.byContradiction fun d => cy ⟨i,List.mem_range.mpr (Nat.lt_succ_of_le hi),d⟩
        have pair : b = c ∨ Apart g f n b c := by
          apply List.Pairwise.forall_of_forall_of_flip
            (R := fun v w => v = w ∨ Apart g f n v w) (fun _ _ => .inl rfl)
            (pw.imp fun e => .inr e) _ hb hc
          exact pw.imp (by rintro _ _ ⟨i,hi,d⟩; exact .inr ⟨i,hi,Ne.symm d⟩)
        rcases pair with rfl | ⟨i,hi,d⟩
        · exact diff ((matchB _ (Nat.le_refl _)).trans (matchC _ (Nat.le_refl _)).symm)
        have lt := List.mem_range.mp hi
        exact d ((matchB i (Nat.le_of_lt lt)).symm.trans
          ((eq i lt).trans (matchC i (Nat.le_of_lt lt))))
      exact ⟨x,fun b hb => Decidable.byContradiction fun z => h ⟨b,hb,z⟩⟩
    obtain ⟨z,hz⟩ := free
    exact ⟨z::l,by simp [len,Nat.add_assoc],List.pairwise_cons.mpr ⟨hz,old⟩⟩

variable (states : List X) (full : ∀ x, x ∈ states)
    (seeds : List X) (distinct : seeds.Pairwise fun x y => g x ≠ g y)

include full distinct in
private theorem finite (x y : X)
    (agree : ∀ i < states.length - seeds.length + 1, ray f g i x = ray f g i y) :
    ∀ n, ray f g n x = ray f g n y := by
  intro n
  apply Decidable.byContradiction
  intro diff
  obtain ⟨k,_,d,same⟩ := earlier g f diff
  obtain ⟨l,len,pw⟩ := grow g f seeds distinct d same
  have nd : l.Nodup := pw.imp (by rintro _ _ ⟨_,_,ne⟩ rfl; exact ne rfl)
  have bound := capacity states l nd (fun {_} _ => full _)
  exact d (agree _ (by omega))

include full distinct in
/-- There is a uniform test across *all* crossed preparations. The
partner alphabet can be infinite and its evolution arbitrary. -/
theorem horizon (a₀ : Y) :
    Quiet F g (states.length - seeds.length + 1) ↔ ∀ n, Quiet F g n := by
  refine ⟨?_,fun h => h _⟩
  intro h n
  apply (crossed F g a₀ n).mpr
  have t := (crossed F g a₀ _).mp h
  exact fun k _ x y => finite g (localStep F a₀) states full seeds distinct _ _
    (fun i hi => t i hi x y) k

end Bound

namespace Ring
/- A reversible example for every size m+2. One value of the partner
closes the whole ring. The other isolates its last position. -/
variable (m : Nat)
abbrev Place := Fin (m+2)
abbrev top : Place m := ⟨m+1,Nat.lt_succ_self _⟩

def lamp (x : Place m) := decide (x.val = 0)

def prev (x : Place m) : Place m :=
  if x.val = 0 then top m else ⟨x.val-1,by omega⟩

def next (x : Place m) : Place m :=
  if h : x.val = m+1 then 0 else ⟨x.val+1,by omega⟩

def swap (x : Place m) : Place m :=
  if x = 0 then top m else if x = top m then 0 else x

def gate (p : Place m × Bool) :=
  (prev m (if p.2 then swap m p.1 else p.1),p.2)

def undo (p : Place m × Bool) :=
  (if p.2 then swap m (next m p.1) else next m p.1,p.2)

theorem reversible (p : Place m × Bool) :
    undo m (gate m p) = p ∧ gate m (undo m p) = p := by
  have np (x : Place m) : next m (prev m x) = x := by
    apply Fin.ext
    simp only [prev,next,top]
    split <;> split <;> simp_all [-Nat.right_eq_add]
    · rename_i h; exact False.elim (h rfl)
    · omega
    · omega
  have pn (x : Place m) : prev m (next m x) = x := by
    apply Fin.ext
    simp only [prev,next,top]
    split <;> split <;> simp_all [-Nat.right_eq_add] <;> omega
  have ss (x : Place m) : swap m (swap m x) = x := by
    have h : top m ≠ 0 := fun e => Nat.succ_ne_zero _ (congrArg Fin.val e)
    by_cases z : x = 0
    · subst x; simp [swap,h]
    by_cases t : x = top m
    · subst x; simp [swap,h]
    simp [swap,z,t]
  rcases p with ⟨x,b⟩
  cases b <;> simp [undo,gate,np,pn,ss]

private theorem light (k : Nat) (x : Place m) (hk : k ≤ x.val) :
    ray (localStep (gate m) false) (lamp m) k x = decide (x.val = k) := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    have move : localStep (gate m) false x = (⟨x.val-1,by omega⟩ : Place m) := by
      change prev m x = _
      rw [prev,ite_eq_right (by omega)]
    change ray _ _ k (localStep (gate m) false x) = _
    rw [move,ih _ (by simp; omega)]
    simp only [decide_eq_decide]
    exact ⟨fun _ => by omega,fun _ => by omega⟩

/-- Even an invertible joint update can require N-1 steps of all
crossed preparations when N=m+2 and the readout has two values. -/
theorem sharp :
    lamp m 0 ≠ lamp m (top m) ∧ Quiet (gate m) (lamp m) m ∧
    ray (gate m) (lamp m ∘ Prod.fst) (m+1) (top m,false) = true ∧
    ray (gate m) (lamp m ∘ Prod.fst) (m+1) (top m,true) = false := by
  have ne : top m ≠ 0 := fun e => Nat.succ_ne_zero _ (congrArg Fin.val e)
  have skip : gate m (top m,true) = (top m,true) := by
    simp [gate,swap,prev,ne]
  have stay (n : Nat) : ray (gate m) (lamp m ∘ Prod.fst) n (top m,true) = false := by
    induction n with
    | zero => simp [ray,lamp,top]
    | succ n ih => simpa only [ray,skip] using ih
  have q : Quiet (gate m) (lamp m) m := by
    apply (crossed _ _ false _).mpr
    intro k h x y
    cases y with
    | false => rfl
    | true =>
      let f := localStep (gate m) false
      change ray f _ k (prev m (swap m x)) = ray f _ k (prev m x)
      have dark (u : Place m) (lt : k < u.val) : ray f (lamp m) k u = false :=
        (light m k u (Nat.le_of_lt lt)).trans (decide_eq_false (Nat.ne_of_gt lt))
      have hi := dark (prev m (top m)) (by simp [prev]; omega)
      have lo := dark (prev m 0) (by simp [prev]; omega)
      by_cases z : x = 0
      · subst x; rw [swap,ite_eq_left rfl]; exact hi.trans lo.symm
      by_cases t : x = top m
      · rw [swap,ite_eq_right z,ite_eq_left t,t]; exact lo.trans hi.symm
      rw [swap,ite_eq_right z,ite_eq_right t]
  refine ⟨by simp [lamp],q,?_,stay _⟩
  have eq := replace (gate m) (lamp m) false q m (Nat.le_refl _)
    (gate m (top m,false))
  let u := (gate m (top m,false)).1
  have pos : u.val = m := by simp [u,gate,prev,top]
  exact eq.trans ((light m m u (Nat.le_of_eq pos.symm)).trans (decide_eq_true pos))

end Ring

/-- A single pair of preparations need not reveal the global
influence within the crossed horizon. The hidden count can be arbitrarily large. -/
def latch (p : Bool × Nat) : Bool × Nat :=
  (if p.2 = 0 then true else p.1,p.2-1)

private theorem delay (k n : Nat) :
    ray latch Prod.fst k (false,n) = decide (n < k) := by
  have onLamp (i) : ray latch Prod.fst i (true,0) = true := by
    induction i with
    | zero => rfl
    | succ i ih => exact ih
  induction k generalizing n with
  | zero => simp [ray]
  | succ k ih =>
    cases n with
    | zero => exact onLamp k
    | succ n =>
      change ray latch Prod.fst k (false,n) = _
      rw [ih]
      simp

theorem hidden (d : Nat) :
    ¬ Quiet latch id 1 ∧
    (∀ i ≤ d, ray latch Prod.fst i (false,d) = ray latch Prod.fst i (false,d+1)) ∧
    ray latch Prod.fst (d+1) (false,d) ≠ ray latch Prod.fst (d+1) (false,d+1) := by
  refine ⟨fun q => Bool.false_ne_true (q 1 (Nat.le_refl _) false 1 0),?_,?_⟩
  · intro i hi
    rw [delay,delay,decide_eq_false (Nat.not_lt.mpr hi),
      decide_eq_false (Nat.not_lt.mpr (Nat.le_succ_of_le hi))]
  rw [delay,delay]
  simp

end UHM.Crossing
