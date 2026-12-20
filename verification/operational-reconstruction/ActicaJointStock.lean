import ActicaWorkPort
set_option autoImplicit false

/-! Two return circuits with empty outlets at the tick boundaries.
Only the four specified contacts cross the boundary between rows. -/
namespace UHM.Work.JointStock
open OperationalNetwork.Inquiry CarrierLoop
open ReturnPort Powered

abbrev Pair := Row × Row
def charge (p : Pair) := mass p.1 + mass p.2
def output (x : Row) := Port.take (x,false)
def divert (x : Row) := (drain (x,false)).1

/-- Omitting the two outlets from the state does not reset them. -/
theorem outlets (x : Row) :
    cycle (x,false) = (turn x,false) ∧ drain (x,false) = (divert x,false) := by
  refine ⟨reduce _,Prod.ext rfl ?_⟩
  rcases x with ⟨a,b,c,d,e⟩
  cases a <;> cases c <;> cases e <;> rfl

private theorem size (x : Row) : mass x ≤ 5 := by
  rcases x with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

private theorem debit (x : Row) :
    output x + mass (divert x) = mass x ∧
    (0 < output x → 0 < mass (divert x) ∧ mass x < 5) := by
  have pay : stock (drain (x,false)) + output x = stock (x,false) := by
    have cut : stock (drain (x,false)) = mass (contact (x,false)).1 := by
      unfold drain stock
      rw [balance]
      exact loan ((contact (x,false)).1,false)
    rw [cut]
    exact loan (x,false)
  rw [(outlets x).2] at pay
  change mass (divert x) + output x = mass x at pay
  refine ⟨(Nat.add_comm _ _).trans pay,?_⟩
  have gaps : 0 < output x → output x < mass x ∧ mass x < 5 := by
    clear pay
    rcases x with ⟨a,b,c,d,e⟩
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide
  intro got
  exact ⟨by have := (gaps got).1; omega,(gaps got).2⟩

/-- The same four-wire involution on (A.a,A.c,A.e,B.a). -/
def bridge (p : Pair) : Pair :=
  let ((a,b,c,d,e),f,g,h,i,j) := p
  let q := Product.step (a,c,e,f)
  ((q.1,b,q.2.1,d,q.2.2.1),q.2.2.2,g,h,i,j)

/-- The second placement uses B.c instead of B.a. -/
def shifted (p : Pair) : Pair :=
  let ((a,b,c,d,e),f,g,h,i,j) := p
  let q := Product.step (a,c,e,h)
  ((q.1,b,q.2.1,d,q.2.2.1),f,g,q.2.2.2,i,j)

/-- The two-against-two placement on (A.a,A.b,B.b,B.d). -/
def share (p : Pair) : Pair :=
  let ((a,b,c,d,e),f,g,h,i,j) := p
  let q := Product.step (a,b,g,i)
  ((q.1,q.2.1,c,d,e),f,q.2.2.1,h,q.2.2.2,j)

def mirror (p : Pair) := (share p.swap).swap

theorem reversible (p : Pair) :
    bridge (bridge p) = p ∧ shifted (shifted p) = p ∧
    share (share p) = p ∧ mirror (mirror p) = p := by
  have both (r : Pair) : share (share r) = r := by
    rcases r with ⟨⟨a,b,c,d,e⟩,f,g,h,i,j⟩
    exact congrArg (fun q : Product.Four =>
      ((q.1,q.2.1,c,d,e),f,q.2.2.1,h,q.2.2.2,j)) (Product.involutive (a,b,g,i))
  refine ⟨?_,?_,both p,congrArg Prod.swap (both p.swap)⟩
  · rcases p with ⟨⟨a,b,c,d,e⟩,f,g,h,i,j⟩
    exact congrArg (fun q : Product.Four =>
      ((q.1,b,q.2.1,d,q.2.2.1),q.2.2.2,g,h,i,j)) (Product.involutive (a,c,e,f))
  rcases p with ⟨⟨a,b,c,d,e⟩,f,g,h,i,j⟩
  exact congrArg (fun q : Product.Four =>
    ((q.1,b,q.2.1,d,q.2.2.1),f,g,q.2.2.2,i,j)) (Product.involutive (a,c,e,h))

theorem conserved (p : Pair) :
    charge (bridge p) = charge p ∧ charge (shifted p) = charge p ∧
    charge (share p) = charge p ∧ charge (mirror p) = charge p := by
  rcases p with ⟨⟨a,b,c,d,e⟩,f,g,h,i,j⟩
  have h₁ := Product.preserves (a,c,e,f)
  have h₂ := Product.preserves (a,c,e,h)
  have h₃ := Product.preserves (a,b,g,i)
  have h₄ := Product.preserves (f,g,b,d)
  simp only [charge,bridge,shifted,share,mirror,Prod.swap,mass,split,Product.weight] at *
  exact ⟨by omega,by omega,by omega,by omega⟩

def table (p : Pair) : List (Offer Pair) :=
  [⟨(turn p.1,p.2),0,0⟩, ⟨(p.1,turn p.2),0,0⟩,
   ⟨(divert p.1,p.2),output p.1,0⟩, ⟨(p.1,divert p.2),output p.2,0⟩,
   ⟨bridge p,0,0⟩, ⟨shifted p,0,0⟩, ⟨share p,0,0⟩, ⟨mirror p,0,0⟩]

private theorem account {p : Pair} {e : Offer Pair} (h : e ∈ table p) :
    e.supplied = 0 ∧ e.out + charge e.dst = charge p ∧
    (0 < e.out → 0 < charge e.dst ∧ charge p < 10) := by
  obtain ⟨h₁,h₂,h₃,h₄⟩ := conserved p
  simp only [table,List.mem_cons,List.not_mem_nil,or_false] at h
  rcases h with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp only [h₁,h₂,h₃,h₄,Nat.zero_add,Nat.lt_irrefl,false_implies,true_and,and_self]
  all_goals
    simp only [charge,balance,true_and]
  all_goals
    obtain ⟨a,ha⟩ := debit p.1
    obtain ⟨b,hb⟩ := debit p.2
    refine ⟨by omega,?_⟩
    intro pos
    first | have := ha pos | have := hb pos
    have := size p.1
    have := size p.2
    exact ⟨by omega,by omega⟩

def reserve (p : Pair) := if charge p = 10 then 0 else charge p - 1

theorem storage : store table reserve := by
  intro p e h
  obtain ⟨free,paid,limit⟩ := account h
  unfold reserve
  rcases Nat.eq_zero_or_pos e.out with zero|pos
  · rw [zero,Nat.zero_add] at paid
    rw [paid,zero,free]
    exact Nat.le_refl _
  have := limit pos
  split <;> split <;> omega

/-- All histories, including adaptive choices, pay from the original marks. -/
theorem ledger {p q : Pair} {w c n} (route : Route table p q w c n) :
    c = 0 ∧ w + charge q = charge p ∧ w + reserve q ≤ reserve p := by
  induction route with
  | stop => simp
  | @take x y w c n e he _ ih =>
    obtain ⟨free,paid,_⟩ := account he
    have := storage x e he
    exact ⟨by omega,by omega,by omega⟩

def blank : Row := (false,false,false,false,false)
def single : Row := (true,false,false,false,false)
def third : Row := (false,false,true,false,false)
def full : Row := (true,true,true,true,true)

private def phases (x : Row) := [x,turn x,turn (turn x),turn (turn (turn x))]
private abbrev Aligned (x : Row) :=
  output x = 1 ∨ x = blank ∨ x = single ∨ x = third ∨ x = full

private def aligned (x : Row) :=
  output x == 1 || x == blank || x == single || x == third || x == full

/-- One four-phase test on a single row. The two singleton orbits
have representatives at a and c. No joint state search is used. -/
private theorem align (x : Row) : ∃ y ∈ phases x, Aligned y := by
  have test : ∀ a b c d e : Bool, (phases (a,b,c,d,e)).any aligned = true := by
    decide +kernel
  have yes : (phases x).any aligned = true := test x.1 x.2.1 x.2.2.1 x.2.2.2.1 x.2.2.2.2
  obtain ⟨y,hy,h⟩ := List.any_eq_true.mp yes
  exact ⟨y,hy,by simpa [Aligned,aligned,or_assoc] using h⟩

private theorem stays {x y : Row} (h : y ∈ phases x) : mass y = mass x := by
  simp only [phases,List.mem_cons,List.not_mem_nil,or_false] at h
  rcases h with rfl|rfl|rfl|rfl <;> simp only [balance]

private def Can (p : Pair) (k : Nat) := ∃ q n, Route table p q 1 0 n ∧ n ≤ k

private theorem before {p q : Pair} {k} (h : ⟨q,0,0⟩ ∈ table p)
    (next : Can q k) : Can p (k+1) := by
  obtain ⟨r,n,tail,le⟩ := next
  exact ⟨r,n+1,.take h tail,Nat.succ_le_succ le⟩

private theorem waiting (f : Row → Pair)
    (move : ∀ z, ⟨f (turn z),0,0⟩ ∈ table (f z))
    {x y : Row} {k} (phase : y ∈ phases x) (next : Can (f y) k) :
    Can (f x) (k+3) := by
  have more {p : Pair} {m} (h : Can p m) : Can p (m+1) := by
    obtain ⟨q,n,r,le⟩ := h
    exact ⟨q,n,r,Nat.le_succ_of_le le⟩
  simp only [phases,List.mem_cons,List.not_mem_nil,or_false] at phase
  rcases phase with rfl|rfl|rfl|rfl
  · exact more (more (more next))
  · exact more (more (before (move _) next))
  · exact more (before (move _) (before (move _) next))
  exact before (move _) (before (move _) (before (move _) next))

private theorem direct {p : Pair} (pay : output p.1 = 1 ∨ output p.2 = 1) (k : Nat) :
    Can p (k+1) := by
  rcases pay with left|right
  · have h : (⟨(divert p.1,p.2),1,0⟩ : Offer Pair) ∈ table p := by
      rw [← left]
      simp [table]
    exact ⟨_,1,.take h (.stop _),Nat.succ_le_succ (Nat.zero_le _)⟩
  have h : (⟨(p.1,divert p.2),1,0⟩ : Offer Pair) ∈ table p := by
    rw [← right]
    simp [table]
  exact ⟨_,1,.take h (.stop _),Nat.succ_le_succ (Nat.zero_le _)⟩

/-- Two aligned singleton marks coalesce on the left. A saturated row
can instead shed two marks onto empty sites of the other row. -/
private theorem combine {x y : Row} (a : Aligned x) (b : Aligned y)
    (range : 2 ≤ charge (x,y) ∧ charge (x,y) < 10) : Can (x,y) 2 := by
  rcases a with pay|a
  · exact direct (p := (x,y)) (.inl pay) 1
  rcases b with pay|b
  · exact direct (p := (x,y)) (.inr pay) 1
  have hit : output (bridge (x,y)).1 = 1 ∨ output (shifted (x,y)).1 = 1 ∨
      output (share (x,y)).1 = 1 ∨ output (mirror (x,y)).2 = 1 := by
    rcases a with rfl|rfl|rfl|rfl <;> rcases b with rfl|rfl|rfl|rfl <;>
      revert range <;> decide
  rcases hit with h|h|h|h
  · exact before (by simp [table]) (direct (p := bridge (x,y)) (.inl h) 0)
  · exact before (by simp [table]) (direct (p := shifted (x,y)) (.inl h) 0)
  · exact before (by simp [table]) (direct (p := share (x,y)) (.inl h) 0)
  exact before (by simp [table]) (direct (p := mirror (x,y)) (.inr h) 0)

theorem first (p : Pair) (range : 2 ≤ charge p ∧ charge p < 10) :
    ∃ q n, Route table p q 1 0 n ∧ n ≤ 8 := by
  obtain ⟨x,hx,a⟩ := align p.1
  obtain ⟨y,hy,b⟩ := align p.2
  have ok : charge (x,y) = charge p := by
    simp only [charge,stays hx,stays hy]
  have pay := combine a b (ok.symm ▸ range)
  have right := waiting (fun z => (x,z)) (by intro z; simp [table]) hy pay
  exact waiting (fun z => (z,p.2)) (by intro z; simp [table]) hx right

private theorem join {p q r : Pair} {w c n v d m}
    (a : Route table p q w c n) (b : Route table q r v d m) :
    Route table p r (w+v) (c+d) (m+n) := by
  induction a with
  | stop => simpa using b
  | @take x y w c n e he _ ih =>
    rw [Nat.add_assoc,Nat.add_assoc e.supplied]
    exact .take he (ih b)

/-- Re-align after each payment. This gives an upper bound on the time,
without asserting that the schedule is shortest. -/
theorem extract (k : Nat) (p : Pair) (enough : k ≤ reserve p) :
    ∃ q n, Route table p q k 0 n ∧ n ≤ 8*k := by
  induction k generalizing p with
  | zero => exact ⟨p,0,.stop _,Nat.zero_le _⟩
  | succ k ih =>
    have upper : charge p ≤ 10 := Nat.add_le_add (size _) (size _)
    unfold reserve at enough
    split at enough
    · exact (Nat.not_succ_le_zero k enough).elim
    obtain ⟨q,n,pay,time⟩ := first p ⟨by omega,by omega⟩
    have bal := (ledger pay).2.1
    have left : k ≤ reserve q := by unfold reserve; split <;> omega
    obtain ⟨r,m,tail,limit⟩ := ih q left
    refine ⟨r,m+n,?_,by omega⟩
    rw [Nat.add_comm k 1]
    exact join pay tail

theorem optimum (p : Pair) :
    (∃ q n, Route table p q (reserve p) 0 n ∧ n ≤ 8 * reserve p) ∧
    ∀ q w c n, Route table p q w c n → w ≤ reserve p := by
  refine ⟨extract _ p (Nat.le_refl _),?_⟩
  intro q w c n route
  exact Nat.le_trans (Nat.le_add_right _ _) (ledger route).2.2

/-- Neither copy can deliver a mark in isolation. The first contact
moves the two marks to A.c and A.e. The left diversion then pays one. -/
theorem activation :
    Port.capacity (single,false) = 0 ∧
    bridge (single,single) = ((false,false,true,false,true),blank) ∧
    reserve (single,single) = 1 ∧
    ∃ q n, Route table (single,single) q 1 0 n ∧ n ≤ 2 := by
  refine ⟨by rw [Port.vacant]; rfl,rfl,rfl,?_⟩
  exact before (p := (single,single)) (by simp [table])
    (direct (p := bridge (single,single)) (.inl rfl) 0)

theorem empty {q : Pair} {w c n} (route : Route table (blank,blank) q w c n) :
    c = 0 ∧ w = 0 ∧ charge q = 0 := by
  have bal := ledger route
  have init : charge (blank,blank) = 0 := rfl
  exact ⟨bal.1,by omega,by omega⟩

end UHM.Work.JointStock
