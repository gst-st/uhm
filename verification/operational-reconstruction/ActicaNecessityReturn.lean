import ActicaNecessityScale
set_option autoImplicit false

/-! Relative division. No common noise floor is supplied. The reference
is the initial preparation. A successful return uses a possible path of
the same receiver and need not restore any hidden state. -/
namespace UHM.NecessityReturn
open StockScale Necessity
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y Q : Type} [Zero Q] [Add Q]

def tier (a : Q) : Nat → Q
  | 0 => a
  | n+1 => tier a n + tier a n

def Levels (a b : Q) (n : Nat) := Fits (tier a n) b ∧ ¬ Fits (tier a (n+1)) b

def route (D : Device Q A I Y) (z : Q) : List A → Q → Prop
  | [], t => z = t
  | a::w, t => ∃ y, D.next a z y ∧ route D y w t

def signal (c : List A → Q) (p : List A) := Band (c p) (c p)

def Restores (S : System X A I Y) (o : X) (a b : Q) :=
  ∃ c : List A → Q, c [] = a ∧ (∀ p, Fits (c p+c p) b) ∧
    ∃ D, Reliable S o (signal c) D ∧ ∀ p, ∃ w z t,
      signal c p z ∧ route D z w t ∧ signal c [] t ∧ Fits t z

variable {S : System X A I Y} {o : X} {D : Device Q A I Y}
    {R : List A → Q → Prop} {p : List A} {z t : Q}

omit [Zero Q] [Add Q] in
theorem trace (h : Reliable S o R D) (atP : R p z) (w : List A) :
    (∃ y, route D z w y) ∧ ∀ y, route D z w y → R (p++w) y := by
  induction w generalizing p z with
  | nil =>
    refine ⟨⟨z,rfl⟩,?_⟩
    intro y e
    exact (show z = y from e) ▸ (by simpa only [List.append_nil] using atP : R (p++[]) z)
  | cons a w ih =>
    obtain ⟨⟨y,k⟩,all⟩ := h.act p z atP a
    obtain ⟨v,r⟩ := (ih (all y k)).1
    refine ⟨⟨v,y,k,r⟩,?_⟩
    rintro v ⟨l,m,n⟩
    simpa only [List.append_assoc,List.cons_append,List.nil_append] using (ih (all l m)).2 v n

variable (s : Scale Q) {a b c : Q} {n : Nat}
include s

/-- The observed piece strictly exceeds its complement. No direction
of bias and no law of division is deduced from conservation alone. -/
theorem division : Band c c z ↔ ∃ r, c+c = z+r ∧ ¬ Fits z r := by
  rw [withdrawal s]
  constructor
  · rintro ⟨r,h,e⟩
    refine ⟨r,e,fun le => h ?_⟩
    rcases s.compare c z with k|k
    · exact s.trans k le
    have g := s.add k (s.refl c)
    exact s.subtract (show Fits (z+c) (z+r) by rw [← e]; exact g)
  rintro ⟨r,e,h⟩
  refine ⟨r,fun le => h ?_,e⟩
  have k := s.trans (s.add (s.refl z) le) (show Fits (z+r) (c+c) by rw [← e]; exact s.refl _)
  rw [s.comm z c] at k
  exact s.trans (s.subtract k) le

theorem mono (a : Q) {i j : Nat} (le : i ≤ j) : Fits (tier a i) (tier a j) := by
  induction le with
  | refl => exact s.refl _
  | step _ ih => exact s.trans ih (s.left _ _)

theorem positive (pa : a ≠ 0) (n : Nat) : tier a n ≠ 0 := by
  induction n with
  | zero => exact pa
  | succ n ih => exact s.positive ih _

theorem levels (pa : a ≠ 0) (atLeast : Fits a b) : ∃ n, Levels a b n := by
  obtain ⟨k,bad⟩ := s.arch a pa b
  have grows (i : Nat) : Fits (copies a i) (tier a i) := by
    induction i with
    | zero => exact ⟨a,(s.empty _).symm⟩
    | succ i ih => exact s.add (mono s a (Nat.zero_le i)) ih
  have stop : ¬ Fits (tier a k) b := fun h => bad (s.trans (grows k) h)
  clear bad
  induction k with
  | zero => exact False.elim (stop atLeast)
  | succ i ih =>
    rcases s.compare (tier a i) b with f|⟨d,e⟩
    · exact ⟨i,f,stop⟩
    rcases s.zeroTest d with rfl|pos
    · exact ⟨i,⟨0,by rw [e,s.rightEmpty,s.rightEmpty]⟩,stop⟩
    apply ih
    intro h
    have eq := s.antisymm h (show Fits b (tier a i) from ⟨d,e⟩)
    exact pos (s.cancel b _ _ (e.symm.trans (eq.trans (s.rightEmpty _).symm)))

theorem crosses (pa : a ≠ 0) (lim : Levels a b n)
    (lo : Fits a c) (hi : Fits (c+c) b) :
    ∃ i, i < n ∧ Band c c (tier a (i+1)) := by
  obtain ⟨i,k,v⟩ := levels s pa lo
  have fit := s.add k k
  refine ⟨i,?_,v,fit⟩
  exact Nat.lt_of_not_ge fun e =>
    lim.2 (s.trans (mono s a (Nat.succ_le_succ e)) (s.trans fit hi))

omit s [Zero Q] in
/-- Labels for a finite set of marks need only separate different
predictive classes. A mark need not itself be a physical output. -/
theorem chart {f : List A → Q}
    (same : ∀ {p q}, Touch (signal f) p q → atWord S o p = atWord S o q)
    (cs : List A) (menu : ∀ i, i ∈ cs) (xs : List Q)
    (represented : ∀ p, ∃ q, atWord S o p = atWord S o q ∧ ∃ z ∈ xs, signal f q z) :
    Size S o xs.length := by
  have labels (p : List A) : row S o p ∈ xs.map (label S o (signal f)) := by
    obtain ⟨q,eq,z,m,l⟩ := represented p
    refine List.mem_map.mpr ⟨z,m,?_⟩
    funext k
    apply propext
    exact ⟨fun ⟨r,b',v⟩ => eq.trans ((same (p:=q) (q:=r) ⟨z,l,b'⟩).trans v),
      fun v => ⟨q,l,eq.symm.trans v⟩⟩
  unfold Size
  simpa only [List.length_map] using
    PredictCover.list S o (row S o) (apart S o) _ labels cs menu

theorem necessary (lim : Levels a b n) (h : Restores S o a b)
    (cs : List A) (menu : ∀ i, i ∈ cs) :
    Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] := by
  obtain ⟨f,e,top,D,ok,back⟩ := h
  have start : ∀ p, ∃ w z t, signal f p z ∧ signal f (p++w) t ∧ signal f [] t ∧ Fits t z := by
    intro p
    obtain ⟨w,z,t,k,path,beg,g⟩ := back p
    exact ⟨w,z,t,k,(trace ok k w).2 t path,beg,g⟩
  have pa : a ≠ 0 := by
    obtain ⟨z,l,r⟩ := ok.present []
    rw [← e]
    intro v
    apply l
    rw [v,s.empty] at r
    rw [v]
    exact r
  let xs := (List.range n).map (fun i => tier a (i+1))
  have hit (q : List A) (lo : Fits a (f q)) : ∃ z ∈ xs, signal f q z := by
    obtain ⟨i,k,v⟩ := crosses s pa lim lo (top q)
    exact ⟨_,List.mem_map.mpr ⟨i,List.mem_range.mpr k,rfl⟩,v⟩
  constructor
  · suffices h : Size S o xs.length by simpa only [xs,List.length_map,List.length_range] using h
    apply chart (f:=f) (fun t => ok.same t) cs menu
    intro p
    have witness : ∃ q, atWord S o p = atWord S o q ∧ Fits a (f q) := by
      rcases s.compare a (f p) with lo|lo
      · exact ⟨p,rfl,lo⟩
      obtain ⟨_,z,t,k,_,beg,g⟩ := start p
      rw [← e] at lo
      have initial : signal f [] z :=
        ⟨fun l => beg.1 (s.trans g l),s.trans k.2 (s.add lo lo)⟩
      exact ⟨[],ok.same ⟨z,k,initial⟩,by rw [e]; exact s.refl _⟩
    obtain ⟨q,eq,lo⟩ := witness
    exact ⟨q,eq,hit q lo⟩
  intro p
  obtain ⟨w,_,t,_,k,v,_⟩ := start p
  exact ⟨w,ok.same ⟨t,k,v⟩⟩

private def exchange (k i : Nat) := if i = k then 0 else if i = 0 then k else i

omit s in
theorem renumber {T : Type} (start : T) (f : T → Nat)
    (lt : ∀ x, f x < n) (inj : Function.Injective f) :
    ∃ g : T → Nat, g start = 0 ∧ (∀ x, g x < n) ∧ Function.Injective g := by
  let k := f start
  have invol (y : Nat) : exchange k (exchange k y) = y := by
    by_cases eq : y = k
    · subst y
      by_cases zero : k = 0
      · rw [zero]; rfl
      rw [show exchange k k = 0 from ite_eq_left rfl]
      exact (ite_eq_right (Ne.symm zero)).trans (ite_eq_left rfl)
    by_cases zero : y = 0
    · subst y
      have u : exchange k 0 = k := (ite_eq_right eq).trans (ite_eq_left rfl)
      rw [u]
      exact ite_eq_left rfl
    simp only [exchange,ite_eq_right eq,ite_eq_right zero]
  refine ⟨fun x => exchange k (f x),ite_eq_left rfl,?_,?_⟩
  · intro x
    change exchange k (f x) < n
    have l : k < n := lt start
    unfold exchange
    split
    · omega
    split
    · exact l
    exact lt x
  intro x y e
  exact inj ((invol _).symm.trans ((congrArg (exchange k) e).trans (invol _)))

theorem apartLevels {i j : Nat} (x : Band (tier a i) (tier a i) z)
    (y : Band (tier a j) (tier a j) z) : i = j := by
  exact Nat.le_antisymm
    (Nat.le_of_not_gt fun lt => x.1 (s.trans y.2 (mono s a (i:=j+1) lt)))
    (Nat.le_of_not_gt fun lt => y.1 (s.trans x.2 (mono s a (i:=i+1) lt)))

/-- Keep the code table available independently of the receiver.
The class of the preparation occupies the lowest band. -/
theorem layout [DecidableEq Y] (pa : a ≠ 0) (room : Fits (tier a n) b)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n) :
    ∃ c : List A → Q, c [] = a ∧ (∀ p, Fits (c p+c p) b) ∧ (∀ p, Fits a (c p)) ∧
      (∀ p, signal c p (c p+c p)) ∧
      (∀ p q, Touch (signal c) p q → atWord S o p = atWord S o q) ∧
      (∀ p q, atWord S o p = atWord S o q → c p = c q) := by
  obtain ⟨f,l,k⟩ := numbering cs menu is tests size
  obtain ⟨g,e,lt,inj⟩ := renumber (atWord S o []) f l k
  let c := fun p => tier a (g (atWord S o p))
  refine ⟨c,?_,fun p => s.trans (mono s a (i:=g (atWord S o p)+1) (lt _)) room,
    fun p => mono s a (Nat.zero_le _),fun p => high s _ (positive s pa _),?_,?_⟩
  · unfold c; rw [e]; rfl
  · rintro p q ⟨_,i,j⟩
    exact inj (apartLevels s i j)
  exact fun _ _ t => congrArg (fun v => tier a (g v)) t

theorem sufficient [DecidableEq Y] (pa : a ≠ 0) (room : Fits (tier a n) b)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n) (back : ∀ p, ∃ w, atWord S o (p++w) = atWord S o []) :
    Restores S o a b := by
  obtain ⟨c,init,top,lower,present,agree,constant⟩ := layout s pa room cs menu is tests size
  have device : ∃ D, Reliable S o (signal c) D := by
    apply (feasible _ _ _).mpr
    refine ⟨fun p => ⟨_,present p⟩,?_,?_⟩
    · intro p q t i
      exact ((AccessProfile.same _ _ _ _).mp (agree p q t)) _ (.seed i)
    rintro z ⟨p,r⟩ b'
    refine ⟨c (p++[b']) + c (p++[b']),fun q v => ?_⟩
    have eq : atWord S o (q++[b']) = atWord S o (p++[b']) :=
      congrArg (push S o b') (agree q p ⟨z,v,r⟩)
    unfold signal
    rw [constant _ _ eq]
    exact present (p++[b'])
  obtain ⟨d,ok⟩ := device
  refine ⟨c,init,top,d,ok,?_⟩
  intro p
  obtain ⟨w,t⟩ := back p
  obtain ⟨z,path⟩ := (trace ok (present p) w).1
  have hit := (trace ok (present p) w).2 z path
  have eq := constant _ _ t
  change Band (c (p++w)) (c (p++w)) z at hit
  rw [eq] at hit
  have lo : Fits (c []) (c p) := by rw [init]; exact lower p
  exact ⟨w,_,z,present p,path,hit,s.trans hit.2 (s.add lo lo)⟩

theorem capacity [DecidableEq Y] (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Restores S o a b ↔ Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] :=
  ⟨fun h => necessary s lim h cs menu,
    fun ⟨size,back⟩ => sufficient s pa lim.1 cs menu is tests size back⟩

end UHM.NecessityReturn
