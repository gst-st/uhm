import ActicaCausalHorizon
set_option autoImplicit false

/-! Sharpness controls. Delay a single loss beyond a prescribed window,
or dilute an endless sequence of real rejections. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood
open Stream

def gated (g : Nat → Nat) : Rule where
  act i j := j+1+min 1 (min (i-j) (g j))
  law := by
    constructor
    · intro i;dsimp;omega
    · intro i j;dsimp;omega
    · intro i k le j;omega
    intro i j k le
    rcases Nat.eq_or_lt_of_le le with e|lt
    · rw [e];exact Nat.le_refl _
    omega

def lasting := gated (fun _ => 1)
def cutoff (k : Nat) := gated (fun j => k-j)

theorem never : Persists lasting 0 := by
  have high : Lead lasting.act 0 := by
    intro t
    change 0+t+1+min 1 (min ((0+1+t)-(0+t)) 1) = 0+1+t+1
    omega
  have ok := lasting.law.endures.mp (Or.inr high)
  intro t
  exact ok.imp (fun h => h t) (fun h => h t)

def cutoffModes (k : Nat) : Modes (cutoff k).act (k+1) where
  mode j := ⟨min j k,by omega⟩
  next := by
    intro i j e
    have same : min i k = min j k := congrArg Fin.val e
    apply Fin.ext
    change min (i+1) k = min (j+1) k
    omega
  reads := by
    intro i j u v gap e
    have same : min j k = min v k := congrArg Fin.val e
    change (j+1+min 1 (min (i-j) (k-j)) = i+1 ↔
      v+1+min 1 (min (u-v) (k-v)) = u+1)
    constructor <;> intro eq <;> omega

/-- Every earlier signal gives exactly the same response to every
command. The very last step of the finite test can reverse its answer. -/
theorem sharp (k : Nat) :
    (∀ i j, j < k → (cutoff k).act i j = lasting.act i j) ∧
    Survives (cutoff k).act 0 k ∧ ¬ Survives (cutoff k).act 0 (k+1) := by
  refine ⟨fun i j lt => ?_,Or.inr ?_,?_⟩
  · change j+1+min 1 (min (i-j) (k-j)) = j+1+min 1 (min (i-j) 1)
    omega
  · apply ((cutoff k).law.neighbors (Or.inr rfl) k).mpr
    intro j lt
    change 0+j+1+min 1 (min (1+j-(0+j)) (k-(0+j))) = 1+j+1
    omega
  rintro (slow|fast)
  · have e := ((cutoff k).law.neighbors (Or.inl rfl) (k+1)).mp slow 0 (by omega)
    change 2+min 1 (min 0 (k-1)) = 1 at e
    omega
  have e := ((cutoff k).law.neighbors (Or.inr rfl) (k+1)).mp fast k (by omega)
  change 0+k+1+min 1 (min (1+k-(0+k)) (k-(0+k))) = 1+k+1 at e
  omega

theorem delayed_selection (k : Nat) :
    Prevails (census [lasting,cutoff k] 0 lasting) (census [lasting,cutoff k] 0 (cutoff k)) :=
  (classification (List.mem_cons_self (a := lasting) (l := [cutoff k]))
    (List.mem_cons_of_mem _ List.mem_cons_self) 0).mpr ⟨never,k+1,(sharp k).2.2⟩

/-- The restrictive partner itself erases all distinctions. -/
def strictPartner : Rule := ⟨Realization.alternating,Realization.alternating_local⟩
def idle : Rule := ⟨fun _ j => j+1,Realization.independent.2.2.2.1⟩

theorem strict_slot (j : Nat) : slot strictPartner j (j+1) = 0 := by
  apply ite_eq_right
  exact fun e => Nat.ne_of_lt (Nat.lt_succ_self j)
    ((Realization.alternating_exact _ _).mp e)

theorem no_memory (s : Nat) : Lost strictPartner s := by
  refine ⟨3,?_⟩
  rintro (a|a) <;> exact a (Realization.merged _ _)

theorem bootstrap (r q : Rule) (s : Nat) :
    let w : World := fun _ => [(strictPartner,1)]
    Prevails (stock w s r) (stock w s q) ↔ Persists r s ∧ Lost q s := by
  intro w
  have a (t : Nat) : base w s t = 1 := by simp [base,w,total,strict_slot]
  have d (t : Nat) : denial w s t = 1 := by simp [denial,w,total,strict_slot]
  rw [selection (fun i => by rw [a i];decide : ∀ i, 0 < base w s i)]
  refine ⟨fun e => ⟨e.1,e.2.1⟩,fun e => ⟨e.1,e.2,?_⟩⟩
  exact Stream.frequent _ _ 1 (fun i => ⟨i,Nat.le_refl _,by rw [a,d];decide⟩)

def dilute : World := fun t => [(strictPartner,2),(idle,growing t - 1)]

theorem dilution_rates (s t : Nat) :
    base dilute s t = 2*growing t ∧ denial dilute s t = 2 := by
  have ok : slot idle (s+t) (s+t+1) = 1 := ite_eq_left ⟨rfl,rfl⟩
  have pos : 0 < growing t := Nat.mul_pos (Nat.succ_pos _) (Nat.succ_pos _)
  simp only [base,denial,dilute,total,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,
    strict_slot,ok]
  constructor <;> omega

/-- Even strict contacts at every age can have a bounded total effect. -/
theorem dilute_bound (s n : Nat) :
    ceiling dilute s n * (n+2) = 2*(n+1)*floorCount dilute s n := by
  have scale (b f : Nat → Nat) (e : ∀ t, f t = 2*b t) :
      count f 0 n = 2^n * count b 0 n := by
    induction n with
    | zero => rfl
    | succ t ih =>
      rw [count,count,ih,e,Nat.pow_succ]
      ac_rfl
  unfold ceiling floorCount
  rw [scale (plus growing (fun _ => 1)) _ (fun t => by
        rw [peak,plus,(dilution_rates s t).1,(dilution_rates s t).2,plus,Nat.mul_add,Nat.mul_one]),
    scale growing _ (fun t => (dilution_rates s t).1),Nat.mul_assoc,Stream.telescope]
  ac_rfl

theorem no_dominance (s : Nat) (r q : Rule) :
    ¬ Prevails (stock dilute s r) (stock dilute s q) := by
  have pos (i : Nat) : 0 < base dilute s i := by
    rw [(dilution_rates s i).1]
    exact Nat.mul_pos (by decide) (Nat.mul_pos (Nat.succ_pos _) (Nat.succ_pos _))
  intro win
  have pressure := ((selection pos).mp win).2.2
  obtain ⟨t,lt⟩ := (Stream.criterion _ _ pos).mpr pressure 2
  have e := Nat.mul_lt_mul_of_pos_right (lt t (Nat.le_refl _)) (Nat.succ_pos (t+1))
  change 2 * floorCount dilute s t * (t+2) < ceiling dilute s t * (t+2) at e
  rw [dilute_bound,Nat.mul_right_comm 2] at e
  exact Nat.not_lt_of_ge (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left 2 (Nat.le_succ _))) e

end UHM.Source.Feedback.Pool
