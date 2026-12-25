import MathFoundations.Autogeny.ActionReflection
set_option autoImplicit false

/-! A source is encoded before the surviving region and the future
experiment are known. The surviving side is identifiable. No constraint
on the physical alphabet or on the cost of reading a code is assumed. -/
namespace UHM.MotiveFork
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection

variable {X Y A B I J V W C D : Type}

def profile (S : System X A I V) (x : X) (i : I) (w : List A) := S.read i (run S w x)

theorem profileEq (S : System X A I V) (x y : X) :
    profile S x = profile S y ↔ Equivalent S x y := by
  rw [equivalent_iff_all_words]
  exact ⟨fun e i w => congrFun (congrFun e i) w,fun h => funext fun i => funext (h i)⟩

def Separates (S : System X A I V) (code : X → C) :=
  ∀ x y, code x = code y → Equivalent S x y

/-- The image as a quotient of inputs. Eliminating into data requires
agreement on equal codes, without choosing a preimage or filling unused codes. -/
private def fibers (code : X → C) : Setoid X where
  r x y := code x = code y
  iseqv := ⟨fun _ => rfl,Eq.symm,Eq.trans⟩

abbrev Image (code : X → C) := Quotient (fibers code)
def point (code : X → C) (x : X) : Image code := Quotient.mk _ x

theorem pointEq (code : X → C) (x y : X) :
    point code x = point code y ↔ code x = code y :=
  ⟨fun h => Quotient.exact h,fun h => Quotient.sound h⟩

/-- The decoder gets a single surviving code and the experiment.
It can use a simulator, and the surviving region need never move. -/
def Fork (S : System X A I V) (l : X → C) (r : X → D) :=
  ∃ read : Image l ⊕ Image r → I → List A → V, ∀ x,
    read (.inl (point l x)) = profile S x ∧ read (.inr (point r x)) = profile S x

theorem forkIff (S : System X A I V) (l : X → C) (r : X → D) :
    Fork S l r ↔ Separates S l ∧ Separates S r := by
  constructor
  · rintro ⟨read,h⟩
    constructor
    · intro x y e
      apply (profileEq S x y).mp
      rw [← (h x).1,← (h y).1,(pointEq l x y).mpr e]
    intro x y e
    apply (profileEq S x y).mp
    rw [← (h x).2,← (h y).2,(pointEq r x y).mpr e]
  rintro ⟨left,right⟩
  let decode {E : Type} (f : X → E) (ok : Separates S f) : Image f → I → List A → V :=
    Quotient.lift (profile S) fun x y e => (profileEq S x y).mpr (ok x y e)
  exact ⟨Sum.elim (decode l left) (decode r right),fun _ => ⟨rfl,rfl⟩⟩

/-- A total decoder on the original alphabets implies the image
criterion. The converse makes no promise outside the image. -/
theorem raw (S : System X A I V) (l : X → C) (r : X → D)
    (read : C ⊕ D → I → List A → V)
    (ok : ∀ x i w, read (.inl (l x)) i w = profile S x i w ∧
      read (.inr (r x)) i w = profile S x i w) :
    Separates S l ∧ Separates S r := by
  constructor
  · intro x y e
    apply (equivalent_iff_all_words S x y).mpr
    intro i w
    exact (ok x i w).1.symm.trans (e.symm ▸ (ok y i w).1 : read (.inl (l x)) i w = _)
  intro x y e
  apply (equivalent_iff_all_words S x y).mpr
  intro i w
  exact (ok x i w).2.symm.trans (e.symm ▸ (ok y i w).2 : read (.inr (r x)) i w = _)

/-- Restrict access to the survivor's entire local behavior. This still
allows arbitrary off-line processing, including a different action alphabet. -/
def observed (T : System Y B J W) (f : X → Y) (x : X) := profile T (f x)

theorem behavior (S : System X A I V) (T : System Y B J W) (f : X → Y) :
    Separates S (observed T f) ↔
      ∀ x y, Equivalent T (f x) (f y) → Equivalent S x y := by
  unfold Separates observed
  simp only [profileEq]

theorem fromBehavior (S : System X A I V) (T : System Y B J W) (f : X → Y)
    (h : Separates S (observed T f)) : Separates S f :=
  fun x y e => h x y (congrArg (profile T) e)

section Running
variable (S : System X A I V) (T : System Y A J W) (x : X) (y : Y)

/-- Both systems actually run the same actions. The identification
uses all histories and intertwines the two reachable dynamics. -/
def Organization :=
  ∃ F : Reach S x → Reach T y, ∃ G : Reach T y → Reach S x,
    Function.LeftInverse G F ∧ Function.LeftInverse F G ∧
    (∀ p, F (atWord S x p) = atWord T y p) ∧
    (∀ a u, F (push S x a u) = push T y a (F u)) ∧
    (∀ a v, G (push T y a v) = push S x a (G v))

theorem reachableIff : Organization S T x y ↔ ∀ p q,
    Equivalent S (run S p x) (run S q x) ↔ Equivalent T (run T p y) (run T q y) := by
  constructor
  · rintro ⟨F,G,back,_,hist,_⟩ p q
    have undo (w : List A) : G (atWord T y w) = atWord S x w := by
      rw [← hist,back]
    constructor
    · intro e
      have k : atWord S x p = atWord S x q := Quotient.sound e
      have out := congrArg F k
      rw [hist,hist] at out
      exact Quotient.exact out
    intro e
    have k : atWord T y p = atWord T y q := Quotient.sound e
    have out := congrArg G k
    rw [undo,undo] at out
    exact Quotient.exact out
  intro h
  let F : Reach S x → Reach T y :=
    Quotient.lift (atWord T y) fun p q e => Quotient.sound ((h p q).mp e)
  let G : Reach T y → Reach S x :=
    Quotient.lift (atWord S x) fun p q e => Quotient.sound ((h p q).mpr e)
  exact ⟨F,G,fun u => Quotient.inductionOn u fun _ => rfl,
    fun v => Quotient.inductionOn v fun _ => rfl,fun _ => rfl,
    fun _ u => Quotient.inductionOn u fun _ => rfl,
    fun _ v => Quotient.inductionOn v fun _ => rfl⟩

/-- A current readout cannot inspect the action history. If the local
actions implement the source observations, the sole remaining obstruction
to an isomorphism is extra predictive distinctions on reachable histories. -/
theorem online (read : (J → W) → I → V)
    (ok : ∀ p i, read (fun j => T.read j (run T p y)) i = S.read i (run S p x)) :
    Organization S T x y ↔ ∀ p q,
      Equivalent S (run S p x) (run S q x) → Equivalent T (run T p y) (run T q y) := by
  rw [reachableIff]
  refine ⟨fun h p q => (h p q).mp,fun h p q => ⟨h p q,?_⟩⟩
  intro e
  rw [equivalent_iff_all_words] at e ⊢
  intro i w
  have same : (fun j => T.read j (run T (p++w) y)) =
      (fun j => T.read j (run T (q++w) y)) := by
    rw [append,append]
    exact funext fun j => e j w
  rw [← append,← append,← ok,← ok,same]

/-- An alternative sufficient condition uses an arbitrary off-line
decoder plus an explicit test of each local transition. -/
theorem organization (f : X → Y) (recover : Separates S (observed T f))
    (minimal : ∀ u v, Equivalent S u v → Equivalent T (f u) (f v))
    (move : ∀ a u, Equivalent T (f (S.step a u)) (T.step a (f u))) :
    Organization S T x (f x) := by
  have follows (w : List A) (u : X) : Equivalent T (f (run S w u)) (run T w (f u)) := by
    induction w generalizing u with
    | nil => exact equivalent_refl T _
    | cons a w ih =>
      apply equivalent_trans T (ih (S.step a u))
      apply (equivalent_iff_all_words T _ _).mpr
      intro j v
      rw [run,← append,← append]
      exact (equivalent_iff_all_words T _ _).mp (move a u) j _
  apply (reachableIff S T x (f x)).mpr
  intro p q
  constructor
  · intro e
    exact equivalent_trans T (equivalent_symm T (follows p x))
      (equivalent_trans T (minimal _ _ e) (follows q x))
  intro e
  exact (behavior S T f).mp recover _ _ (equivalent_trans T (follows p x)
    (equivalent_trans T e (equivalent_symm T (follows q x))))

end Running

def toggle : System Bool Unit Unit Bool := ⟨fun _ x => !x,fun _ x => x⟩
def silent : System Bool Unit Unit Bool := ⟨fun _ x => !x,fun _ _ => false⟩
def frozen : System Bool Unit Unit Bool := ⟨fun _ x => x,fun _ x => x⟩

/-- Both regions store the bit. A blind probe loses it on every word. -/
theorem concealed :
    Fork toggle id id ∧ ¬ Separates toggle (observed silent id) := by
  have enough : Separates toggle id := by
    intro x y e
    exact (show x = y from e) ▸ equivalent_refl toggle x
  refine ⟨(forkIff _ _ _).mpr ⟨enough,enough⟩,?_⟩
  intro bad
  exact Bool.false_ne_true (bad false true rfl _ (.seed ()))

/-- Either frozen bit suffices for simulation, with exactly the same
distinctions as the source. The first real action already fails. -/
theorem stopped :
    Fork toggle (observed frozen id) (observed frozen id) ∧
    (∀ x y, Equivalent toggle x y ↔ Equivalent frozen x y) ∧
    ¬ Organization toggle frozen false false := by
  have same (x y : Bool) : Equivalent toggle x y ↔ Equivalent frozen x y := by
    constructor
    · intro h
      have e : x = y := h _ (.seed ())
      subst y
      exact equivalent_refl frozen _
    intro h
    have e : x = y := h _ (.seed ())
    subst y
    exact equivalent_refl toggle _
  have enough := (behavior toggle frozen id).mpr fun x y => (same x y).mpr
  refine ⟨(forkIff _ _ _).mpr ⟨enough,enough⟩,same,?_⟩
  intro h
  have e := ((reachableIff _ _ _ _).mp h [] [()]).mpr (equivalent_refl frozen false)
  exact Bool.false_ne_true (e _ (.seed ()))

def shift : System (Bool × Bool) Bool Unit Bool :=
  ⟨fun b x => (x.2,b),fun _ x => x.1⟩

def mask (x : Bool × Bool) := (x.1,x.1 ^^ x.2)

/-- Every register state is reachable. Together the first bit and
parity decode the entire future. The first bit alone answers the
current probe but misses a later one, parity even misses the current one. -/
theorem joint :
    (∀ x : Bool × Bool, run shift [x.1,x.2] (false,false) = x) ∧
    (∀ x, profile shift (mask (mask x)) = profile shift x) ∧
    ¬ Separates shift (fun x => (mask x).1) ∧
    ¬ Separates shift (fun x => (mask x).2) := by
  refine ⟨fun _ => rfl,?_,?_,?_⟩
  · rintro ⟨_|_,_|_⟩ <;> rfl
  · intro h
    have e := h (false,false) (false,true) rfl
    exact Bool.false_ne_true (e _ (closure_word shift () [false]))
  intro h
  exact Bool.false_ne_true (h (false,false) (true,true) rfl _ (.seed ()))

end UHM.MotiveFork
