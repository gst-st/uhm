import ActicaDivisionRule
set_option autoImplicit false

/-! An open stream of returns, not a repeated round trip. Every shot
takes a fresh input z. The delivered output is removed. The remaining
stock alone can finance the next shot. The route and the answers may
change with the shot and the horizon. -/
namespace UHM.DivisionBatch
open StockScale Necessity NecessityReturn DivisionRule
variable {A I Y Q : Type} [Zero Q] [Add Q]

def Paid (D : Device Q A I Y) (z r : Q) : List A → Q → Q → Prop
  | [], t, u => z = t ∧ r = u
  | d::w, t, u => ∃ y v, D.next d z y ∧ Fits (y+v) (z+r) ∧ Paid D y v w t u

def Batch (D : Device Q A I Y) (target : Q → Prop) (z r : Q) : Nat → Prop
  | 0 => True
  | n+1 => ∃ w t v, Paid D z r w t v ∧ target t ∧ Batch D target z v n

def Service (D : Device Q A I Y) (target : Q → Prop) (z : Q) := ∃ r, ∀ n, Batch D target z r n

variable (s : Scale Q) {D : Device Q A I Y} {a c z r t u g : Q} {target : Q → Prop}
include s

theorem account {w : List A} (p : Paid D z r w t u) :
    route D z w t ∧ Fits (t+u) (z+r) := by
  induction w generalizing z r with
  | nil =>
    obtain ⟨rfl,rfl⟩ := p
    exact ⟨rfl,s.refl _⟩
  | cons d w ih =>
    obtain ⟨y,v,k,l,m⟩ := p
    obtain ⟨p',b⟩ := ih m
    exact ⟨⟨y,k,p'⟩,s.trans b l⟩

/-- One uniform lower bound on the shortfall per shot is enough.
No assumption of a fixed route, minimum positive amount or integer stock. -/
theorem debit (gap : ∀ y, target y → Fits (z+g) y) {n : Nat}
    (h : Batch D target z r n) : Fits (copies g n) r := by
  induction n generalizing r with
  | zero => exact ⟨r,(s.empty _).symm⟩
  | succ n ih =>
    obtain ⟨w,y,v,paid,out,rest⟩ := h
    have k := s.trans (s.add (gap y out) (ih rest)) (account s paid).2
    rw [s.assoc] at k
    exact s.subtract k

theorem obstruction (gap : ∀ y, target y → Fits (z+g) y) (p : g ≠ 0)
    (D : Device Q A I Y) (r : Q) : ∃ n, ¬ Batch D target z r n := by
  obtain ⟨n,stop⟩ := s.arch g p r
  exact ⟨n,fun h => stop (debit s gap h)⟩

theorem lower (h : Service D (Band a a) z) : Fits a z := by
  rcases s.compare a z with k|⟨g,e⟩
  · exact k
  rcases s.zeroTest g with rfl|p
  · rw [s.rightEmpty] at e
    rw [e]
    exact s.refl _
  obtain ⟨r,live⟩ := h
  have gap : ∀ y, Band a a y → Fits (z+g) y :=
    fun y k => e ▸ (s.compare a y).resolve_right k.1
  obtain ⟨n,stop⟩ := obstruction s gap p D r
  exact False.elim (stop (live n))

/-- If c < a, even when no legal reading lies strictly between c and a,
the gap a - c is then a least positive piece. A return from a must spend
at least that gap. This avoids a density or rounding assumption. -/
theorem floor (pos : c ≠ 0) (live : ∀ z, Band c c z → Service D (Band a a) z) : Fits a c := by
  rcases s.compare a c with k|⟨g,e⟩
  · exact k
  rcases s.zeroTest g with rfl|p
  · rw [s.rightEmpty] at e
    rw [e]
    exact s.refl _
  have cap := lower s (live _ (high s c pos))
  have le : Fits g c := s.subtract (x:=c) (by rw [← e]; exact cap)
  have least (d : Q) (hd : d ≠ 0) : Fits g d := by
    rcases s.compare c d with cd|dc
    · exact s.trans le cd
    have k := lower s (live (c+d) ⟨greater s hd,s.add (s.refl c) dc⟩)
    rw [e] at k
    exact s.subtract k
  have here : Band c c a := ⟨by rw [e]; exact greater s p,cap⟩
  obtain ⟨r,series⟩ := live a here
  have gap : ∀ y, Band a a y → Fits (a+g) y := by
    intro y k
    obtain ⟨d,hd,rfl⟩ := residue s k.1
    exact s.add (s.refl a) (least d hd)
  obtain ⟨n,stop⟩ := obstruction s gap p D r
  exact False.elim (stop (series n))

theorem noGain (pos : c ≠ 0) (live : ∀ z, Band c c z → Service D (Band a a) z) :
    ∃ w t, route D (c+c) w t ∧ Band a a t ∧ Fits t (c+c) := by
  have k := floor s pos live
  obtain ⟨_,series⟩ := live _ (high s c pos)
  obtain ⟨w,t,_,paid,h,_⟩ := series 1
  exact ⟨w,t,(account s paid).1,h,s.trans h.2 (s.add k k)⟩

end UHM.DivisionBatch
