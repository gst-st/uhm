import ActicaReceiverTable
set_option autoImplicit false

namespace UHM.Receiver
open StockScale Necessity NecessityReturn DivisionRule DivisionProbe DivisionBatch
open DivisionAccess (Generated)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {Q X A I Y : Type} [Zero Q] [Add Q]
variable {G : Q → Prop} {a b c d z r : Q} {n : Nat}
    {S : System X A I Y} {o : X} {D : Device Q A I Y}

variable (s : Scale Q) {f : List A → Q} {p w : List A} {t : Q}
include s

/-- Repeat a real return word. A fixed part of the reserve covers
intermediate signals. Only the excess at the endpoint is consumed. -/
theorem repeatWord (cap : ∀ q, Fits (f q+f q) b)
    (present : ∀ q, Probe G (f q) (f q+f q))
    (step : ∀ q d x y, Probe G (f q) x → Probe G (f (q++[d])) y → D.next d x y)
    (k : Probe G (f p) z) (path : w ≠ []) (hit : f (p++w) = a)
    (out : Probe G a t) (le : Fits t (z+d)) (fit : Fits (copies d n) r) :
    Batch D (Probe G a) z (b+r) n := by
  induction n generalizing r with
  | zero => trivial
  | succ n ih =>
    obtain ⟨y,rfl⟩ := fit
    let v := copies d n + y
    have budget : Fits (t+(b+v)) (z+(b+(copies d (n+1)+y))) := by
      rw [copies,s.assoc d,← s.assoc b d v,s.comm b d,s.assoc d b v,← s.assoc z]
      exact s.add le (s.refl _)
    have working : Fits b (z+(b+(copies d (n+1)+y))) := by
      rw [s.comm z]
      exact s.trans (s.left _ _) (s.left _ _)
    exact ⟨w,t,b+v,finance s (R:=fun q => Probe G (f q)) cap present step p w path k
      (by rw [hit]; exact out) working budget,out,ih ⟨y,rfl⟩⟩

theorem build [DecidableEq Y] (pa : a ≠ 0) (ga : Generated G a)
    (cap : Fits (a+a) b) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n ∨ (Extra G a ∧ Size S o (n+1)))
    (back : ∀ p, ∃ w, atWord S o (p++w) = atWord S o []) :
    DivisionContact.Transfer S o (Probe G) a b := by
  obtain ⟨c,init,validAt,agree,constant⟩ := table s pa ga cap lim cs menu is tests size
  let R := fun p => Probe G (c p)
  have present (p) : R p (c p+c p) := ReceiverSmall.calibrated s (validAt p).2.2.1
  have top (p) := (validAt p).2.1
  have same (p q) (x) (h : R p x) (k : R q x) : atWord S o p = atWord S o q :=
    agree p q ⟨x,inside s (validAt p).1 h,inside s (validAt q).1 k⟩
  let dev : Device Q A I Y :=
    ⟨fun i x y => ∃ p, R p x ∧ S.read i (run S p o) = y,
     fun d x y => ∃ p, R p x ∧ R (p++[d]) y⟩
  have step (q d x y) (h : R q x) (k : R (q++[d]) y) : dev.next d x y := ⟨q,h,k⟩
  have ok : Reliable S o R dev := by
    refine ⟨fun p => ⟨_,present p⟩,?_,?_⟩
    · intro p x k i
      refine ⟨⟨_,p,k,rfl⟩,?_⟩
      rintro _ ⟨q,u,rfl⟩
      exact ((AccessProfile.same _ _ _ _).mp (same p q _ k u)) _ (.seed i)
    intro p x k d
    refine ⟨⟨_,p,k,present _⟩,?_⟩
    rintro y ⟨q,u,v⟩
    have e : atWord S o (p++[d]) = atWord S o (q++[d]) :=
      congrArg (push S o d) (same p q _ k u)
    unfold R
    rw [constant _ _ e]
    exact v
  refine ⟨c,init,fun p => ⟨(validAt p).1,top p⟩,dev,ok,?_⟩
  intro p z k
  rw [init]
  have idle (e : c p = a) : Service dev (Probe G a) z := by
    rw [e] at k
    refine ⟨b,fun i => ?_⟩
    induction i with
    | zero => trivial
    | succ _ ih => exact ⟨[],z,b,⟨rfl,rfl⟩,k,ih⟩
  obtain ⟨w,e⟩ := back p
  have hit : c (p++w) = a := (constant _ _ e).trans init
  cases w with
  | nil => exact idle (by rwa [List.append_nil] at hit)
  | cons d w =>
    rcases (validAt p).2.2.2 with eq|highSlot|⟨only,r,cheap⟩
    · exact idle eq
    · have le := s.trans highSlot ((s.compare (c p) z).resolve_right (inside s (validAt p).1 k).1)
      refine ⟨b+0,fun i => repeatWord s top present step k (by simp) hit
        (ReceiverSmall.calibrated s ga) (d:=0) (by rw [s.rightEmpty]; exact le) ?_⟩
      induction i with
      | zero => exact s.refl _
      | succ _ ih => rw [copies,s.empty]; exact ih
    refine ⟨b+r,fun i => ?_⟩
    obtain ⟨g,_,out,fit⟩ := cheap i
    exact repeatWord s top present step k (by simp) hit out (by rw [only z k]; exact s.refl _) fit

/-- Exact realizability, including the missing-half boundary and
the room for the initial signal even when n = 0. -/
theorem classification [DecidableEq Y] (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    DivisionContact.Transfer S o (Probe G) a b ↔
      Generated G a ∧ Fits (a+a) b ∧ (∀ p, ∃ w, atWord S o (p++w) = atWord S o []) ∧
        (Size S o n ∨ (Extra G a ∧ Size S o (n+1))) :=
  ⟨bound s pa lim cs menu,fun ⟨ga,room,back,size⟩ =>
    build s pa ga room lim cs menu is tests size back⟩

theorem noExtra (discrete : Discrete Q) : ¬ Extra G a := by
  rintro ⟨c,pc,rfl,_,_,h⟩
  obtain ⟨v,live⟩ := h
  obtain ⟨u,gen,_⟩ := discrete
  obtain ⟨i,stop⟩ := s.arch u gen.1 v
  obtain ⟨e,pe,_,fit⟩ := live i
  obtain ⟨k,rfl⟩ := gen.2 e
  cases k with
  | zero => exact pe rfl
  | succ k =>
    apply stop
    clear stop
    apply s.trans _ fit
    clear fit
    induction i with
    | zero => exact s.refl _
    | succ _ ih => exact s.add (s.left _ _) ih

end UHM.Receiver
