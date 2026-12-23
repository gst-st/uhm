import ActicaSwitchControl
import ActicaBell
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open ObservableMetric ActicaBell

/-- All outputs belong to the same actual evaluation of the source.
The only finite tests here are on the switches (for a finite alphabet).
The dynamics of the port must independently satisfy Laws on its orbit. -/
theorem sourceLaw (G : Actica13Sig) (eval : SatA4 G) (marks : A → G.C.Obj)
    (read : G.C.Obj → Int) (o : G.C.Obj)
    (law : Laws (declared G marks read o))
    (l : SwitchTest (actual G marks read o).read s)
    (r : SwitchTest (actual G marks read o).read t) :
    let lab := actual G marks read o
    let f := lab.read
    (Independent f s t ↔ Quarter f s t) ∧
    (Disk f s t ↔ Independent f s t) ∧
    (Independent f s t → ∀ x, 0 < sq f x →
      let u := wire s (wire t x)
      let v := wire t (wire s x)
      separation f u v = 4 * sq f x ∧
      ¬ Equivalent lab.system (run lab.system u o) (run lab.system v o) ∧
      (∀ z, ¬ (sq f (u ++ z) < sq f u ∧ sq f (v ++ z) < sq f v)) ∧
      (∀ w ∈ [u,v], Equivalent lab.system (run lab.system (loop f u v w) o) o) ∧
      (∀ (I : Type) (p : I → List A), (Equivalent (reader f p) u v ↔ Blind f p u) ∧
        (Steer f p u v ↔ ∃ i, effect f u (p i) ≠ 0))) := by
  rw [transfer G eval] at law
  let lab := actual G marks read o
  have h := derive lab law
  refine ⟨(orderIff h l r).trans (quarterIff h l r),diskIff h l r,?_⟩
  intro m x pos
  let u := wire s (wire t x)
  let v := wire t (wire s x)
  have e : Antipodes lab.read u v := (orderIff h l r).mp m x
  have nz : 0 < sq lab.read u := by
    unfold u
    rw [size h l,size h r]
    exact pos
  have dis := gap h l r m x
  obtain ⟨_,_,a,b⟩ := close h e nz
  refine ⟨dis,?_,impossible h e,?_,fun _ p => ⟨blindIff h e p,steerIff h e nz p⟩⟩
  · intro same
    have zero := (lab.separationIff h u v).mpr same
    rw [dis] at zero
    change 0 < sq lab.read x at pos
    omega
  · intro w mem
    apply (lab.future (loop lab.read u v w) []).mpr
    rcases List.mem_cons.mp mem with rfl|one
    · exact a
    rw [List.mem_singleton.mp one]
    exact b

/-- For the complete dynamics, any proposed first-person attribution
requires invariance on the classes of the declared port. Its interpretation
is not determined by this condition. -/
theorem attribution {I R : Type} (port : I → List A) (label : List A → R) :
    (∃ d : Quot (Equivalent (reader q port)) → R,
      ∀ w, d (Quot.mk _ w) = label w) ↔
      ∀ u v, (∀ z : List I, sq q (u ++ z.flatMap port) = sq q (v ++ z.flatMap port)) →
        label u = label v := by
  rw [ActionAccess.finiteProbeCriterion]
  simp only [appendProbes]
  exact ⟨fun h u v m => h u v (fun _ z => m z),fun h u v m => h u v (m ())⟩

theorem silent {I : Type} (port : I → List A) :
    ¬ ∃ d : Quot (Equivalent (ActionAccess.silentExtension (reader q port))) → Bool,
      ∀ w, d (Quot.mk _ w) = w.2 := ActionAccess.noHiddenDecoder _ []

end UHM.Switch
