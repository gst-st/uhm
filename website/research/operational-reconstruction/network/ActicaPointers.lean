import ActicaSustain
set_option autoImplicit false

/-! The finite controller consists of suffixes and subtrees indexed by
possible sensor outputs. Enumerate the wiring without observing the
true subject or choosing an initial address. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Engine
variable {A B : Type} [DecidableEq B] (D : Circuit A B)

def readings := (D.G.names.map D.read).eraseDups

theorem reads (x : A) : D.read x ∈ readings D := by
  exact List.mem_eraseDups.mpr (List.mem_map.mpr ⟨x,D.G.full _,rfl⟩)

def nodes : Program A B → List (Program A B)
  | .done f => [.done f]
  | .query c k => .query c k :: (readings D).flatMap fun b => nodes (k b)

theorem entry (p : Program A B) : p ∈ nodes D p := by
  cases p <;> exact List.mem_cons_self

theorem descendants (p : Program A B) {c : B → Option A} {k : B → Program A B}
    (h : .query c k ∈ nodes D p) {b : B} (r : b ∈ readings D) : k b ∈ nodes D p := by
  induction p with
  | done => simp [nodes] at h
  | query a t ih =>
    rw [nodes,List.mem_cons] at h
    apply List.mem_cons_of_mem
    rcases h with e | l
    · cases e
      exact List.mem_flatMap.mpr ⟨b,r,entry _ _⟩
    obtain ⟨z,m,i⟩ := List.mem_flatMap.mp l
    exact List.mem_flatMap.mpr ⟨z,m,ih z i⟩

theorem bounded {n : Nat} (p : Program A B) (h : Within n p) {q : Program A B}
    (atQ : q ∈ nodes D p) : Within n q := by
  induction p generalizing n with
  | done f =>
    rw [nodes,List.mem_singleton] at atQ
    rwa [atQ]
  | query c k ih =>
    rw [nodes,List.mem_cons] at atQ
    rcases atQ with e | l
    · rwa [e]
    cases n with
    | zero => contradiction
    | succ n =>
      obtain ⟨z,_,a⟩ := List.mem_flatMap.mp l
      have mono (q : Program A B) (m : Nat) (u : Within m q) : Within (m+1) q := by
        induction q generalizing m with
        | done => trivial
        | query c k kIH =>
          cases m with
          | zero => contradiction
          | succ m => exact fun a => kIH a _ (u a)
      exact mono _ _ (ih z (h z) a)

def suffixes (w : Word A) := (List.range (w.length+1)).map (fun j => w.drop j)

theorem listed {v w : Word A} : v ∈ suffixes w ↔ v <:+ w := by
  constructor
  · intro h
    obtain ⟨j,_,rfl⟩ := List.mem_map.mp h
    exact List.drop_suffix _ _
  intro h
  exact List.mem_map.mpr ⟨_,List.mem_range.mpr
    (Nat.lt_succ_of_le (Nat.sub_le _ _)), (List.suffix_iff_eq_drop.mp h).symm⟩

def pointers : List (Phase A B) :=
  (suffixes D.wipe).map Phase.clean ++ (nodes D D.plan).map Phase.ask ++
    (nodes D D.plan).map Phase.inspect

def Legal : Phase A B → Prop
  | .clean w => w <:+ D.wipe
  | .ask p | .inspect p => p ∈ nodes D D.plan

theorem census (i : Phase A B) : i ∈ pointers D ↔ Legal D i := by
  cases i <;> simp [pointers,Legal,listed]

theorem closed {i : Phase A B} (h : Legal D i) (x : A) :
    Legal D (issue D i (D.read x)).1 := by
  cases i with
  | clean w =>
    cases w with
    | nil => exact entry _ _
    | cons a w =>
      obtain ⟨v,e⟩ := h
      exact ⟨v ++ [a],by rw [List.append_assoc]; exact e⟩
  | ask p =>
    cases p with
    | done => exact entry _ _
    | query => exact descendants D _ h (reads _ _)
  | inspect p =>
    cases p with
    | done => exact List.suffix_refl _
    | query => exact descendants D _ h (reads _ _)

theorem sized {n : Nat} (ok : Correct D n) {i : Phase A B} (h : Legal D i) : Sized D n i := by
  cases i with
  | clean => exact List.IsSuffix.length_le h
  | ask | inspect => exact bounded D _ ok.budget h

theorem intrinsic {n : Nat} (ok : Correct D n) (s : Cell A B) (h : s.phase ∈ pointers D) :
    ∃ k t x, 0 < k ∧ k ≤ limit D n ∧ k < t ∧ t ≤ k + limit D n ∧
      (Autonomy.run (tick D) k s).subject = x ∧
      ∀ l, t ≤ l → Steady D n (Autonomy.run (tick D) l s) x :=
  selfStart D ok s (sized D ok ((census D _).mp h))

#print axioms census
#print axioms closed
#print axioms intrinsic
end OperationalNetwork.Actica.SingleRun.Inquiry.Engine
