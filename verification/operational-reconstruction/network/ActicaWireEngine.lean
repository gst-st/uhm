import ActicaWireSearch
import ActicaOrigin
set_option autoImplicit false

/-! A physical implementation with three readable sites. A write has
only a broadcast address, never an index into the payload array. The
read-back bank is a role, exchanged by a bit rather than by a copy. -/
namespace OperationalNetwork.Actica.Wire
open SingleRun.Inquiry.Engine Autonomy

abbrev Site := Fin 3
abbrev Book := Site → Nat
abbrev slots := List.finRange 3

structure Panel (A B : Type) where
  phase : Phase A B
  turn : Bool
  payload : Site → A
  book : Book

private def lookup3 {X : Type} (v : X × X × X) (i : Site) :=
  if i = 0 then v.1 else if i = 1 then v.2.1 else v.2.2

private theorem lookupEq {X : Type} (v : Site → X) : lookup3 (v 0,v 1,v 2) = v := by
  funext i
  have eq : ∀ j : Site, j = 0 ∨ j = 1 ∨ j = 2 := by decide
  rcases eq i with rfl|rfl|rfl <;> rfl

/-- A saturated call returning a pair forces both snapshots at the
round boundary. Returning just a function can defer the reads until
the next application and recursively replay the whole history. -/
@[noinline] private def materialize {X Y : Type} (x : X × X × X) (y : Y × Y × Y) :=
  (lookup3 x,lookup3 y)

private def snapshot {X Y : Type} (x : Site → X) (y : Site → Y) :=
  materialize (x 0,x 1,x 2) (y 0,y 1,y 2)

private theorem snapshotEq {X Y : Type} (x : Site → X) (y : Site → Y) :
    snapshot x y = (x,y) := by
  simp only [snapshot,materialize,lookupEq]

def work (b : Bool) : Site := if b then 2 else 1

variable {K P A B : Type}

def view (s : Panel A B) : Cell A B :=
  ⟨s.phase,s.payload 0,s.payload (work s.turn),s.payload (work (!s.turn))⟩

structure Bus (P K : Type) where
  G : Arena K
  port : P → Site → K
  letters : List P
  full : ∀ p, p ∈ letters
  width : Nat

namespace Bus
variable (U : Bus P K) (D : Circuit A B)
  [DecidableEq K] [DecidableEq A] [DecidableEq B]

def ready (c : Book) := Linked U.letters U.G U.port U.width c
def widthTime := period U.letters U.width

/-- Carry the real post-probe contents through all three trials. -/
def inspect (H : Arena A) (f : A → B) (c : Book) (z : Site → A) : Book × (Site → A) :=
  let tryAt := fun i => survey U.G U.port H f (word U.letters U.width (c i)) H.names
  let s := tryAt 0 z
  let t := tryAt 1 s.2
  let u := tryAt 2 t.2
  let update := fun (i : Site) (hit : Site → Bool) =>
    if slots.all (fun j => hit j == decide (j = i)) then c i else c i+1
  snapshot (fun i => if i = 0 then update 0 s.1 else if i = 1 then update 1 t.1 else update 2 u.1) u.2

def search := learn U.letters U.G U.port D.G D.read slots U.width

theorem inspectLaw (H : Arena A) (f : A → B) (c : Book) (z : Site → A) :
    U.inspect H f c z = (learn U.letters U.G U.port H f slots U.width z c,z) := by
  have clean (i : Site) :=
    (surveyed U.G U.port H f (word U.letters U.width (c i)) H.names z).1
  simp only [inspect,snapshotEq,clean]
  apply Prod.ext
  · funext i
    have casesI : ∀ i : Site, i = 0 ∨ i = 1 ∨ i = 2 := by decide
    rcases casesI i with rfl|rfl|rfl <;> rfl
  · rfl

def drive (s : Panel A B) (i : Site) (a : Option A) :=
  through U.G U.port D.G (word U.letters U.width (s.book i)) a s.payload

def perform (s : Panel A B) (inst : Phase A B × Op A B) : Panel A B :=
  let t := {s with phase := inst.1}
  match inst.2 with
  | .hold => t
  | .plant a => {t with payload := U.drive D s 0 a}
  | .scratch a => {t with payload := U.drive D s (work s.turn) a}
  | .publish _ => {t with turn := !s.turn}

omit [DecidableEq A] [DecidableEq B] in
theorem performs (s : Panel A B) (link : U.ready s.book) (inst : Phase A B × Op A B) :
    view (U.perform D s inst) = applyOp D.G inst (view s) := by
  obtain ⟨i,op⟩ := inst
  have a (j : Site) (x : Option A) (k : Site) :=
    isolated U.G U.port D.G (link j) x s.payload k
  have w : work s.turn ≠ 0 := by cases s.turn <;> decide
  have b : work (!s.turn) ≠ 0 := by cases s.turn <;> decide
  have ne : work (!s.turn) ≠ work s.turn := by cases s.turn <;> decide
  cases op with
  | hold => rfl
  | publish => simp [view,perform,applyOp]
  | plant x => simp [view,perform,applyOp,drive,a,w,b]
  | scratch x => simp [view,perform,applyOp,drive,a,ne,Ne.symm w]

def agrees (c d : Book) := slots.all fun i => c i == d i

theorem agreeIff (c d : Book) : agrees c d = true ↔ c = d := by
  simp only [agrees,List.all_eq_true,beq_iff_eq]
  exact ⟨fun h => funext fun i => h i (List.mem_finRange i),by rintro rfl; exact fun _ _ => rfl⟩

/-- The observation gate is recomputed, including after a topology
change. Never trust the mere presence of a stored word. -/
def operate (sensor : A → B) (s : Panel A B) : Option (List B) × Panel A B :=
  let checked := U.inspect D.G sensor s.book s.payload
  let t := {s with book := checked.1, payload := checked.2}
  if agrees checked.1 s.book then
    let i := issue D t.phase (sense {D with read := sensor} (view t))
    (match i.2 with | .publish v => some v | _ => none,U.perform D t i)
  else (none,t)

def event := U.operate D D.read

def advance (s : Panel A B) := (U.event D s).2

variable (h : Contrast D.read)
include h

theorem testIff (c : Book) (z : Site → A) :
    agrees (U.search D z c) c = true ↔ U.ready c :=
  (agreeIff ..).trans (fixed U.letters U.G U.port D.G D.read slots U.width
    (fun i => List.mem_finRange i) h z c)

theorem hold (s : Panel A B) (bad : ¬ U.ready s.book) :
    (U.event D s).1 = none ∧
      U.advance D s = {s with book := U.search D s.payload s.book} := by
  have miss := mt (U.testIff D h s.book s.payload).mp bad
  unfold search at miss
  simp only [advance,event,operate,inspectLaw,miss,Bool.false_eq_true,↓reduceIte,search,and_self]

theorem deliver (s : Panel A B) (ok : U.ready s.book) :
    (U.event D s).1 = output D (view s) ∧
    view (U.advance D s) = tick D (view s) ∧ (U.advance D s).book = s.book := by
  have hit := (U.testIff D h s.book s.payload).mpr ok
  have eq := (agreeIff ..).mp hit
  unfold search at eq
  simp only [advance,event,operate,inspectLaw,↓reduceIte,eq,show agrees s.book s.book = true from
    (agreeIff ..).mpr rfl]
  refine ⟨rfl,U.performs D s ok _,?_⟩
  unfold perform
  split <;> rfl

#print axioms inspectLaw
#print axioms performs
#print axioms testIff
#print axioms agreeIff
#print axioms hold
#print axioms deliver
end Bus
end OperationalNetwork.Actica.Wire
