import ActicaArrowAssembly
import ActicaCorrelationAge
set_option autoImplicit false

/-! No run counter. A received sign must be justified by a finite chain
of actual local deliveries from a measured sign. Retention is explicit.
Fairness is needed for availability, never for correctness. -/
namespace UHM.ArrowRelay
open ArrowAssembly ArrowTransport

variable {V X : Type} (E : V → V → Bool → Prop) (P : V → Bool → Prop)

def Hop (i j : V) (s : Bool) := E i j s ∨ E j i s

/-- One contact adds just its conclusion. Opposite conclusions are
retained as witnesses of inconsistency, never overwritten. -/
inductive Run : (V → Bool → Prop) → Prop
  | initial : Run P
  | send {A : V → Bool → Prop} {i j : V} {s b : Bool} :
      Run A → A i b → Hop E i j s →
      Run (fun v a => A v a ∨ (v = j ∧ a = (b ^^ s)))

def From (j : V) (a : Bool) :=
  ∃ i b s, P i b ∧ Walk E i j s ∧ a = (b ^^ s)

variable {E P} {A : V → Bool → Prop} {i j : V} {s b : Bool}

theorem Hop.walk (h : Hop E i j s) : Walk E i j s := by
  rcases h with h|h
  · exact .edge h
  exact .reverse (.edge h)

theorem sound (r : Run E P A) (h : A i b) : From E P i b := by
  induction r generalizing i b with
  | initial => exact ⟨i,b,false,h,.nil,(Bool.xor_false _).symm⟩
  | @send A u v s a _ ha e ih =>
    rcases h with h | ⟨rfl,rfl⟩
    · exact ih h
    obtain ⟨z,c,t,p,w,eq⟩ := ih ha
    exact ⟨z,c,t ^^ s,p,.append w e.walk,by rw [eq,Bool.xor_assoc]⟩

def Sub (A B : V → Bool → Prop) := ∀ i b, A i b → B i b

theorem extend (r : Run E P A) (h : A i b) (w : Walk E i j s) :
    ∃ B, Run E P B ∧ Sub A B ∧ B j (b ^^ s) := by
  have both : ∀ {i j s}, Walk E i j s →
      ∀ {A : V → Bool → Prop} {b : Bool}, Run E P A →
      (A i b → ∃ B, Run E P B ∧ Sub A B ∧ B j (b ^^ s)) ∧
      (A j b → ∃ B, Run E P B ∧ Sub A B ∧ B i (b ^^ s)) := by
    intro x y t path
    induction path with
    | nil =>
      intro C a rc
      rw [Bool.xor_false]
      constructor <;> exact fun k => ⟨C,rc,fun _ _ g => g,k⟩
    | edge e =>
      intro C a rc
      exact ⟨fun k => ⟨_,.send rc k (.inl e),fun _ _ g => .inl g,.inr ⟨rfl,rfl⟩⟩,
        fun k => ⟨_,.send rc k (.inr e),fun _ _ g => .inl g,.inr ⟨rfl,rfl⟩⟩⟩
    | reverse _ ih =>
      intro C a rc
      exact ⟨(ih rc).2,(ih rc).1⟩
    | @append x y z u v _ _ left right =>
      intro C a rc
      constructor
      · intro k
        obtain ⟨B,rb,sub1,bh⟩ := (left (b := a) rc).1 k
        obtain ⟨D,rd,sub2,dh⟩ := (right (b := a ^^ u) rb).1 bh
        exact ⟨D,rd,fun i b m => sub2 i b (sub1 i b m),by rw [← Bool.xor_assoc]; exact dh⟩
      intro k
      obtain ⟨B,rb,sub1,bh⟩ := (right (b := a) rc).2 k
      obtain ⟨D,rd,sub2,dh⟩ := (left (b := a ^^ v) rb).2 bh
      exact ⟨D,rd,fun i b m => sub2 i b (sub1 i b m),by
        rw [Bool.xor_comm u v,← Bool.xor_assoc]; exact dh⟩
  exact (both w r).1 h

theorem reachable : From E P j b ↔ ∃ A, Run E P A ∧ A j b := by
  constructor
  · rintro ⟨u,a,s,h,w,rfl⟩
    obtain ⟨B,r,_,m⟩ := extend Run.initial h w
    exact ⟨B,r,m⟩
  rintro ⟨A,r,m⟩
  exact sound r m

/-- A saturated run contains every possible conclusion. -/
def Closed (E : V → V → Bool → Prop) (A : V → Bool → Prop) :=
  ∀ i j s b, Hop E i j s → A i b → A j (b ^^ s)

theorem retained (r : Run E P A) : Sub P A := by
  induction r with
  | initial => exact fun _ _ h => h
  | send _ _ _ ih => exact fun i b h => .inl (ih i b h)

theorem saturated (r : Run E P A) (c : Closed E A) : A j b ↔ From E P j b := by
  refine ⟨sound r,?_⟩
  intro h
  obtain ⟨B,run,m⟩ := reachable.mp h
  have sub : Sub B A := by
    clear m
    induction run with
    | initial => exact retained r
    | send _ old e ih =>
      rintro v d (u | ⟨rfl,rfl⟩)
      · exact ih _ _ u
      exact c _ _ _ _ e (ih _ _ old)
  exact sub _ _ m

/-- A family of finite cuts, with no total ordering or shared step
index. Delivery means that a message can actually be read at some cut. -/
structure Fair (E : V → V → Bool → Prop) (P : V → Bool → Prop)
    {C : Type} (atCut : C → V → Bool → Prop) : Prop where
  start : ∃ c, Sub P (atCut c)
  legal : ∀ c, Run E P (atCut c)
  join : ∀ c d, ∃ e, Sub (atCut c) (atCut e) ∧ Sub (atCut d) (atCut e)
  deliver : ∀ c u v t a, Hop E u v t → atCut c u a → ∃ d, atCut d v (a ^^ t)

variable {C : Type} {atCut : C → V → Bool → Prop}

theorem arrives (f : Fair E P atCut) : From E P i b ↔ ∃ c, atCut c i b := by
  constructor
  · intro h
    obtain ⟨B,r,m⟩ := reachable.mp h
    have sub : ∃ c, Sub B (atCut c) := by
      clear m
      induction r with
      | initial => exact f.start
      | send _ old e ih =>
        obtain ⟨c,g⟩ := ih
        obtain ⟨d,y⟩ := f.deliver c _ _ _ _ e (g _ _ old)
        obtain ⟨z,l,u⟩ := f.join c d
        refine ⟨z,?_⟩
        rintro v t (k|⟨rfl,rfl⟩)
        · exact l _ _ (g _ _ k)
        exact u _ _ y
    obtain ⟨c,g⟩ := sub
    exact ⟨c,g _ _ m⟩
  rintro ⟨c,h⟩
  exact sound (f.legal c) h

variable {R : V → X → X → Prop} {p q : V → Bool}

def Accepts (P : V → Bool → Prop) (p : V → Bool) := ∀ i b, P i b → p i = b

theorem correct (ok : Valid R p) (pins : Accepts P p) (h : From (overlap R) P i b) :
    p i = b := by
  obtain ⟨u,a,t,hu,w,rfl⟩ := h
  rw [← pins u a hu,← (relative R ok).walk w,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]

theorem delivered (f : Fair (overlap R) P atCut) (ok : Valid R p) (pins : Accepts P p)
    (root : V) (origin : P root (p root)) (paths : Reached R root) (vs : List V) :
    ∃ c, ∀ i ∈ vs, ∀ b, atCut c i b ↔ p i = b := by
  have haveAll : ∃ c, ∀ i ∈ vs, atCut c i (p i) := by
    induction vs with
    | nil =>
      obtain ⟨c,_⟩ := f.start
      exact ⟨c,by simp⟩
    | cons v vs ih =>
      obtain ⟨d,prior⟩ := ih
      obtain ⟨s,w⟩ := paths v
      have eq := (relative R ok).walk w
      have src : From (overlap R) P v (p v) :=
        ⟨root,p root,s,origin,w,by rw [← eq,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]⟩
      obtain ⟨e,k⟩ := (arrives f).mp src
      obtain ⟨c,l,r⟩ := f.join d e
      refine ⟨c,?_⟩
      intro i h
      rcases List.mem_cons.mp h with h|h
      · subst i; exact r _ _ k
      exact l _ _ (prior i h)
  obtain ⟨c,g⟩ := haveAll
  exact ⟨c,fun i h b => ⟨fun m => correct ok pins (sound (f.legal c) m),
    fun e => e ▸ g i h⟩⟩

/-- When each observed comparison is available as a relay, construct
one finite run by extending along paths, preserving earlier conclusions. -/
theorem assemble (ok : Valid R p) (pins : Accepts P p)
    (root : V) (origin : P root (p root)) (paths : Reached R root) (vs : List V)
    (all : ∀ i, i ∈ vs) :
    ∃ A, Run (overlap R) P A ∧ Closed (overlap R) A ∧ ∀ i b, A i b ↔ p i = b := by
  have gather (l : List V) : ∃ A, Run (overlap R) P A ∧ ∀ i ∈ l, A i (p i) := by
    induction l with
    | nil => exact ⟨P,.initial,by simp⟩
    | cons v l ih =>
      obtain ⟨B,r,done⟩ := ih
      obtain ⟨s,w⟩ := paths v
      obtain ⟨A,a,sub,h⟩ := extend r (retained r _ _ origin) w
      rw [← (relative R ok).walk w,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor] at h
      refine ⟨A,a,?_⟩
      intro i hi
      rcases List.mem_cons.mp hi with e|m
      · subst i; exact h
      exact sub _ _ (done _ m)
  obtain ⟨A,r,g⟩ := gather vs
  have exactA (i b) : A i b ↔ p i = b :=
    ⟨fun m => correct ok pins (sound r m), fun e => e ▸ g i (all i)⟩
  refine ⟨A,r,?_,exactA⟩
  intro i j s b step old
  exact (exactA _ _).mpr (correct ok pins (sound (.send r old step) (.inr ⟨rfl,rfl⟩)))

end UHM.ArrowRelay
