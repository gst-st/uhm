import ActicaMotionPolicy
set_option autoImplicit false

/-! The order of local trials is selected by one state function for
all initial states and deadlines. The finite horizon is derived from
exhaustion of a cover, with no external clock in the feedback state. -/
namespace UHM.MotionHorizon
open BondTree MotionLaw MotionPolicy

variable {V A : Type}

private def hits {X : Type} (p : X → Bool) (xs : List X) := (xs.filter p).length

private theorem count {X : Type} {p r : X → Bool}
    (h : ∀ t, p t = true → r t = true) (xs : List X) :
    hits p xs ≤ hits r xs ∧
      (hits r xs ≤ hits p xs → ∀ t ∈ xs, r t = true → p t = true) := by
  induction xs with
  | nil => exact ⟨Nat.le_refl _,by simp⟩
  | cons a xs ih =>
    have expand (f : X → Bool) : hits f (a::xs) = hits f xs + (f a).toNat := by
      cases v : f a <;> simp [hits,v]
    rw [expand,expand]
    have cmp := h a
    have cost : (p a).toNat ≤ (r a).toNat := by
      cases u : p a <;> cases v : r a <;> simp [u,v] at cmp ⊢
    refine ⟨Nat.add_le_add ih.1 cost,?_⟩
    intro eq t ht
    rcases List.mem_cons.mp ht with rfl|m
    · cases a : p t <;> cases b : r t <;> simp [a,b] at eq ⊢ <;> omega
    exact ih.2 (by omega) t m

variable {F : A → Field V → Field V} {cs : List A} {q : Field V → Bool}

private theorem fixed {k : Nat}
    (h : ∀ x, can F cs q (k+1) x = true → can F cs q k x = true)
    (n : Nat) (x : Field V) (yes : can F cs q n x = true) : can F cs q k x = true := by
  induction n generalizing x with
  | zero => exact ready F cs q x yes _
  | succ n ih =>
    apply h
    simp only [can,Bool.or_eq_true,List.any_eq_true] at yes ⊢
    rcases yes with done|⟨a,mem,p⟩
    · exact .inl done
    exact .inr ⟨_,mem,ih _ p⟩

theorem saturation (xs : List (Field V)) (cover : ∀ x, x ∈ xs)
    (n : Nat) (x : Field V) (yes : can F cs q n x = true) :
    can F cs q xs.length x = true := by
  cases e : can F cs q xs.length x with
  | true => rfl
  | false =>
    have grow (k : Nat) (le : k ≤ xs.length) :
        hits (can F cs q k) xs < hits (can F cs q (k+1)) xs := by
      by_cases back : hits (can F cs q (k+1)) xs ≤ hits (can F cs q k) xs
      · have stop := (count (p:=can F cs q k) (r:=can F cs q (k+1))
          (fun t ok => later (Nat.le_succ k) t ok) xs).2 back
        have got := fixed (fun z => stop z (cover z)) n x yes
        exact False.elim (Bool.noConfusion (e.symm.trans (later le _ got)))
      omega
    have lower (k : Nat) (le : k ≤ xs.length+1) : k ≤ hits (can F cs q k) xs := by
      induction k with
      | zero => exact Nat.zero_le _
      | succ k ih =>
        have b := ih (by omega)
        have t := grow k (by omega)
        omega
    have bad := lower _ (Nat.le_refl _)
    exact False.elim (Nat.not_succ_le_self _ (Nat.le_trans bad (List.length_filter_le _ _)))

theorem uniform (xs : List (Field V)) (cover : ∀ x, x ∈ xs)
    (full : ∀ a, a ∈ cs) (n : Nat) (x : Field V) :
    q (Nat.repeat (policy F cs q xs.length) n x) = true ↔
      ∃ y, Trial F x y n ∧ q y = true := by
  constructor
  · exact fun e => ⟨_,MotionPolicy.record F cs q _ _ _,e⟩
  intro t
  by_cases le : n ≤ xs.length
  · exact (MotionPolicy.exact full le x).mpr t
  obtain ⟨_,⟨w,rfl,l⟩,p⟩ := t
  have good : can F cs q w.length x = true := by
    clear l
    induction w generalizing x with
    | nil => exact p
    | cons a w ih =>
      simp only [List.length_cons,can,Bool.or_eq_true,List.any_eq_true]
      exact .inr ⟨a,full a,ih _ p⟩
  have base := run (Nat.le_refl _) x (saturation xs cover _ x good)
  have extend (k : Nat) (large : xs.length ≤ k) :
      q (Nat.repeat (policy F cs q xs.length) k x) = true := by
    induction k with
    | zero => rw [Nat.eq_zero_of_le_zero large] at base ⊢; exact base
    | succ k ih =>
      by_cases short : xs.length ≤ k
      · have done := ih short
        rw [Nat.repeat,stop F cs q _ done]
        exact done
      rw [show k+1 = xs.length by omega]
      exact base
  exact extend n (by omega)

variable [DecidableEq V]

def states : List V → List (Field V)
  | [] => [fun _ => false]
  | i::vs =>
    let rest := states vs
    rest ++ rest.map (fun x j => if j = i then true else x j)

theorem size (vs : List V) : (states vs).length = 2^vs.length := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    rw [states,List.length_append,List.length_map,ih,List.length_cons,Nat.pow_succ]
    omega

private theorem supported (vs : List V) (x : Field V) (h : ∀ i, x i = true → i ∈ vs) :
    x ∈ states vs := by
  induction vs generalizing x with
  | nil =>
    have z : x = fun _ => false := by
      funext i
      cases e : x i with
      | false => rfl
      | true => exact False.elim (List.not_mem_nil (h i e))
    rw [z]
    exact List.mem_cons_self
  | cons i vs ih =>
    rw [states,List.mem_append]
    cases t : x i with
    | false =>
      exact .inl (ih x fun j e => List.mem_of_ne_of_mem
        (by rintro rfl; simp [t] at e) (h j e))
    | true =>
      let y := fun j => if j = i then false else x j
      have p : y ∈ states vs := by
        apply ih
        intro j e
        by_cases b : j = i
        · simp [y,b] at e
        exact List.mem_of_ne_of_mem b (h j (by simpa [y,b] using e))
      refine .inr (List.mem_map.mpr ⟨y,p,?_⟩)
      funext j
      by_cases b : j = i <;> simp [y,b,t]

theorem universal (vs : List V) (all : ∀ i, i ∈ vs) (full : ∀ a, a ∈ cs)
    (n : Nat) (x : Field V) :
    q (Nat.repeat (policy F cs q (2^vs.length)) n x) = true ↔
      ∃ y, Trial F x y n ∧ q y = true := by
  rw [← size vs]
  exact uniform _ (fun z => supported _ z (fun i _ => all i)) full n x

/-! The mathematical search branches on command words. Materialize the
success bit and first choice just once per state per layer instead. -/

abbrev Row (V : Type) := Bool × Field V

private def same (vs : List V) (x y : Field V) :=
  vs.all fun i => x i == y i

abbrev Layer (V : Type) := List (Field V × Row V)

private def cache (vs : List V) (g : Field V → Row V) : Layer V :=
  (states vs).map fun x => (x,g x)

/-- A miss is unreachable on the layers below by hit, for every input
when the list covers all sites. -/
def readRow (vs : List V) (rows : Layer V) (x : Field V) : Row V :=
  match rows.find? (fun row => same vs x row.1) with
  | some row => row.2
  | none => (false,x)

private theorem hit (vs : List V) (all : ∀ i, i ∈ vs) (g : Field V → Row V)
    (x : Field V) :
    ((states vs).map fun y => (y,g y)).find? (fun row => same vs x row.1) =
      some (x,g x) := by
  let rows := (states vs).map fun y => (y,g y)
  have self : (x,g x) ∈ rows :=
    List.mem_map.mpr ⟨x,supported vs x (fun i _ => all i),rfl⟩
  change rows.find? _ = _
  cases t : rows.find? (fun row => same vs x row.1) with
  | none =>
    have k := List.find?_eq_none.mp t _ self
    simp [same] at k
  | some row =>
    have mem : row ∈ rows := List.mem_of_find?_eq_some t
    obtain ⟨y,_,rfl⟩ := List.mem_map.mp mem
    have eq : same vs x y = true := List.find?_some (p:=fun row : Field V × Row V => same vs x row.1) t
    have e : x = y := funext fun i => eq_of_beq (List.all_eq_true.mp eq i (all i))
    rw [e]

variable (F : A → Field V → Field V) (cs : List A) (q : Field V → Bool)

def table (vs : List V) : Nat → Layer V
  | 0 => cache vs (fun x => (q x,x))
  | n+1 =>
    let old := table vs n
    cache vs fun x =>
      let row := readRow vs old x
      if row.1 then row
      else match cs.find? (fun a => (readRow vs old (F a x)).1) with
        | none => (false,x)
        | some a => (true,F a x)

theorem table_exact (vs : List V) (all : ∀ i, i ∈ vs) (n : Nat) (x : Field V) :
    readRow vs (table F cs q vs n) x = (can F cs q n x,policy F cs q n x) := by
  have cached (g : Field V → Row V) (z : Field V) : readRow vs (cache vs g) z = g z := by
    unfold readRow cache
    simp only [hit vs all]
  induction n generalizing x with
  | zero => exact cached _ _
  | succ n ih =>
    simp only [table,cached,ih,policy]
    cases old : can F cs q n x with
    | true =>
      rw [later (Nat.le_succ n) x old]
      simp
    | false =>
      have fail : q x = false := by
        cases z : q x with
        | false => rfl
        | true => exact False.elim (Bool.noConfusion (old.symm.trans (ready F cs q x z n)))
      simp only [can,fail,Bool.false_or,Bool.false_eq_true,ite_false]
      cases choice : cs.find? (fun a => can F cs q n (F a x)) with
      | none =>
        have no : (cs.any fun a => can F cs q n (F a x)) = false := by
          rw [List.any_eq_false]
          exact List.find?_eq_none.mp choice
        rw [no]
      | some a =>
        have yes : (cs.any fun i => can F cs q n (F i x)) = true :=
          List.any_eq_true.mpr ⟨a,List.mem_of_find?_eq_some choice,List.find?_some (p:=fun j => can F cs q n (F j x)) choice⟩
        rw [yes]

def feedback (vs : List V) : Field V → Field V :=
  let rows := table F cs q vs (2^vs.length)
  fun x => (readRow vs rows x).2

theorem choice (vs : List V) (all : ∀ i, i ∈ vs) :
    feedback F cs q vs = policy F cs q (2^vs.length) := by
  funext x
  exact congrArg Prod.snd (table_exact F cs q vs all _ _)

end UHM.MotionHorizon
