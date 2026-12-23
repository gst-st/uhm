import ActicaContactEcho
set_option autoImplicit false

/-! A finite list of *paths* represents the reachable preparations.
It stores no latent carrier identifiers. Each round explores a whole
depth, including paths that have not yet separated any reports. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport
variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)

def knows (ws : List (Path X)) (v : Path X) := ws.any fun w => echo L lamp a w v

def insert (ws : List (Path X)) (v : Path X) :=
  if knows L lamp a ws v then ws else v :: ws

def extend (pool : Path X) (ws : List (Path X)) :=
  ws.flatMap fun w => pool.map fun p => p :: w

def expand (pool : Path X) (ws : List (Path X)) :=
  (extend pool ws).foldl (insert L lamp a) ws

def layer (pool : Path X) : Nat → List (Path X)
  | 0 => [[]]
  | n+1 => expand L lamp a pool (layer pool n)

def closed (pool : Path X) (ws : List (Path X)) :=
  (extend pool ws).all (knows L lamp a ws)

def Legal (pool : Path X) (w : Path X) : Prop := ∀ p ∈ w, p ∈ pool

def Has (ws : List (Path X)) (z : X) := ∃ w ∈ ws, point L a w = z

variable {L lamp a} {pool : Path X} {w : Path X} {ws : List (Path X)} {n : Nat}

theorem pushed {v : Path X} :
    v ∈ extend pool ws ↔ ∃ u ∈ ws, ∃ p ∈ pool, p :: u = v := by
  simp only [extend,List.mem_flatMap,List.mem_map]

theorem kept (L : X → X → X) (lamp : X → Bool) (a : X) (vs : List (Path X)) (m : w ∈ ws) :
    w ∈ vs.foldl (insert L lamp a) ws := by
  induction vs generalizing ws with
  | nil => exact m
  | cons v vs ih =>
    apply ih
    unfold insert
    split
    · exact m
    · exact List.mem_cons_of_mem _ m

theorem provenance (L : X → X → X) (lamp : X → Bool) (a : X) (vs : List (Path X))
    (m : w ∈ vs.foldl (insert L lamp a) ws) : w ∈ ws ∨ w ∈ vs := by
  induction vs generalizing ws with
  | nil => exact .inl m
  | cons v vs ih =>
    rcases ih m with h|h
    · unfold insert at h
      split at h
      · exact .inl h
      rcases List.mem_cons.mp h with e|g
      · exact .inr (List.mem_cons.mpr (.inl e))
      · exact .inl g
    exact .inr (List.mem_cons_of_mem _ h)

theorem actual (m : w ∈ layer L lamp a pool n) : Legal pool w ∧ w.length ≤ n := by
  induction n generalizing w with
  | zero =>
    obtain rfl := List.mem_singleton.mp m
    exact ⟨fun _ e => False.elim (List.not_mem_nil e),Nat.le_refl 0⟩
  | succ n ih =>
    rw [layer,expand] at m
    rcases provenance L lamp a _ m with old|born
    · exact ⟨(ih old).1,Nat.le.step (ih old).2⟩
    obtain ⟨u,mu,p,hp,rfl⟩ := pushed.mp born
    refine ⟨?_,Nat.succ_le_succ (ih mu).2⟩
    intro x e
    rcases List.mem_cons.mp e with rfl|g
    · exact hp
    · exact (ih mu).1 _ g

variable (h : Bench L lamp a)
include h

theorem recognized : knows L lamp a ws w = true ↔ Has L a ws (point L a w) := by
  simp only [knows,List.any_eq_true,matchesPoint h,Has]

theorem included (vs : List (Path X)) (m : w ∈ vs) (base : List (Path X)) :
    Has L a (vs.foldl (insert L lamp a) base) (point L a w) := by
  induction vs generalizing base with
  | nil => exact False.elim (List.not_mem_nil m)
  | cons v vs ih =>
    rw [List.foldl_cons]
    rcases List.mem_cons.mp m with rfl|e
    · have hit : Has L a (insert L lamp a base w) (point L a w) := by
        unfold insert
        split
        · exact (recognized h).mp (by assumption)
        · exact ⟨w,List.mem_cons_self,rfl⟩
      obtain ⟨u,m,g⟩ := hit
      exact ⟨u,kept _ _ _ vs m,g⟩
    exact ih e _

theorem exhaustive (ok : Legal pool w) (len : w.length ≤ n) :
    Has L a (layer L lamp a pool n) (point L a w) := by
  induction n generalizing w with
  | zero =>
    cases w with
    | nil => exact ⟨[],List.mem_cons_self,rfl⟩
    | cons => exact False.elim (Nat.not_succ_le_zero _ len)
  | succ n ih =>
    rw [layer,expand]
    cases w with
    | nil =>
      obtain ⟨u,m,e⟩ := ih ok (Nat.zero_le n)
      exact ⟨u,kept _ _ _ _ m,e⟩
    | cons p v =>
      obtain ⟨u,m,e⟩ := ih (w := v) (fun r g => ok r (List.mem_cons_of_mem _ g))
        (Nat.le_of_succ_le_succ len)
      have step := included h _ (pushed.mpr ⟨u,m,p,ok p List.mem_cons_self,rfl⟩) (layer L lamp a pool n)
      exact (congrArg (Has L a _) (congrArg (effect L p) e)).mp step

theorem distinct (pool : Path X) (n : Nat) :
    ((layer L lamp a pool n).map (point L a)).Nodup := by
  have fold (vs base : List (Path X)) (clean : (base.map (point L a)).Nodup) :
      ((vs.foldl (insert L lamp a) base).map (point L a)).Nodup := by
    induction vs generalizing base with
    | nil => exact clean
    | cons v vs ih =>
      apply ih
      unfold insert
      split
      · exact clean
      rw [List.map_cons,List.nodup_cons]
      exact ⟨fun m => (by assumption : ¬ knows L lamp a base v = true)
        ((recognized h).mpr (List.mem_map.mp m)),clean⟩
  induction n with
  | zero => simp [layer]
  | succ n ih => exact fold _ _ ih

theorem final (done : closed L lamp a pool (layer L lamp a pool n) = true)
    (ok : Legal pool w) : Has L a (layer L lamp a pool n) (point L a w) := by
  induction w with
  | nil => exact exhaustive h ok (Nat.zero_le _)
  | cons p v ih =>
    obtain ⟨u,m,e⟩ := ih (fun r g => ok r (List.mem_cons_of_mem _ g))
    have next := (recognized h).mp ((List.all_eq_true.mp done) _
      (pushed.mpr ⟨u,m,p,ok p List.mem_cons_self,rfl⟩))
    exact (congrArg (Has L a _) (congrArg (effect L p) e)).mp next

end UHM.ContactTrace.Panel.Echo
