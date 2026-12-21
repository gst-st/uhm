import ActicaLocalActivation
set_option autoImplicit false

/-! No preference between rival transfers is postulated. A command can
only exchange its two sites or leave them alone. Its response in an empty
surrounding is tested on the two singleton preparations. -/
namespace UHM.ControlBit
open BondTree ContactField SingleContact

variable {V : Type} {K : Field V → Bool} {F : Field V → Field V} {e : Edge V}

def Down (K : Field V → Bool) :=
  ∀ x y, Below x y → K y = true → K x = true

def Safe (K : Field V → Bool) (F : Field V → Field V) :=
  ∀ x, K x = true → K (F x) = true

def Outside (e : Edge V) (k : V) := k ≠ e.1 ∧ k ≠ e.2

variable [DecidableEq V]

def Local (e : Edge V) (F : Field V → Field V) :=
  ∀ x, F x = x ∨ F x = exchange e x

def Starts (e : Edge V) (F : Field V → Field V) :=
  F (atom e.1) = exchange e (atom e.1) ∧ F (atom e.2) = exchange e (atom e.2)

def Barrier (K : Field V → Bool) (e : Edge V) :=
  ∃ x, K x = true ∧ K (exchange e x) = false

/-- In both trials the pair has identical, unequal endpoints. Adding
one mark outside the pair blocks the transfer and the mark is retained. -/
def Switch (K : Field V → Bool) (e : Edge V) (F : Field V → Field V)
    (x : Field V) (k : V) :=
  Outside e k ∧ x k = false ∧ x e.1 ≠ x e.2 ∧ K x = true ∧ K (toggle x k) = true ∧
    F x = exchange e x ∧ F (toggle x k) = toggle x k

theorem outside {k : V} (h : Outside e k) (x : Field V) : exchange e x k = x k := by
  simp [exchange,h.1,h.2]

theorem apart (x : Field V) (k : V) (h : Outside e k) :
    exchange e (toggle x k) = toggle (exchange e x) k := by
  funext i
  by_cases a : i = k
  · subst i; simp [outside h,toggle]
  by_cases b : i = e.1
  · subst i; simp [toggle,a,Ne.symm h.2]
  by_cases c : i = e.2
  · subst i; simp [toggle,a,Ne.symm h.1]
  simp [exchange,a,b,c,toggle]

theorem different {x : Field V} (h : x e.1 ≠ x e.2) : exchange e x ≠ x := by
  intro eq
  exact h ((congrFun eq e.1).symm.trans (exchange_left _ _))

private theorem descend (down : Down K) (loc : Local e F) (start : Starts e F)
    (vs : List V) (x : Field V) (ok : K x = true) (diff : x e.1 ≠ x e.2)
    (rest : ∀ j, Outside e j → x j = true → j ∈ vs) (stuck : F x = x) :
    ∃ z k, Switch K e F z k := by
  induction vs generalizing x with
  | nil =>
    have singleton (i : V) (on : x i = true) : x = atom i := by
      funext j
      by_cases eq : j = i
      · simp [atom,eq,on]
      have no : x j = false := by
        cases t : x j with
        | false => rfl
        | true =>
          have ends (a : V) (p : x a = true) : a = e.1 ∨ a = e.2 := by
            by_cases l : a = e.1
            · exact .inl l
            by_cases r : a = e.2
            · exact .inr r
            exact False.elim (List.not_mem_nil (rest a ⟨l,r⟩ p))
          rcases ends i on with u|u <;> rcases ends j t with v|v
          · exact False.elim (eq (v.trans u.symm))
          · exact False.elim (diff ((u ▸ on : x e.1 = true).trans (v ▸ t : x e.2 = true).symm))
          · exact False.elim (diff ((v ▸ t : x e.1 = true).trans (u ▸ on : x e.2 = true).symm))
          · exact False.elim (eq (v.trans u.symm))
      simp [atom,eq,no]
    have go : F x = exchange e x := by
      cases a : x e.1 with
      | true => rw [singleton e.1 a]; exact start.1
      | false =>
        have b : x e.2 = true := by cases t : x e.2 <;> simp_all
        rw [singleton e.2 b]; exact start.2
    exact False.elim (different diff (go.symm.trans stuck))
  | cons k vs ih =>
    have skip (h : Outside e k → x k = true → False) : ∃ z j, Switch K e F z j := by
      apply ih x ok diff _ stuck
      intro j u v
      exact List.mem_of_ne_of_mem (by rintro rfl; exact h u v) (rest j u v)
    by_cases edge : k = e.1
    · exact skip fun out _ => out.1 edge
    by_cases right : k = e.2
    · exact skip fun out _ => out.2 right
    cases t : x k with
    | false => exact skip fun _ on => Bool.noConfusion (t.symm.trans on)
    | true =>
      let z := toggle x k
      have off : z k = false := by simp [z,toggle,t]
      have less : Below z x := by
        intro j hj
        by_cases a : j = k
        · rw [a,t]
        simpa [z,toggle,a] using hj
      have valid := down z x less ok
      have unequal : z e.1 ≠ z e.2 := by
        simpa [z,toggle,Ne.symm edge,Ne.symm right] using diff
      rcases loc z with wait|go
      · apply ih z valid unequal _ wait
        intro j u v
        exact List.mem_of_ne_of_mem (by rintro rfl; simp [off] at v) (rest j u (less j v))
      have back : toggle z k = x := twice _ _
      exact ⟨z,k,⟨edge,right⟩,off,unequal,valid,back.symm ▸ ok,go,by rw [back,stuck]⟩

theorem forced (vs : List V) (all : ∀ i, i ∈ vs) (down : Down K)
    (loc : Local e F) (safe : Safe K F) (start : Starts e F) (bad : Barrier K e) :
    ∃ x k, Switch K e F x k := by
  obtain ⟨x,ok,no⟩ := bad
  have ne : x e.1 ≠ x e.2 := by
    intro eq
    rw [exchange_fixed eq,ok] at no
    contradiction
  apply descend down loc start vs x ok ne (fun j _ _ => all j)
  rcases loc x with wait|go
  · exact wait
  have yes := safe x ok
  rw [go,no] at yes
  contradiction

theorem response {x : Field V} {k : V} (h : Switch K e F x k) :
    F x k = false ∧ F (toggle x k) k = true ∧
    (F x e.1 = x e.2 ∧ F x e.2 = x e.1) ∧
    (F (toggle x k) e.1 = x e.1 ∧ F (toggle x k) e.2 = x e.2) ∧
    ¬ SingleContact.Monotone F := by
  obtain ⟨u,off,ne,_,_,go,stay⟩ := h
  have p : F (toggle x k) e.1 = x e.1 := by rw [stay]; simp [toggle,Ne.symm u.1]
  have q : F (toggle x k) e.2 = x e.2 := by rw [stay]; simp [toggle,Ne.symm u.2]
  refine ⟨?_,by simp [stay,toggle,off],by simp [go],⟨p,q⟩,?_⟩
  · rw [go,outside u,off]
  intro m
  have le : Below x (toggle x k) := by
    intro j t
    by_cases b : j = k
    · subst j; simp [off] at t
    simp [toggle,b,t]
  have g := m x (toggle x k) le
  cases a : x e.1 with
  | true => exact ne (a.trans (q.symm.trans (g _ (by rw [go,exchange_right,a]))).symm)
  | false =>
    have b : x e.2 = true := by cases t : x e.2 <;> simp_all
    exact ne ((p.symm.trans (g _ (by rw [go,exchange_left,b]))).trans b.symm)

end UHM.ControlBit
