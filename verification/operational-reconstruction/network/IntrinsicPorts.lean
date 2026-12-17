import ActionLocality
set_option autoImplicit false

/-! Recover ports before naming them. The only primitive input is a
family of endomorphisms, with duplicate functions identified. A port
is a mutual-overwrite class. Values at different ports need not have
the same cardinality. -/
namespace OperationalNetwork.IntrinsicPorts
variable {W X : Type} {p : W → X → X} {a b c : W}

def Same (p : W → X → X) (a b : W) :=
  (∀ x, p a (p b x) = p a x) ∧ ∀ x, p b (p a x) = p b x

def Commute (p : W → X → X) (a b : W) := ∀ x, p a (p b x) = p b (p a x)

def run (p : W → X → X) : List W → X → X
  | [],x => x
  | a::w,x => run p w (p a x)

structure Writes (p : W → X → X) : Prop where
  idem : ∀ a x, p a (p a x) = p a x
  pairs : ∀ a b, Same p a b ∨ Commute p a b
  distinct : ∀ a b, (∀ x, p a x = p b x) → a = b
  connects : ∀ x y, ∃ w, run p w x = y

theorem Same.flip (ab : Same p a b) : Same p b a := ⟨ab.2,ab.1⟩

theorem Same.join (ab : Same p a b) (bc : Same p b c) : Same p a c := by
  constructor
  · intro x
    rw [← ab.1 (p c x),bc.1,ab.1]
  intro x
  rw [← bc.2 (p a x),ab.2,bc.2]

theorem Writes.self (h : Writes p) (a : W) : Same p a a := ⟨h.idem a,h.idem a⟩

def ports (h : Writes p) : Setoid W where
  r := Same p
  iseqv := ⟨h.self,Same.flip,Same.join⟩

theorem Writes.detect [DecidableEq W] (h : Writes p) : Same p a b ↔ a = b ∨ ¬Commute p a b := by
  constructor
  · intro ab
    -- Distinguish the two cases by the pair test on the finite
    -- command labels rather than deciding equality of functions.
    by_cases eq : a = b
    · exact .inl eq
    exact .inr (fun co => eq (h.distinct a b (fun x =>
      (ab.1 x).symm.trans ((co x).trans (ab.2 x)))))
  rintro (rfl|no)
  · exact h.self _
  exact (h.pairs _ _).resolve_right no

theorem Writes.unique (h : Writes p) (ab : Same p a b) {x : X}
    (eq : p a x = p b x) : a = b := by
  apply h.distinct
  intro y
  obtain ⟨w,rfl⟩ := h.connects x y
  induction w generalizing x with
  | nil => exact eq
  | cons d w ih =>
    apply ih
    rcases h.pairs a d with ad|ad
    · rw [ad.1,(ab.flip.join ad).1,eq]
    rcases h.pairs b d with bd|bd
    · rw [(ab.join bd).1,bd.1,eq]
    rw [ad,bd,eq]

/-- A sensor for each raw command: is its application silent? -/
def fixed (p : W → X → X) (x : X) (a : W) := p a x = x

def Selection (p : W → X → X) (S : W → Prop) :=
  (∀ a, ∃ b, Same p a b ∧ S b) ∧
  ∀ a b, Same p a b → S a → S b → a = b

theorem Writes.select (h : Writes p) (x : X) : Selection p (fixed p x) := by
  refine ⟨fun a => ?_,fun _ _ ab e f => h.unique ab (e.trans f.symm)⟩
  have keep (w : List W) (z : X) (old : ∃ b, Same p a b ∧ fixed p z b) :
      ∃ b, Same p a b ∧ fixed p (run p w z) b := by
    induction w generalizing z with
    | nil => exact old
    | cons d w ih =>
      apply ih
      obtain ⟨b,ab,stay⟩ := old
      rcases h.pairs b d with bd|bd
      · exact ⟨d,ab.join bd,h.idem _ _⟩
      exact ⟨b,ab,(bd z).trans (congrArg (p d) stay)⟩
  obtain ⟨w,e⟩ := h.connects (p a x) x
  exact e ▸ keep w (p a x) ⟨a,h.self _,h.idem _ _⟩

theorem Writes.update [DecidableEq W] (h : Writes p) (x : X) (a b : W) :
    fixed p (p a x) b ↔ b = a ∨ (¬Same p b a ∧ fixed p x b) := by
  constructor
  · intro e
    rcases h.pairs b a with ba|co
    · exact .inl (h.unique ba (e.trans (h.idem a x).symm))
    obtain ⟨d,bd,dx⟩ := (h.select x).1 b
    rcases h.pairs d a with da|comm
    · exact .inl (h.unique (bd.join da) (e.trans (h.idem a x).symm))
    have live : fixed p (p a x) d := (comm x).trans (congrArg (p a) dx)
    have eq := (h.select (p a x)).2 b d bd e live
    have fx : fixed p x b := eq.symm ▸ dx
    by_cases same : b = a
    · exact .inl same
    exact .inr ⟨fun ba => same (h.unique ba (e.trans (h.idem a x).symm)),fx⟩
  rintro (rfl|⟨ne,fx⟩)
  · exact h.idem _ _
  exact ((h.pairs b a).resolve_left ne x).trans (congrArg (p a) fx)

private theorem forget (h : Writes p) (l : List W) (hit : ∃ b ∈ l, Same p a b)
    (x : X) : run p l (p a x) = run p l x := by
  induction l generalizing x with
  | nil => obtain ⟨_,e,_⟩ := hit; cases e
  | cons b l ih =>
    simp only [run]
    rcases h.pairs b a with ba|co
    · rw [ba.1]
    obtain ⟨c,mem,ac⟩ := hit
    rcases List.mem_cons.mp mem with rfl|tail
    · rw [ac.2]
    rw [co]
    exact ih ⟨_,tail,ac⟩ _

variable {nodes : List W} {S : W → Prop}

private theorem collect (ok : Selection p S) (w : List W) :
    ∃ l : List W, (∀ b ∈ l, S b) ∧ (∀ a ∈ w, ∃ b ∈ l, Same p a b) := by
  induction w with
  | nil => exact ⟨[],by simp⟩
  | cons a w ih =>
    obtain ⟨l,m,covers⟩ := ih
    obtain ⟨b,ab,sb⟩ := ok.1 a
    refine ⟨b::l,?_,?_⟩
    · intro v e
      rcases List.mem_cons.mp e with rfl|tail
      · exact sb
      exact m _ tail
    intro i e
    rcases List.mem_cons.mp e with rfl|tail
    · exact ⟨b,.head _,ab⟩
    obtain ⟨v,mem,iv⟩ := covers i tail
    exact ⟨v,.tail _ mem,iv⟩

theorem Writes.product (h : Writes p) (full : ∀ a, a ∈ nodes) (seed : X) (ok : Selection p S) :
    ∃ x, (∀ b, fixed p x b ↔ S b) ∧ ∀ y, (∀ b, fixed p y b ↔ S b) → y = x := by
  obtain ⟨l,support,covers⟩ := collect ok nodes
  have chosen (b : W) (sb : S b) (w : List W) (mem : b ∈ w)
      (inS : ∀ a ∈ w, S a) (x : X) : fixed p (run p w x) b := by
    induction w generalizing x with
    | nil => cases mem
    | cons a w ih =>
      simp only [run]
      have tail := fun a e => inS a (.tail _ e)
      rcases List.mem_cons.mp mem with rfl|later
      · have keep (t : List W) (st : ∀ i ∈ t, S i) (z : X) (e : fixed p z b) :
            fixed p (run p t z) b := by
          induction t generalizing z with
          | nil => exact e
          | cons d t next =>
            apply next (fun i j => st i (.tail _ j))
            rcases h.pairs b d with bd|bc
            · rw [ok.2 _ _ bd sb (st d (.head _))]
              exact h.idem _ _
            exact (bc z).trans (congrArg (p d) e)
        exact keep w tail _ (h.idem _ _)
      exact ih later tail _
  let x := run p l seed
  have matchS : ∀ b, fixed p x b ↔ S b := by
    intro b
    obtain ⟨d,mem,bd⟩ := covers b (full b)
    have sd := support d mem
    have fixedD := chosen d sd l mem support seed
    constructor
    · intro fb
      have eq := (h.select x).2 _ _ bd fb fixedD
      exact eq.symm ▸ sd
    intro sb
    exact (ok.2 _ _ bd sb sd).symm ▸ fixedD
  refine ⟨x,matchS,?_⟩
  intro y agree
  have idle (w : List W) (st : ∀ b ∈ w, S b) : run p w y = y := by
    induction w with
    | nil => rfl
    | cons b w ih =>
      rw [run,(show p b y = y from (agree b).mpr (st b (.head _)))]
      exact ih (fun i e => st i (.tail _ e))
  obtain ⟨w,e⟩ := h.connects seed y
  have absorb (t : List W) (z : X) : run p l (run p t z) = run p l z := by
    induction t generalizing z with
    | nil => rfl
    | cons i t ih =>
      rw [run,ih,forget h l (covers i (full i))]
  exact (idle l support).symm.trans ((congrArg (run p l) e.symm).trans (absorb _ _))

#print axioms Writes.product
#print axioms Writes.update
end OperationalNetwork.IntrinsicPorts
