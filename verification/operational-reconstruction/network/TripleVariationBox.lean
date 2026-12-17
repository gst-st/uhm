import TripleSchurBox

/-! Exact field interpretation of the variation and joint assembly in
TripleEnclosure. Each input derivative is enclosed before contraction.
The proof distinguishes direct, inactive-solve and penalty terms. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Variation
open Lean.Grind Semiring CommRing AddCommGroup
attribute [local instance] Ring.intCast

variable {F : Type} [Field F] {m n k l : Nat}

def mm (a : Dense m k F) (b : Dense k n F) : Dense m n F :=
  fun i j => total fun t => a i t*b t j
def tp (a : Dense m n F) : Dense n m F := fun i j => a j i
def dot (a b : Dense m n F) := total fun i => total fun j => a i j*b i j
def cut (a : Dense 28 n F) : Dense 26 n F := fun i j => a (lift2 i) j

/-- The second derivative already acts on the two projected columns Z. -/
structure Data (F : Type) where
  v : Dense 21 28 F
  d : Fin 6 → Dense 21 28 F
  dd : Fin 6 → Fin 6 → Dense 21 2 F

def firstTerm (P : Data F) (T : Dense 28 2 F) (i : Fin 6) : Dense 28 2 F :=
  fun j k => (mm (tp (P.d i)) (mm P.v T) j k + mm (tp P.v) (mm (P.d i) T) j k) *
    ((500000 : Int) : F)

def secondTerm (P : Data F) (T : Dense 28 2 F) (D : Dense 2 2 F) : Dense 6 6 F :=
  fun i j => (dot (P.dd i j) (mm (mm P.v T) D) +
    dot (mm (mm (P.d i) T) D) (mm (P.d j) T)) * ((1000000 : Int) : F)

variable [LE F]

def Family (a : Vector (Mat m n) l) (A : Fin l → Dense m n F) :=
  ∀ i : Fin l, Boxes a[i] (A i)

structure Covers (p : Shot) (z : Mat 35 2) (P : Data F) : Prop where
  value : Boxes p.v P.v
  derivative : ∀ i : Fin 6, Boxes p.d[i] (P.d i)
  mixed : ∀ i j : Fin 6, Boxes (act p.table (fun t => t.dd[i][j]) z) (P.dd i j)

structure Sound (a : Variation) (P : Data F) (T : Dense 28 2 F) (D : Dense 2 2 F) : Prop where
  firstBox : Family a.first (firstTerm P T)
  secondBox : Boxes a.second (secondTerm P T D)

private theorem family_ofFn {f : Fin l → Mat m n} {g : Fin l → Dense m n F}
    (h : ∀ i, Boxes (f i) (g i)) : Family (Vector.ofFn f) g := by
  intro i
  change Boxes (Vector.ofFn f)[i.val] (g i)
  rw [vector_lookup]
  exact h i

private theorem family_map {a : Vector (Mat m n) l} {A : Fin l → Dense m n F}
    {r s : Nat} {f : Mat m n → Mat r s} {g : Dense m n F → Dense r s F}
    (h : Family a A) (ok : ∀ b B, Boxes b B → Boxes (f b) (g B)) :
    Family (a.map f) (fun i => g (A i)) := by
  intro i
  change Boxes (a.map f)[i.val] _
  rw [Vector.getElem_map]
  exact ok _ _ (h i)

private theorem family_trim {a : Vector (Mat 28 n) l} {A : Fin l → Dense 28 n F}
    (h : Family a A) : Family (a.map trim) (fun i => cut (A i)) :=
  family_map (g := cut) h fun _ _ e => boxes_make fun i j => e (lift2 i) j

variable [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

private theorem family_right {a : Vector (Mat m k) l} {A : Fin l → Dense m k F}
    {b : Mat k n} {B : Dense k n F} (ha : Family a A) (hb : Boxes b B) :
    Family (a.map fun x => mul x b) (fun i => mm (A i) B) :=
  family_map (g := fun x => mm x B) ha fun _ _ e => e.mul hb

private theorem family_left {b : Vector (Mat k n) l} {B : Fin l → Dense k n F}
    {a : Mat m k} {A : Dense m k F} (ha : Boxes a A) (hb : Family b B) :
    Family (b.map fun x => mul a x) (fun i => mm A (B i)) :=
  family_map (g := mm A) hb fun _ _ e => ha.mul e

theorem vary_sound {p : Shot} {t : Mat 28 2} {z : Mat 35 2} {dual : Mat 2 2}
    {P : Data F} {T : Dense 28 2 F} {D : Dense 2 2 F}
    (hp : Covers p z P) (ht : Boxes t T) (hd : Boxes dual D) :
    Sound (vary p t z dual) P T D := by
  have vt := hp.value.mul ht
  have dt := family_right (a := p.d) (A := P.d) hp.derivative ht
  constructor
  · apply family_ofFn
    intro i
    exact (((hp.derivative i).tr.mul vt).plus (hp.value.tr.mul (dt i))).times 500000
  · apply boxes_make
    intro i j
    exact (((hp.mixed i j).prod (vt.mul hd)).add (((dt i).mul hd).prod (dt j))).times 1000000

def multiplier (a b : F) : Dense 2 2 F := fun i j =>
  if i.val = 0 then (if j.val = 0 then a else b) else (if j.val = 0 then b else 1-a)

def rawMultiplier (y : Vector B 15) : Mat 2 2 :=
  #[#[y[13],y[14]].toVector,#[y[14],(1 : B)-y[13]].toVector].toVector

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem multiplier_box {y : Vector B 15} {a b : F}
    (ha : y[13].Encloses a) (hb : y[14].Encloses b) :
    Boxes (rawMultiplier y) (multiplier a b) := by
  intro i j
  have two (v : Fin 2) : v = 0 ∨ v = 1 := by omega
  rcases two i with rfl|rfl <;> rcases two j with rfl|rfl
  · exact ha
  · exact hb
  · exact hb
  · exact one_box.sub ha

def effective (a b : F) (s : Dense 2 2 F) (penalty : Int) : Dense 2 2 F :=
  fun i j => multiplier a b i j - s i j * (penalty : F)

def gradients (P Q : Data F) (W : Dense 35 28 F) (T : Dense 28 2 F)
    (i : Fin 13) : Dense 28 2 F :=
  if h : i.val < 6 then firstTerm P T ⟨i.val,h⟩
  else if h' : i.val < 12 then firstTerm Q T ⟨i.val-6,by omega⟩
  else fun k l => mm (mm (tp W) W) T k l * ((-1 : Int) : F)

def direct (P Q : Data F) (T : Dense 28 2 F) (D : Dense 2 2 F)
    (i : Fin 12) (j : Fin 13) : F :=
  if h : i.val < 6 ∧ j.val < 6 then
    secondTerm P T D ⟨i.val,h.1⟩ ⟨j.val,h.2⟩
  else if h' : i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12 then
    secondTerm Q T D ⟨i.val-6,by omega⟩ ⟨j.val-6,by omega⟩
  else 0

def schurDerivative (gt : Fin 13 → Dense 28 2 F) (T : Dense 28 2 F)
    (i : Fin 13) : Dense 2 2 F := mm (tp T) (gt i)

def correction (gt : Fin 13 → Dense 28 2 F) (X : Dense 26 26 F) (D : Dense 2 2 F)
    (i : Fin 12) (j : Fin 13) : F :=
  dot (mm (cut (gt i.castSucc)) D) (mm X (cut (gt j))) * ((2:Int):F)

def derivativeBlock (P Q : Data F) (T : Dense 28 2 F) (D : Dense 2 2 F)
    (gt : Fin 13 → Dense 28 2 F) (X : Dense 26 26 F) : Dense 12 13 F :=
  fun i j => direct P Q T D i j - correction gt X D i j

def hessian (ds : Fin 13 → Dense 2 2 F) (h : Dense 12 13 F) (penalty : Int) :
    Dense 12 12 F := fun i j =>
  let x := ds i.castSucc
  let y := ds j.castSucc
  let c := x 0 0*y 0 0 + x 0 1*y 0 1*((2:Int):F) + x 1 1*y 1 1
  h i j.castSucc - c*(penalty:F)

def read3 (s : Dense 2 2 F) (i : Nat) : F :=
  if i = 0 then s 0 0 else if i = 1 then s 0 1 else s 1 1

def residual (S : Dense 2 2 F) (ds : Fin 13 → Dense 2 2 F) (D : Dense 2 2 F) :
    Dense 15 1 F := fun i _ =>
  if h : i.val < 3 then read3 S i.val else dot (ds ⟨i.val-3,by omega⟩) D

def jacobian (ds : Fin 13 → Dense 2 2 F) (h : Dense 12 13 F) : Dense 15 15 F :=
  fun i j =>
  if hi : i.val < 3 then
    if hj : j.val < 13 then read3 (ds ⟨j.val,hj⟩) i.val else 0
  else if hj : j.val < 13 then h ⟨i.val-3,by omega⟩ ⟨j.val,hj⟩
  else
    let v := ds ⟨i.val-3,by omega⟩
    if j.val = 13 then v 0 0 - v 1 1 else v 0 1 * ((2:Int):F)

private theorem gradients_box {a b : Variation} {w : Mat 35 28} {t : Mat 28 2}
    {P Q : Data F} {T : Dense 28 2 F} {D : Dense 2 2 F} {W : Dense 35 28 F}
    (ha : Sound a P T D) (hb : Sound b Q T D) (hw : Boxes w W) (ht : Boxes t T) :
    Family (Vector.ofFn fun i : Fin 13 =>
      if _h : i.val < 6 then a.first[i.val]
      else if _h : i.val < 12 then b.first[i.val-6]
      else times (mul (mul (tr w) w) t) (-1)) (gradients P Q W T) := by
  apply family_ofFn
  intro i
  unfold gradients
  by_cases p : i.val < 6
  · rw [dite_eq_left p, dite_eq_left p]
    exact ha.firstBox ⟨i.val,p⟩
  rw [dite_eq_right p, dite_eq_right p]
  by_cases q : i.val < 12
  · rw [dite_eq_left q, dite_eq_left q]
    exact hb.firstBox ⟨i.val-6,by omega⟩
  rw [dite_eq_right q, dite_eq_right q]
  exact ((hw.tr.mul hw).mul ht).times (-1)


private theorem block_box {a b : Variation} {gt : Vector (Mat 28 2) 13}
    {inv : Mat 26 26} {dual : Mat 2 2}
    {P Q : Data F} {T : Dense 28 2 F} {D : Dense 2 2 F} {X : Dense 26 26 F}
    {GT : Fin 13 → Dense 28 2 F}
    (ha : Sound a P T D) (hb : Sound b Q T D) (hg : Family gt GT)
    (hx : Boxes inv X) (hd : Boxes dual D) :
    let u := gt.map trim
    let vi := u.map fun x => mul inv x
    let uy := u.map fun x => mul x dual
    Boxes (make fun (i : Fin 12) (j : Fin 13) =>
      let v := if _h : i.val < 6 ∧ j.val < 6 then a.second[i.val][j.val]
        else if _h : i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12 then b.second[i.val-6][j.val-6] else 0
      v - (prod uy[i.val] vi[j]).times 2) (derivativeBlock P Q T D GT X) := by
  have hv := family_left hx (family_trim hg)
  have hu := family_right (family_trim hg) hd
  apply boxes_make
  intro i j
  unfold derivativeBlock
  apply B.Encloses.sub
  · unfold direct
    by_cases p : i.val < 6 ∧ j.val < 6
    · rw [dite_eq_left p, dite_eq_left p]
      exact ha.secondBox ⟨i.val,p.1⟩ ⟨j.val,p.2⟩
    rw [dite_eq_right p, dite_eq_right p]
    by_cases q : i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12
    · rw [dite_eq_left q, dite_eq_left q]
      exact hb.secondBox ⟨i.val-6,by omega⟩ ⟨j.val-6,by omega⟩
    rw [dite_eq_right q, dite_eq_right q]
    exact zero_box
  · exact ((hu i.castSucc).prod (hv j)).times 2

private theorem hessian_box {ds : Vector (Mat 2 2) 13} {h : Mat 12 13}
    {DS : Fin 13 → Dense 2 2 F} {H : Dense 12 13 F}
    (hd : Family ds DS) (hh : Boxes h H) (penalty : Int) :
    Boxes (make fun (i j : Fin 12) =>
      let x := ds[i.val]
      let y := ds[j.val]
      let c := x[0][0]*y[0][0] + (x[0][1]*y[0][1]).times 2 + x[1][1]*y[1][1]
      h[i][j.val] - c.times penalty) (hessian DS H penalty) := by
  apply boxes_make
  intro i j
  have x := hd i.castSucc
  have y := hd j.castSucc
  have c := (((x 0 0).mul (y 0 0)).add (((x 0 1).mul (y 0 1)).times 2)).add
    ((x 1 1).mul (y 1 1))
  exact (hh i j.castSucc).sub (c.times penalty)

private def sample (u : Mat 2 2) (i : Nat) :=
  if i = 0 then u[0][0] else if i = 1 then u[0][1] else u[1][1]

omit [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem sample_box {s : Mat 2 2} {S : Dense 2 2 F} (hs : Boxes s S) (i : Nat) :
    (sample s i).Encloses (read3 S i) := by
  unfold sample read3
  by_cases a : i = 0
  · rw [ite_eq_left a, ite_eq_left a]
    exact hs 0 0
  rw [ite_eq_right a, ite_eq_right a]
  by_cases b : i = 1
  · rw [ite_eq_left b, ite_eq_left b]
    exact hs 0 1
  rw [ite_eq_right b, ite_eq_right b]
  exact hs 1 1

private theorem residual_box {s dual : Mat 2 2} {ds : Vector (Mat 2 2) 13}
    {S D : Dense 2 2 F} {DS : Fin 13 → Dense 2 2 F}
    (hs : Boxes s S) (hd : Family ds DS) (hy : Boxes dual D) :
    Boxes (make fun (i : Fin 15) (_ : Fin 1) =>
      if _h : i.val < 3 then sample s i else prod ds[i.val-3] dual) (residual S DS D) := by
  apply boxes_make
  intro i _
  unfold residual
  by_cases p : i.val < 3
  · rw [dite_eq_left p,dite_eq_left p]
    exact sample_box hs _
  rw [dite_eq_right p,dite_eq_right p]
  exact (hd ⟨i.val-3,by omega⟩).prod hy

private theorem jacobian_box {ds : Vector (Mat 2 2) 13} {h : Mat 12 13}
    {DS : Fin 13 → Dense 2 2 F} {H : Dense 12 13 F}
    (hd : Family ds DS) (hh : Boxes h H) :
    Boxes (make fun (i j : Fin 15) =>
      if _h : i.val < 3 then
        if _k : j.val < 13 then sample ds[j.val] i else 0
      else if _k : j.val < 13 then h[i.val-3][j.val]
      else
        let v := ds[i.val-3]
        if j.val = 13 then v[0][0]-v[1][1] else v[0][1].times 2)
      (jacobian DS H) := by
  apply boxes_make
  intro i j
  unfold jacobian
  by_cases p : i.val < 3
  · rw [dite_eq_left p,dite_eq_left p]
    by_cases k : j.val < 13
    · rw [dite_eq_left k,dite_eq_left k]
      exact sample_box (hd ⟨j.val,k⟩) _
    rw [dite_eq_right k,dite_eq_right k]
    exact zero_box
  rw [dite_eq_right p,dite_eq_right p]
  by_cases k : j.val < 13
  · rw [dite_eq_left k,dite_eq_left k]
    exact hh ⟨i.val-3,by omega⟩ ⟨j.val,k⟩
  rw [dite_eq_right k,dite_eq_right k]
  have hs := hd ⟨i.val-3,by omega⟩
  by_cases last : j.val = 13
  · rw [ite_eq_left last, ite_eq_left last]
    exact (hs 0 0).sub (hs 1 1)
  rw [ite_eq_right last, ite_eq_right last]
  exact (hs 0 1).times 2


def shotAt (w : Mat 35 28) (y : Vector B 15) (last : Bool) : Shot :=
  shot (primal y last) w

def sourceGram (w : Mat 35 28) (y : Vector B 15) :=
  gram w (shotAt w y false) (shotAt w y true) y[12]

def projectedFrame (w : Mat 35 28) (y : Vector B 15) :=
  mul w (basis (sourceGram w y)).1

/-- All entries consumed by the root, contraction and curvature tests.
The Jacobian is used at zero penalty. The regional test consumes the
Hessian at the supplied penalty. -/
structure Assembly (out : Result) (P Q : Data F) (W : Dense 35 28 F) (T : Dense 28 2 F)
    (X : Dense 26 26 F) (S D : Dense 2 2 F) (penalty : Int) : Prop where
  residualBox : Boxes out.residual (residual S (schurDerivative (gradients P Q W T) T) D)
  jacobianBox : Boxes out.jac (jacobian (schurDerivative (gradients P Q W T) T)
    (derivativeBlock P Q T D (gradients P Q W T) X))
  hessianBox : Boxes out.hessian (hessian (schurDerivative (gradients P Q W T) T)
    (derivativeBlock P Q T D (gradients P Q W T) X) penalty)

theorem system_sound {w : Mat 35 28} {y : Vector B 15} {W : Dense 35 28 F}
    {G : Dense 28 28 F} {X : Dense 26 26 F} {P Q : Data F} {a b : F}
    (hw : Boxes w W) (cert : Schur.Certificate (sourceGram w y) G X)
    (hp : Covers (shotAt w y false) (projectedFrame w y) P)
    (hq : Covers (shotAt w y true) (projectedFrame w y) Q)
    (ha : y[13].Encloses a) (hb : y[14].Encloses b) (penalty : Int) :
    Assembly (system w y penalty) P Q W (Schur.graph G X) X (Schur.complement G X)
      (effective a b (Schur.complement G X) penalty) penalty := by
  have hd := (multiplier_box ha hb).minus (cert.schurBox.times penalty)
  have one := vary_sound hp cert.graphBox hd
  have two := vary_sound hq cert.graphBox hd
  have gt := gradients_box one two hw cert.graphBox
  have ds := family_left cert.graphBox.tr gt
  have h := block_box one two gt cert.inverseBox hd
  exact ⟨residual_box cert.schurBox ds hd, jacobian_box ds h, hessian_box ds h penalty⟩

end UHM.Triples.Enclosure.Variation
