import ActicaDivisionBatch
set_option autoImplicit false

/-! Equivalence at the level of realizable sources. The converse builds a
receiver. It does not assume that all receivers can reach every point in
a target band. One and the same buffer works for every starting record. -/
namespace UHM.DivisionBatch
open StockScale Necessity NecessityReturn
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y Q : Type} [Zero Q] [Add Q]

def Sustained (S : System X A I Y) (o : X) (a b : Q) :=
  ∃ c : List A → Q, c [] = a ∧ (∀ p, Fits (c p+c p) b) ∧
    ∃ D, Reliable S o (signal c) D ∧ ∀ p z, signal c p z → Service D (Band a a) z

def Uniform (S : System X A I Y) (o : X) (a b : Q) :=
  ∃ c : List A → Q, c [] = a ∧ (∀ p, Fits (c p+c p) b) ∧
    ∃ D, Reliable S o (signal c) D ∧ ∀ p z, signal c p z →
      ∃ w t, Paid D z b w t b ∧ Band a a t

variable {S : System X A I Y} {o : X} {a b z t r : Q} {n : Nat}

omit [Zero Q] in
theorem sustain (h : Uniform S o a b) : Sustained S o a b := by
  obtain ⟨c,k,cap,D,ok,all⟩ := h
  refine ⟨c,k,cap,D,ok,?_⟩
  intro p v j
  obtain ⟨w,y,m,out⟩ := all p v j
  refine ⟨b,?_⟩
  intro l
  induction l with
  | zero => exact True.intro
  | succ l ih => exact ⟨w,y,b,m,out,ih⟩

variable (s : Scale Q)
include s

theorem restore (h : Sustained S o a b) : Restores S o a b := by
  obtain ⟨c,k,cap,D,ok,live⟩ := h
  refine ⟨c,k,cap,D,ok,?_⟩
  intro p
  have pos : c p ≠ 0 := by
    obtain ⟨_,bad,e⟩ := ok.present p
    intro m
    apply bad
    rw [m,s.empty] at e
    rw [m]
    exact e
  obtain ⟨w,t,path,hit,le⟩ := noGain s pos (live p)
  exact ⟨w,_,t,high s _ pos,path,by unfold signal; rw [k]; exact hit,le⟩

variable {D : Device Q A I Y} {c : List A → Q}

/-- Reserve the last payment. Intermediate transfers may borrow from b
but do not require fresh stock. A surplus can be released at delivery. -/
theorem finance {R : List A → Q → Prop} {u : Q}
    (cap : ∀ p, Fits (c p+c p) b)
    (present : ∀ p, R p (c p+c p))
    (step : ∀ p d z y, R p z → R (p++[d]) y → D.next d z y)
    (p w : List A) (nonempty : w ≠ []) (start : R p z)
    (finish : R (p++w) t) (fit : Fits b (z+r)) (room : Fits (t+u) (z+r)) :
    Paid D z r w t u := by
  induction w generalizing p z r with
  | nil => contradiction
  | cons d w ih =>
    cases w with
    | nil => exact ⟨t,u,step p d z t start finish,room,rfl,rfl⟩
    | cons e l =>
      let q := p++[d]
      obtain ⟨v,k⟩ := s.trans (cap q) fit
      refine ⟨_,v,step p d _ _ start (present q),?_,ih q (by simp) (present q) ?_ ?_ ?_⟩
      · rw [← k]; exact s.refl _
      · simpa only [q,List.append_assoc,List.cons_append,List.nil_append] using finish
      · rw [← k]; exact fit
      · rw [← k]; exact room

/-- Only the current record and command are available. The next relation
includes the whole target band, independently of the actual origin. -/
theorem build [DecidableEq Y] (pa : a ≠ 0) (room : Fits (tier a n) b)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n) (back : ∀ p, ∃ w, atWord S o (p++w) = atWord S o []) :
    Uniform S o a b := by
  obtain ⟨c,init,cap,lo,present,agree,constant⟩ := layout s pa room cs menu is tests size
  let D : Device Q A I Y :=
    ⟨fun i z y => ∃ p, signal c p z ∧ S.read i (run S p o) = y,
     fun d z t => ∃ p, signal c p z ∧ signal c (p++[d]) t⟩
  have ok : Reliable S o (signal c) D := by
    refine ⟨fun p => ⟨_,present p⟩,?_,?_⟩
    · intro p z h i
      refine ⟨⟨_,p,h,rfl⟩,?_⟩
      rintro _ ⟨q,k,rfl⟩
      exact ((AccessProfile.same _ _ _ _).mp (agree p q ⟨z,h,k⟩)) _ (.seed i)
    intro p z h d
    refine ⟨⟨_,p,h,present _⟩,?_⟩
    rintro y ⟨q,k,j⟩
    have e : atWord S o (p++[d]) = atWord S o (q++[d]) :=
      congrArg (push S o d) (agree p q ⟨z,h,k⟩)
    unfold signal
    rw [constant _ _ e]
    exact j
  refine ⟨c,init,cap,D,ok,?_⟩
  intro p z k
  have above : ¬ Fits z a := fun g => k.1 (s.trans g (lo p))
  rcases s.compare z (a+a) with le|le
  · exact ⟨[],z,⟨rfl,rfl⟩,above,le⟩
  obtain ⟨w,e⟩ := back p
  have hit : c (p++w) = a := (constant _ _ e).trans init
  have target : signal c (p++w) (a+a) := by
    unfold signal
    rw [hit]
    exact high s _ pa
  cases w with
  | nil =>
    rw [List.append_nil] at hit
    rw [← hit]
    exact ⟨[],z,⟨rfl,rfl⟩,k⟩
  | cons d w =>
    refine ⟨_,_,finance s cap present (D:=D) (R:=signal c)
      (fun q _ _ _ h j => ⟨q,h,j⟩) p (d::w) (by simp) k target
      (by rw [s.comm z]; exact s.left _ _) (s.add le (s.refl b)),high s _ pa⟩

theorem equivalence [DecidableEq Y] (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Sustained S o a b ↔ Uniform S o a b := by
  refine ⟨fun h => ?_,sustain⟩
  obtain ⟨size,back⟩ := necessary s lim (restore s h) cs menu
  exact build s pa lim.1 cs menu is tests size back

theorem classification [DecidableEq Y] (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Sustained S o a b ↔ Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] :=
  ⟨fun h => necessary s lim (restore s h) cs menu,
    fun ⟨size,back⟩ => sustain (build s pa lim.1 cs menu is tests size back)⟩

end UHM.DivisionBatch
