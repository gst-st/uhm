import ActicaActionRecord
set_option autoImplicit false

/-! When can the execution log be recovered from a single reading?
The observer need not see the whole carrier, and different commands
may have exactly the same endpoints. -/
namespace UHM.Retention
open OperationalNetwork.Inquiry.Waiting
open UHM.ActionRecord

variable {X A O : Type} (run : X → A → X → Prop)
  (mark : X → A → X → Bool) (s : X) (read : X → O)

def Reached (z : O) (b : Bool) :=
  ∃ x, Path (step run mark) (s,false) (x,b) ∧ read x = z

def Correct (decode : O → Bool) :=
  ∀ z b, Reached run mark s read z b → decode z = b

def Apart := ∀ z, Reached run mark s read z false → ¬ Reached run mark s read z true

theorem necessary {decode : O → Bool} (h : Correct run mark s read decode) :
    Apart run mark s read := by
  intro z before detected
  exact Bool.noConfusion ((h z false before).symm.trans (h z true detected))

/-- A genuine executable classifier needs a decision procedure.
Separation alone is not such a procedure. -/
theorem exact [q : DecidablePred (fun z => Reached run mark s read z true)] :
    (∃ decode, Correct run mark s read decode) ↔ Apart run mark s read := by
  refine ⟨fun ⟨_,h⟩ => necessary run mark s read h,fun sep => ?_⟩
  refine ⟨fun z => @decide (Reached run mark s read z true) (q z),?_⟩
  rintro z (_|_) p
  · exact @decide_eq_false _ (q z) (sep z p)
  exact @decide_eq_true _ (q z) p

theorem durable {decode : O → Bool} (h : Correct run mark s read decode)
    {u v : X × Bool} (past : Path (step run mark) (s,false) u)
    (suffix : Path (step run mark) u v) (on : decode (read u.1) = true) :
    decode (read v.1) = true := by
  have b := h (read u.1) u.2 ⟨u.1,past,rfl⟩
  exact (h (read v.1) v.2 ⟨v.1,past.cat suffix,rfl⟩).trans
    (persistent run mark suffix (b.symm.trans on))

/-- For any proposed memory implementation, Real z b m states that
a history reaching reading z with flag b can carry memory m. -/
theorem lower {M : Type} (Real : O → Bool → M → Prop)
    (covers : ∀ z b, Reached run mark s read z b → ∃ m, Real z b m)
    (out : O → M → Bool) (works : ∀ z b m, Real z b m → out z m = b)
    {z : O} (left : Reached run mark s read z false)
    (right : Reached run mark s read z true) :
    ∃ u v, Real z false u ∧ Real z true v ∧ u ≠ v := by
  obtain ⟨u,p⟩ := covers z false left
  obtain ⟨v,q⟩ := covers z true right
  refine ⟨u,v,p,q,?_⟩
  rintro rfl
  exact Bool.noConfusion ((works _ _ _ p).symm.trans (works _ _ _ q))

/-- A local test, checked only on reachable inputs. In particular it
does not quantify over fictitious commands or impossible readings. -/
theorem local_test (decode : O → Bool) :
    Correct run mark s read decode ↔
      decode (read s) = false ∧
      ∀ x b, Path (step run mark) (s,false) (x,b) →
        ∀ a y, run x a y →
          decode (read y) = (decode (read x) || mark x a y) := by
  constructor
  · intro good
    refine ⟨good _ _ ⟨s,.nil,rfl⟩,fun x b path a y e => ?_⟩
    rw [good _ b ⟨x,path,rfl⟩]
    exact good _ _ ⟨y,path.cat (.single ⟨a,e,rfl⟩),rfl⟩
  rintro ⟨init,next⟩ z b ⟨y,p,rfl⟩
  have extend {u v : X × Bool} (route : Path (step run mark) u v)
      (past : Path (step run mark) (s,false) u) (h : decode (read u.1) = u.2) :
      decode (read v.1) = v.2 := by
    induction route with
    | nil => exact h
    | @cons x y z e _ ih =>
      apply ih (past.cat (.single e))
      obtain ⟨a,ok,bit⟩ := e
      rw [next x.1 x.2 past a y.1 ok,h,bit]
  exact extend p .nil init

open UHM.WaitingTrial

/-- On the real port the ambiguity survives at identical full state,
identical initial state and identical elapsed number of calls. -/
theorem collision (b : Nat) :
    Reached (issue b) isSelf 0 id 1 false ∧
    Reached (issue b) isSelf 0 id 1 true := by
  constructor
  · refine ⟨1,.single ⟨some 1,?_,?_⟩,rfl⟩ <;> rfl
  refine ⟨1,.single ⟨some 0,?_,?_⟩,rfl⟩ <;> rfl

theorem no_readout (b : Nat) (f : Nat → O) (decode : O → Bool) :
    ¬ Correct (issue b) isSelf 0 f decode := by
  intro good
  have bad := necessary _ _ _ _ good (f 1)
  obtain ⟨⟨u,p,eu⟩,⟨v,q,ev⟩⟩ := collision b
  exact bad ⟨_,p,congrArg f eu⟩ ⟨_,q,congrArg f ev⟩

end UHM.Retention
