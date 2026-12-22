import ActicaReturnControls
set_option autoImplicit false

/-! Interruption after a positive number of exposures strictly before
the first return. A message can distinguish phases. After that the
only observation is whether the original response has been restored.
We count these tests, allowing any finite word of actors between them. -/
namespace UHM.ActicaReturnRepair
open OperationalNetwork.Actica.Autonomy
open ContactTransport ContactScale OrbitImage ActicaReturnControls

variable {X : Type} {L : X → X → X} {a b : X} {p m q : Nat}

def play (L : X → X → X) (w : List X) (x : X) :=
  w.foldl (fun y s => L s y) x

/-- Each word acts on the state left by the preceding one. A match
stops the procedure and a miss has just one successor. -/
def Hits (L : X → X → X) (b : X) : List (List X) → X → Prop
  | [], _ => False
  | w :: ws, x =>
    let y := play L w x
    L y = L b ∨ (L y ≠ L b ∧ Hits L b ws y)

/-- Index zero denotes the first changed phase. Only the encoder
receives the index. Unused messages and shorter plans are allowed. -/
def Repair (L : X → X → X) (a b : X) (p m q : Nat) :=
  ∃ code : Fin (p-1) → Fin m, ∃ plan : Fin m → List (List X),
    (∀ j, (plan j).length ≤ q) ∧
    ∀ i, Hits L b (plan (code i)) (run (L a) (i.val+1) b)

/-- A common word cannot merge distinct responses, even if several
actors have the same response. -/
theorem cancelWord (law : Law L) (w : List X) {x y : X}
    (eq : L (play L w x) = L (play L w y)) : L x = L y := by
  induction w generalizing x y with
  | nil => exact eq
  | cons s w ih =>
    have step := ih (x := L s x) (y := L s y) eq
    funext z
    apply law.cancel s
    rw [← law.moves s x z, ← law.moves s y z, step]

private theorem repeatActor (n : Nat) (x : X) :
    play L (List.replicate n a) x = run (L a) n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ]
    exact ih (L a x)

theorem distinct (law : Law L) (first : First L a b p) :
    Function.Injective (fun i : Fin (p-1) => L (run (L a) (i.val+1) b)) := by
  have apart (u v : Nat) (lt : u < v) (endLt : v < p) :
      L (run (L a) u b) ≠ L (run (L a) v b) := by
    intro eq
    apply first.2.2 (v-u) (by omega) (by omega)
    apply cancelWord law (List.replicate u a)
    rw [repeatActor, repeatActor, ← append, Nat.sub_add_cancel (Nat.le_of_lt lt)]
    exact eq.symm
  intro i j eq
  rcases Nat.lt_trichotomy (i.val+1) (j.val+1) with lt|same|gt
  · exact False.elim (apart _ _ lt (by omega) eq)
  · exact Fin.ext (Nat.succ.inj same)
  · exact False.elim (apart _ _ gt (by omega) eq.symm)

/-- Cumulative words along the path of misses, one per test. -/
private def checkpoints : List (List X) → List (List X)
  | [] => []
  | w :: ws => w :: (checkpoints ws).map (w ++ ·)

private theorem count (ws : List (List X)) : (checkpoints ws).length = ws.length := by
  induction ws with
  | nil => rfl
  | cons w ws ih => rw [checkpoints, List.length_cons, List.length_map, ih, List.length_cons]

private theorem covered {ws : List (List X)} {x : X} (h : Hits L b ws x) :
    ∃ w ∈ checkpoints ws, L (play L w x) = L b := by
  induction ws generalizing x with
  | nil => exact False.elim h
  | cons w ws ih =>
    rw [checkpoints]
    rcases h with hit|⟨_,later⟩
    · exact ⟨w,List.mem_cons_self,hit⟩
    obtain ⟨v,hv,hit⟩ := ih later
    refine ⟨w ++ v,List.mem_cons_of_mem _ (List.mem_map.mpr ⟨v,hv,rfl⟩),?_⟩
    unfold play at *
    rwa [List.foldl_append]

/-- Delete one used checkpoint per phase. This needs neither an
equality test on functions nor a simultaneous choice of witnesses. -/
private theorem capacity {I W : Type} (R : I → W → Prop)
    (unique : ∀ i j w, R i w → R j w → i = j)
    (phases : List I) (words : List W) (nd : phases.Nodup)
    (hit : ∀ i ∈ phases, ∃ w ∈ words, R i w) :
    phases.length ≤ words.length := by
  induction phases generalizing words with
  | nil => exact Nat.zero_le _
  | cons i is ih =>
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp nd
    obtain ⟨w,hw,ok⟩ := hit i List.mem_cons_self
    obtain ⟨l,r,rfl⟩ := List.append_of_mem hw
    have rest (j : I) (hj : j ∈ is) : ∃ v ∈ l ++ r, R j v := by
      obtain ⟨v,hv,works⟩ := hit j (List.mem_cons_of_mem i hj)
      refine ⟨v,List.mem_append.mpr ?_,works⟩
      rcases List.mem_append.mp hv with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with rfl|h
      · exact False.elim (fresh (unique j i _ works ok ▸ hj))
      exact .inr h
    have le := ih (l ++ r) tail rest
    simp only [List.length_cons,List.length_append] at le ⊢
    omega

theorem necessary (law : Law L) (first : First L a b p) (repair : Repair L a b p m q) :
    p-1 ≤ m*q := by
  obtain ⟨code,plan,limit,hits⟩ := repair
  let words := fun j => checkpoints (plan j)
  have size (js : List (Fin m)) : (js.flatMap words).length ≤ js.length*q := by
    induction js with
    | nil => simp
    | cons j js ih =>
      rw [List.flatMap_cons,List.length_append,List.length_cons,Nat.succ_mul,Nat.add_comm]
      exact Nat.add_le_add ih (by unfold words; rw [count]; exact limit j)
  let R := fun (i : Fin (p-1)) w => L (play L w (run (L a) (i.val+1) b)) = L b
  have le := capacity R (fun _ _ w hi hj =>
    distinct law first (cancelWord law w (hi.trans hj.symm)))
    _ ((List.finRange m).flatMap words) (List.nodup_finRange _) (by
      intro i _
      obtain ⟨w,hw,ok⟩ := covered (hits i)
      exact ⟨w,List.mem_flatMap.mpr ⟨code i,List.mem_finRange _,hw⟩,ok⟩)
  simpa only [List.length_finRange] using Nat.le_trans le (size _)

/-- Skip the first n tests, then test after each further exposure. -/
def scan (a : X) (n : Nat) : Nat → List (List X)
  | 0 => []
  | k+1 => List.replicate (n+1) a :: List.replicate k [a]

private theorem scanLength (a : X) (n k : Nat) : (scan a n k).length = k := by
  cases k <;> simp [scan]

private theorem scanHits (first : First L a b p) {t n d k : Nat}
    (finish : t + (n+1) + d = p) (room : d < k) :
    Hits L b (scan a n k) (run (L a) t b) := by
  induction d generalizing t n k with
  | zero =>
    cases k with
    | zero => exfalso; omega
    | succ k =>
      rw [scan,Hits,repeatActor,← append]
      exact .inl (by rw [show t + (n+1) = p by omega]; exact first.2.1)
  | succ d ih =>
    cases k with
    | zero => exfalso; omega
    | succ k =>
      rw [scan,Hits,repeatActor,← append]
      refine .inr ⟨first.2.2 _ (by omega) (by omega),?_⟩
      have next := ih (t := t + (n+1)) (n := 0) (k := k) (by omega) (by omega)
      cases k with
      | zero => exfalso; omega
      | succ k =>
        rw [List.replicate_succ]
        exact next

/-- The encoder groups remaining waiting times 1, ..., p-1 in
successive blocks of q. The offset inside a block is never sent. -/
theorem sufficient (first : First L a b p) (budget : p-1 ≤ m*q) :
    Repair L a b p m q := by
  rw [Nat.mul_comm] at budget
  let remaining := fun i : Fin (p-1) => p-2-i.val
  have fits (i : Fin (p-1)) : remaining i / q < m := by
    apply Nat.lt_of_not_ge
    intro ge
    have le := Nat.mul_le_mul_left q ge
    have split := Nat.div_add_mod (remaining i) q
    unfold remaining at *
    omega
  let code := fun i : Fin (p-1) => (⟨remaining i / q,fits i⟩ : Fin m)
  refine ⟨code,fun j => scan a (q*j.val) q,fun j => by simp only [scanLength,Nat.le_refl],?_⟩
  intro i
  have pos : 0 < q := Nat.pos_of_mul_pos_right
    (Nat.lt_of_lt_of_le (Nat.lt_of_le_of_lt (Nat.zero_le _) i.isLt) budget)
  apply scanHits first (d := remaining i % q) _ (Nat.mod_lt _ pos)
  have split := Nat.div_add_mod (remaining i) q
  unfold code
  simp only
  unfold remaining at *
  omega

theorem repairIff (law : Law L) (first : First L a b p) :
    Repair L a b p m q ↔ p-1 ≤ m*q :=
  ⟨necessary law first,sufficient first⟩

/-- With no phase distinction and just one test, a detectable order
effect excludes the unchanged case. -/
theorem oneCheck (law : Law L) (first : First L a b p)
    (origin : Origin L a b) (order : OrderEffect L) :
    Repair L a b p 1 1 ↔ p = 2 := by
  have pos := first.1
  have ne : p ≠ 1 := by
    rintro rfl
    exact ActicaContactScale.firstChange law origin order first.2.1
  rw [repairIff law first]
  constructor <;> intro <;> omega

end UHM.ActicaReturnRepair
