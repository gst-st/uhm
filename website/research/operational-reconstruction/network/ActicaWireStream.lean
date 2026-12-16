import ActicaWireBirth
import ActicaTriangleWire
set_option autoImplicit false

/-! Consequences on the very same run that built the links. -/
namespace OperationalNetwork.Actica.Wire.Bus
open SingleRun.Inquiry SingleRun.Inquiry.Engine Autonomy
variable {A B P K : Type} [DecidableEq A] [DecidableEq B] [DecidableEq K]
  (U : Bus P K) (H : Arena A) (f : A → B)

theorem active (d : Circuit A B) (live : d.read = f) (s : Panel A B) (j : Nat) :
    run (U.next H f) j (.active d s) = .active d (run (U.advance d) j s) := by
  subst f
  induction j generalizing s with
  | zero => rfl
  | succ j ih => exact ih _

/-- A common subject, a retained copy, and an unbounded stream of reports
at bounded intervals from the joint physical dynamics. -/
def Stream (n : Nat) (x : A) (d : Circuit A B) (s : Stage A B) :=
  ∃ p, s = .active d p ∧ U.ready p.book ∧ Same H f (view p).bank x ∧
    (∀ v, (U.react H f s).1 = some v → v = SingleRun.answer H f d.plan x) ∧
    ∃ j < limit d n, ∃ t, run (U.next H f) j s = .active d t ∧
      (U.react H f (.active d t)).1 = some (SingleRun.answer H f d.plan x) ∧
      Same H f (view t).subject x

theorem stream (d : Circuit A B) (arena : d.G = H) (live : d.read = f)
    (n : Nat) (x : A) (s : Panel A B) (stable : U.SteadyWire d n s x) :
    U.Stream H f n x d (.active d s) := by
  subst H f
  obtain ⟨link,held,valid,j,lt,out,back⟩ := stable
  exact ⟨s,rfl,link,held,valid,j,lt,_,U.active d.G d.read d rfl s j,out,back⟩

/-- The target is the subject BEFORE link search, not a new target
picked after calibration. The old public bank survives cold assembly. -/
theorem fromCold (h : Contrast f) (yes : U.Viable H f) (z : Site → A) (c : Book) (n : Nat) :
    let trace := fun i => run (U.next H f) i (.grow z c n)
    ∃ j d p k, j ≤ U.widthTime + (horizon H + 1) ∧ trace j = .active d p ∧
      d.G = H ∧ d.read = f ∧ Correct d k ∧ U.ready p.book ∧
      (view p).subject = z 0 ∧ (view p).bank = z 2 ∧
      ∀ l ≥ j + limit d k, U.Stream H f k (z 0) d (trace l) := by
  obtain ⟨j,lt,d,p,m,eq,hit,link,atRoot⟩ := U.ignition H f h yes z c n
  obtain ⟨arena,live,ok⟩ := compiled d hit
  have signal : Contrast d.read := by rw [live]; exact h
  refine ⟨j,d,p,m+1,lt,eq,arena,live,ok,link,congrArg Cell.subject atRoot,
    congrArg Cell.bank atRoot,?_⟩
  intro l late
  have after := show j ≤ l by omega
  dsimp only
  rw [← Nat.add_sub_of_le after,append,eq,U.active H f d live]
  apply U.stream H f d arena live
  obtain ⟨keep,did,_⟩ := U.follows d signal p link (l-j)
  apply U.transfer d signal
  · rw [keep]
    exact link
  rw [did,atRoot]
  obtain ⟨t,y,b,bound,finish,restored,written⟩ := reliable d ok (z 0) (view p).work (z 2)
  rw [← Nat.add_sub_of_le (show t+1 ≤ l-j by omega),append,finish.out.2]
  exact ongoing d ok _ _ _ _ _ restored written

/-- No hidden horizon for this contact family. The lower bound follows
from algebra before a particular subject, sensor or search is chosen. -/
def tri (G : Arena K) (a b : K) (n : Nat) : Bus (Site × Bool) K where
  G := G
  port := triangle G a b
  letters := slots.flatMap fun i => [(i,false),(i,true)]
  full := by
    rintro ⟨i,t⟩
    apply List.mem_flatMap.mpr
    exact ⟨i,List.mem_finRange i,by cases t <;> simp⟩
  width := n

omit [DecidableEq K] in
theorem triIff {G : Arena K} {a b : K} (ha : G.mul a a = G.e) (hb : G.mul b b = G.e)
    (n : Nat) :
    (tri G a b n).possible ↔ G.mul a b ≠ G.mul b a ∧ 4 ≤ n := by
  constructor
  · intro cover
    obtain ⟨w,lt,hit⟩ := cover 0
    exact ⟨fun eq => triangleBlocked ha hb eq _ w hit,
      Nat.le_trans (triangleMinimum ha hb _ _ hit) lt⟩
  rintro ⟨ne,small⟩ i
  obtain ⟨le,hit⟩ := triangleFour ha hb ne i
  exact ⟨_,Nat.le_trans le small,hit⟩

theorem triLaunch {G : Arena K} {a b : K} (ha : G.mul a a = G.e) (hb : G.mul b b = G.e)
    (n : Nat) (h : Contrast f) (z : Site → A) (c : Book) (m : Nat) :
    (∃ j d p, run ((tri G a b n).next H f) j (.grow z c m) = .active d p) ↔
    (G.mul a b ≠ G.mul b a ∧ 4 ≤ n) ∧ Prepare.Blank H ∧ Won H f (demands H f) := by
  rw [enterIff _ H f h,Viable,triIff ha hb]

#print axioms fromCold
#print axioms triLaunch
end OperationalNetwork.Actica.Wire.Bus
