import ActicaPolicy
set_option autoImplicit false

/-! Intervention check. The window now contains the consequences of
the policy's own commands. Every initial word in the sensor alphabet
is possible. The clock is used by the proof only. -/
namespace OperationalNetwork.Actica.Policy
variable {S B A : Type} (D : Plant S B A) [DecidableEq B]

def alphabet := (D.states.map D.f).eraseDups

theorem symbol (x : S) : D.f x ∈ alphabet D :=
  List.mem_eraseDups.mpr (List.mem_map.mpr ⟨x,D.full _,rfl⟩)

def words : Nat → List (List B)
  | 0 => [[]]
  | n+1 => (words n).flatMap fun w => (alphabet D).map fun b => b :: w

theorem allowed (n : Nat) (w : List B) :
    w ∈ words D n ↔ w.length = n ∧ ∀ b ∈ w, b ∈ alphabet D := by
  induction n generalizing w with
  | zero =>
    simp only [words,List.mem_singleton,List.length_eq_zero_iff]
    exact ⟨fun h => ⟨h,by rw [h]; exact fun _ a => False.elim (List.not_mem_nil a)⟩,And.left⟩
  | succ n ih =>
    cases w with
    | nil =>
      constructor
      · intro bad
        obtain ⟨_,_,yes⟩ := List.mem_flatMap.mp bad
        obtain ⟨_,_,e⟩ := List.mem_map.mp yes
        contradiction
      intro bad
      exact False.elim (Nat.noConfusion bad.1)
    | cons b w =>
      simp only [words,List.mem_flatMap,List.mem_map,List.cons.injEq,ih,List.length_cons,
        Nat.succ.injEq]
      constructor
      · rintro ⟨_,⟨l,h⟩,_,mem,rfl,rfl⟩
        refine ⟨l,fun u m => ?_⟩
        rcases List.mem_cons.mp m with rfl|i
        · exact mem
        exact h _ i
      rintro ⟨l,h⟩
      exact ⟨w,⟨l,fun t ht => h t (List.mem_cons_of_mem _ ht)⟩,
        b,h b List.mem_cons_self,rfl,rfl⟩

abbrev Frame (n : Nat) := S × {w // w ∈ words D n}
variable {D} {n : Nat}

def key (s : Frame D n) := s.2.val ++ [D.f s.1]

theorem current (s : Frame D n) : key s ∈ words D (n+1) := by
  obtain ⟨size,ok⟩ := (allowed D _ _).mp s.2.property
  refine (allowed D _ _).mpr ⟨by simp [key,size],?_⟩
  intro a hit
  rcases List.mem_append.mp hit with l|r
  · exact ok a l
  rw [List.mem_singleton.mp r]
  exact symbol _ _

def control (p : List B → A) (s : Frame D n) : Frame D n :=
  (D.act (p (key s)) s.1,⟨(key s).tail,by
    obtain ⟨l,h⟩ := (allowed D _ _).mp (current s)
    exact (allowed D _ _).mpr ⟨by rw [List.length_tail,l,Nat.succ_sub_one],
      fun b hb => h b (List.mem_of_mem_tail hb)⟩⟩)

variable (D) (n : Nat) (p : List B → A)

def frames := D.states.flatMap fun x => (words D n).attach.map fun w => (x,w)

theorem cover (s : Frame D n) : s ∈ frames D n :=
  List.mem_flatMap.mpr ⟨s.1,D.full _,List.mem_map.mpr ⟨s.2,List.mem_attach _ _,rfl⟩⟩

/-- Uniform correct dynamics after a possibly start-dependent transient. -/
def Settles := ∀ s : Frame D n, ∃ t, ∀ k ≥ t,
  let z := Autonomy.run (control p) k s
  Fits D z.1 (p (key z))

private def graph : Tail.Setup (Frame D n) Unit Unit :=
  ⟨frames D n,cover D n,control p,fun _ => true,fun _ => (),fun _ => (),fun _ _ => true⟩

private theorem sameRun (s : Frame D n) (k : Nat) :
    Tail.run (graph D n p) k s = Autonomy.run (control p) k s := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Tail.run,ih,Autonomy.append]
    rfl

def delay := (frames D n).length - 1

theorem settledIff : Settles D n p ↔
    ∀ s : Frame D n, let z := Autonomy.run (control p) (delay D n) s
      Fits D z.1 (p (key z)) := by
  constructor
  · intro h s
    obtain ⟨t,late⟩ := h s
    obtain ⟨j,le,e⟩ := Tail.returns (graph D n p) s
      (n := delay D n) (Nat.le_refl _) t
    rw [sameRun,sameRun] at e
    simpa only [e] using late j le
  intro h s
  refine ⟨delay D n,?_⟩
  intro k le
  rw [← Nat.sub_add_cancel le,Autonomy.append]
  exact h _

variable [DecidableEq S]

def accepts := (frames D n).all fun s =>
  let z := Autonomy.run (control p) (delay D n) s
  decide (D.act (p (key z)) z.1 = D.T z.1)

theorem acceptsIff : accepts D n p = true ↔ Settles D n p := by
  rw [accepts,List.all_eq_true,settledIff]
  dsimp only [Fits]
  exact ⟨fun h s => of_decide_eq_true (h s (cover _ _ _)),fun h s _ => decide_eq_true (h s)⟩

#print axioms acceptsIff
end OperationalNetwork.Actica.Policy
