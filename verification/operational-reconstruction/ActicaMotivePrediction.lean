import ActicaMotiveAnchor
set_option autoImplicit false

/-! What can be predicted on a comparison withheld from calibration?
The endpoints may both remain individually unidentified. -/
namespace UHM.MotiveAnchor
variable {X : Type} {G : Graph X} {p : X → Bool}

def Determined (G : Graph X) (x y : X) :=
  ∀ a b, Fits G a → Fits G b → relative a x y = relative b x y

theorem pathOrPins (hp : Fits G p) (x y : X)
    [DecidablePred (Linked G x)] [DecidablePred (Linked G y)]
    [DecidablePred (Reached G)] :
    Determined G x y ↔ Linked G x y ∨ (Reached G x ∧ Reached G y) := by
  constructor
  · intro fixed
    have need (i j : X) [DecidablePred (Linked G i)] (agree : Determined G i j)
        (apart : ¬ Linked G i j) : Reached G i := by
      by_cases r : Reached G i
      · exact r
      obtain ⟨q,fits,flip⟩ := isolate hp i r
      have eq := agree p q hp fits
      rw [relative,relative,flip i,flip j,ite_eq_left (Linked.refl G i),ite_eq_right apart] at eq
      exact False.elim ((Bool.not_eq_self _).mp
        ((Bool.xor_left_inj (z := p j)).mp eq).symm)
    by_cases link : Linked G x y
    · exact .inl link
    right
    refine ⟨need x y fixed link,need y x ?_ (fun h => link h.symm)⟩
    intro a b ha hb
    rw [relative,Bool.xor_comm,relative,Bool.xor_comm (b y)]
    exact fixed a b ha hb
  rintro (⟨d,path⟩|⟨first,last⟩) a b ha hb
  · exact (path.read ha).trans (path.read hb).symm
  rw [relative,relative,forced first a b ha hb,forced last a b ha hb]

/-- A fresh comparison that disagrees with a determined sign rules out
every fit. On separate components with one free end, either answer is
consistent with all earlier observations. -/
theorem heldOut (hp : Fits G p) (x y : X) (d : Bool)
    [DecidablePred (Linked G x)] [DecidablePred (Linked G y)]
    [DecidablePred (Reached G)] :
    (∃ q, Fits G q ∧ relative q x y = d) ↔
      ((Linked G x y ∨ (Reached G x ∧ Reached G y)) → relative p x y = d) := by
  constructor
  · rintro ⟨q,hq,eq⟩ fix
    exact ((pathOrPins hp x y).mpr fix p q hp hq).trans eq
  intro h
  by_cases eq : relative p x y = d
  · exact ⟨p,hp,eq⟩
  have flipSign (a b : Bool) (different : a ≠ b) : (!a) = b := by
    cases a <;> cases b <;> first | rfl | contradiction
  have apart : ¬ Linked G x y := fun l => eq (h (.inl l))
  by_cases r : Reached G x
  · obtain ⟨q,f,flip⟩ := isolate hp y (fun t => eq (h (.inr ⟨r,t⟩)))
    refine ⟨q,f,?_⟩
    rw [relative,flip x,flip y,ite_eq_left (Linked.refl G y),
        ite_eq_right (fun t => apart t.symm),Bool.xor_not]
    exact flipSign _ _ eq
  obtain ⟨q,f,flip⟩ := isolate hp x r
  refine ⟨q,f,?_⟩
  rw [relative,flip x,flip y,ite_eq_left (Linked.refl G x),ite_eq_right apart,Bool.not_xor]
  exact flipSign _ _ eq

end UHM.MotiveAnchor
