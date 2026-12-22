import ActicaReturnControls
import InquiryLineage
set_option autoImplicit false

/-! An extra population law. Each lineage inherits its current phase.
Every pulse allows one continuation. An exact response match releases
enough separate slots for B continuations in total, including the first.
The two types use the same pulse clock with independent resources. -/
namespace UHM.ActicaReturnLineage
open ActicaReturnControls ContactTransport OperationalNetwork.Actica.Autonomy
open OperationalNetwork.Inquiry.Lineage

variable {X Y : Type} [DecidableEq X] [DecidableEq Y]
variable {L : X → X → X} {M : Y → Y → Y} {a b : X} {c d : Y}
variable {p q B C m n : Nat}

/-- A stage starts at zero and tests the response after that pulse.
Neither the period nor a preferred return time is supplied. -/
def matchAt (xs : List X) (L : X → X → X) (a b : X) (i : Nat) :=
  xs.all (fun x => decide (L (run (L a) (i+1) b) x = L b x))

def slots (xs : List X) (L : X → X → X) (a b : X) (B i : Nat) :=
  if matchAt xs L a b i then List.range B else [0]

theorem addresses (xs : List X) (L : X → X → X) (a b : X) (hB : 0 < B) (i : Nat) :
    0 ∈ slots xs L a b B i ∧ (slots xs L a b B i).Nodup := by
  unfold slots
  split
  · exact ⟨List.mem_range.mpr hB,OperationalNetwork.Inquiry.Lineage.indices B⟩
  · decide

theorem readback {xs : List X} (full : ∀ x, x ∈ xs) {i : Nat} :
    matchAt xs L a b i = true ↔ L (run (L a) (i+1) b) = L b := by
  simp only [matchAt,List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun h => funext (fun x => h x (full x)),fun h x _ => congrFun h x⟩

def history (f : Nat → List Nat) (i : Nat) := (List.range i).map f

/-- The second type's share tends to zero over all pulse counts. -/
def Fades (m n : Nat) (f g : Nat → List Nat) :=
  ∀ r : Nat, ∃ k, ∀ i ≥ k,
    (r+1) * size n (history g i) < (together m n (history f i) (history g i)).length

variable {f g : Nat → List Nat}

private theorem splitAt (f : Nat → List Nat) (k i : Nat) :
    history f (k+i) = history f k ++ history (fun j => f (k+j)) i := by
  simp only [history,List.range_add,List.map_append,List.map_map,Function.comp_def]

private theorem gain_step (f : Nat → List Nat) (k : Nat) :
    gain (history f (k+1)) = gain (history f k) * (f k).length := by
  rw [history,List.range_succ,List.map_append,gain_append,List.map_singleton,
    gain_cons,gain_nil,Nat.mul_one]
  rfl

private theorem period_add (rep : ∀ i, f (p+i) = f i) (i : Nat) :
    history f (p+i) = history f p ++ history f i := by
  rw [splitAt,funext rep]

private theorem expand (pos : 0 < p) (rep : ∀ i, f (p+i) = f i) (i : Nat) :
    through (history f p) i = history f i := by
  have blocks (r k : Nat) : history f (p*r+k) =
      (List.replicate r (history f p)).flatten ++ history f k := by
    induction r with
    | zero => simp
    | succ r ih =>
      rw [Nat.mul_succ,Nat.add_comm (p*r),Nat.add_assoc,period_add rep,ih,
        List.replicate_succ,List.flatten_cons,List.append_assoc]
  rw [through,show (history f p).length = p by simp [history]]
  have part : (history f p).take (i%p) = history f (i%p) := by
    rw [history,← List.map_take,List.take_range,Nat.min_eq_left (Nat.le_of_lt (Nat.mod_lt i pos))]
    rfl
  rw [part,← blocks,Nat.div_add_mod]

private theorem compare (hm : 0 < m) (hn : 0 < n) (pos : 0 < p)
    (left : ∀ i, f (p+i) = f i) (right : ∀ i, g (p+i) = g i) :
    Fades m n f g ↔ gain (history g p) < gain (history f p) := by
  rw [← vanishes_iff hm hn (show (history f p).length = (history g p).length by simp [history])]
  simp only [Fades,Vanishes,expand pos left,expand pos right]

structure Cycle (f : Nat → List Nat) (p B : Nat) : Prop where
  pos : 0 < p
  live : 0 < B
  repeats : ∀ i, f (p+i) = f i
  product : gain (history f p) = B

omit [DecidableEq X] in
/-- Equal response rows remain equal after a fixed actor acts.
The carrier may differ when the response first returns. -/
private theorem carry (law : Law L) {u v : X} (eq : L u = L v) (a : X) (i : Nat) :
    L (run (L a) i u) = L (run (L a) i v) := by
  induction i generalizing u v with
  | zero => exact eq
  | succ i ih =>
    apply ih
    apply (law.unique a v _).mp
    intro x
    rw [law.moves,eq]

theorem cycle {xs : List X} (full : ∀ x, x ∈ xs) (law : Law L)
    (first : First L a b p) (hB : 0 < B) : Cycle (slots xs L a b B) p B := by
  obtain ⟨pos,back,early⟩ := first
  refine ⟨pos,hB,?_,?_⟩
  · intro i
    have eq : matchAt xs L a b (p+i) = matchAt xs L a b i := by
      unfold matchAt
      rw [Nat.add_assoc,append,carry law back]
    rw [slots,slots,eq]
  · cases p with
    | zero => contradiction
    | succ t =>
      have before : gain (history (slots xs L a b B) t) = 1 := by
        suffices ∀ k, k ≤ t → gain (history (slots xs L a b B) k) = 1 from
          this t (Nat.le_refl _)
        intro k
        induction k with
        | zero => intro _; rfl
        | succ k ih =>
          intro le
          have miss : slots xs L a b B k = [0] :=
            ite_eq_right (fun h => early (k+1) (by omega) (by omega) ((readback full).mp h))
          rw [gain_step,miss,ih (by omega)]
          rfl
      have hit : slots xs L a b B t = List.range B := ite_eq_left ((readback full).mpr back)
      rw [gain_step,hit,before,List.length_range,Nat.one_mul]

theorem Cycle.multiple (h : Cycle f p B) (q : Nat) :
    ∀ i, f (p*q+i) = f i := by
  intro i
  induction q with
  | zero => simp
  | succ q ih => rw [Nat.mul_succ,Nat.add_comm (p*q),Nat.add_assoc,h.repeats,ih]

theorem gain_cycles (h : Cycle f p B) (q : Nat) : gain (history f (p*q)) = B^q := by
  induction q with
  | zero => rw [Nat.mul_zero,Nat.pow_zero]; rfl
  | succ q ih =>
    rw [Nat.mul_succ,Nat.add_comm (p*q),period_add h.repeats,gain_append,h.product,ih,
      Nat.pow_succ']

/-- Exact comparison over all times, including partial common cycles. -/
theorem criterion (hm : 0 < m) (hn : 0 < n) (left : Cycle f p B) (right : Cycle g q C) :
    Fades m n f g ↔ C^p < B^q := by
  have rep : ∀ i, g (p*q+i) = g i := by rw [Nat.mul_comm]; exact right.multiple p
  rw [compare hm hn (Nat.mul_pos left.pos right.pos) (left.multiple q) rep,
    gain_cycles left,Nat.mul_comm p q,gain_cycles right]

theorem equal_yield (hm : 0 < m) (hn : 0 < n) (many : 1 < B)
    (left : Cycle f p B) (right : Cycle g q B) : Fades m n f g ↔ p < q := by
  rw [criterion hm hn left right]
  constructor
  · exact fun lt => Nat.lt_of_not_ge fun le =>
      Nat.not_le_of_gt lt (Nat.pow_le_pow_right left.live le)
  intro lt
  have step := Nat.mul_lt_mul_of_pos_left many (Nat.pow_pos (n := p) left.live)
  rw [Nat.mul_one,← Nat.pow_succ] at step
  exact Nat.lt_of_lt_of_le step (Nat.pow_le_pow_right left.live lt)

private theorem head (f : Nat → List Nat) (s t : Nat) :
    history (fun i => f (s+i)) (t+1) =
      f s :: history (fun i => f (s+1+i)) t := by
  rw [Nat.add_comm t,splitAt]
  simp only [← Nat.add_assoc]
  rfl

/-- Starting a census in another phase cyclically permutes the factors. -/
theorem Cycle.offset (h : Cycle f p B) (s : Nat) : Cycle (fun i => f (s+i)) p B := by
  refine ⟨h.pos,h.live,?_,?_⟩
  · intro i
    rw [Nat.add_left_comm s p,h.repeats]
  induction s with
  | zero => simpa using h.product
  | succ s ih =>
    cases p with
    | zero => exact False.elim (Nat.lt_irrefl 0 h.pos)
    | succ t =>
      rw [head,gain_cons] at ih
      rw [gain_step,show s+1+t = t+1+s by omega,h.repeats,Nat.mul_comm]
      exact ih

/-- During a fixed startup delay the founder simply persists. -/
def delay (d : Nat) (f : Nat → List Nat) (i : Nat) :=
  if i < d then [0] else f (i-d)

private theorem ready (h : Cycle f p B) (d k : Nat) (le : d ≤ k) :
    Cycle (fun i => delay d f (k+i)) p B := by
  have e : (fun i => delay d f (k+i)) = (fun i => f (k-d+i)) := by
    funext i
    rw [delay,ite_eq_right (by omega),show k+i-d = k-d+i by omega]
  rw [e]
  exact h.offset _

private theorem survives (h : Cycle f p B) (hm : 0 < m) (d k : Nat) :
    0 < size m (history (delay d f) k) := by
  rw [size_eq]
  apply Nat.mul_pos hm
  induction k with
  | zero => exact Nat.zero_lt_one
  | succ k ih =>
    rw [gain_step,delay]
    apply Nat.mul_pos ih
    split
    · exact Nat.zero_lt_one
    · cases p with
      | zero => exact False.elim (Nat.lt_irrefl 0 h.pos)
      | succ t =>
        have e := (h.offset (k-d)).product
        rw [head,gain_cons] at e
        exact Nat.pos_of_mul_pos_right (e.symm ▸ h.live)

private theorem later (s : Nat) :
    Fades m n f g ↔ Fades (size m (history f s)) (size n (history g s))
      (fun i => f (s+i)) (fun i => g (s+i)) := by
  have census (m : Nat) (f : Nat → List Nat) (i : Nat) : size m (history f (s+i)) =
      size (size m (history f s)) (history (fun j => f (s+j)) i) := by
    rw [splitAt,size_append,size_eq (size m _)]
  simp only [Fades,together_length,← census]
  constructor
  · intro h r
    obtain ⟨k,bound⟩ := h r
    exact ⟨k,fun i hi => bound (s+i) (by omega)⟩
  · intro h r
    obtain ⟨k,bound⟩ := h r
    refine ⟨s+k,fun i hi => ?_⟩
    have atI := bound (i-s) (by omega)
    rwa [Nat.add_sub_of_le (by omega : s ≤ i)] at atI

theorem delayed (hm : 0 < m) (hn : 0 < n) (left : Cycle f p B) (right : Cycle g q C)
    (u v : Nat) : Fades m n (delay u f) (delay v g) ↔ C^p < B^q :=
  (later (u+v)).trans (criterion (survives left hm _ _) (survives right hn _ _)
    (ready left _ _ (by omega)) (ready right _ _ (by omega)))

theorem selection {xs : List X} {ys : List Y} (full : ∀ x, x ∈ xs) (cover : ∀ y, y ∈ ys)
    (law : Law L) (other : Law M) (first : First L a b p) (second : First M c d q)
    (hm : 0 < m) (hn : 0 < n) (hB : 0 < B) (hC : 0 < C) :
    Fades m n (slots xs L a b B) (slots ys M c d C) ↔ C^p < B^q :=
  criterion hm hn (cycle full law first hB) (cycle cover other second hC)

open ActicaOrbitExamples ContactTransport.Limits Three

/-- The same two tables and founders. Changing only the yield at
the later return reverses the advantage from 8 versus 4 to 8 versus 9. -/
theorem reversal (hm : 0 < m) (hn : 0 < n) {x y : Three} {u v : Four}
    (xy : x ≠ y) (uv : u ≠ v) :
    let early := slots [red,blue,amber] reflect x y 2
    let late := slots all rotate u v
    Fades m n early (late 2) ∧ Fades n m (late 3) early := by
  have full : ∀ t : Three, t ∈ [red,blue,amber] := by intro t; cases t <;> simp
  obtain ⟨l,fst⟩ := two xy
  obtain ⟨r,snd⟩ := three uv
  have early := cycle full l.law fst (show 0 < 2 by decide)
  have late {k : Nat} (pos : 0 < k) := cycle cover r.law snd pos
  exact ⟨(equal_yield hm hn (by decide) early (late (by decide))).mpr (by decide),
    (criterion hn hm (late (show 0 < 3 by decide)) early).mpr (by decide)⟩

end UHM.ActicaReturnLineage
