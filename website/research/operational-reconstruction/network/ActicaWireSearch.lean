import ActicaWireSurvey
import ActicaReach
import ActicaAutonomy
set_option autoImplicit false

/-! Finite search with no access to the port fields at selection time.
Zero digits terminate words. The digit base is determined by the
primitive alphabet. No array of candidate words is materialized. -/
namespace OperationalNetwork.Actica.Wire
open Autonomy
variable {I P K A B : Type} (ports : List P)

def digits : Nat → Nat → List P
  | 0,_ => []
  | n+1,k =>
    match k % (ports.length+1) with
    | 0 => []
    | i+1 =>
      match ports[i]? with
      | none => []
      | some p => p :: digits n (k / (ports.length+1))

def period (n : Nat) := (ports.length+1)^n
def word (n k : Nat) := digits ports n (k % period ports n)

theorem codes (all : ∀ p, p ∈ ports) (n : Nat) (w : List P) (small : w.length ≤ n) :
    ∃ k < period ports n, digits ports n k = w := by
  induction n generalizing w with
  | zero =>
    have empty := List.eq_nil_of_length_eq_zero (by omega : w.length = 0)
    exact ⟨0,by simp [period],empty.symm⟩
  | succ n ih =>
    cases w with
    | nil => exact ⟨0,Nat.pow_pos (Nat.zero_lt_succ _),by simp [digits]⟩
    | cons p w =>
      obtain ⟨i,lt,eq⟩ := List.mem_iff_getElem.mp (all p)
      have atI := List.getElem?_eq_some_iff.mpr ⟨lt,eq⟩
      obtain ⟨k,b,e⟩ := ih w (Nat.le_of_succ_le_succ small)
      have low : i+1 < ports.length+1 := Nat.succ_lt_succ lt
      refine ⟨i+1+(ports.length+1)*k,?_,?_⟩
      · have bound := Nat.mul_le_mul_left (ports.length+1) (show k+1 ≤ period ports n from b)
        rw [Nat.mul_succ] at bound
        unfold period at *
        rw [Nat.pow_succ,Nat.mul_comm (_^n)]
        omega
      · rw [digits,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt low]
        simp only [atI,
          Nat.add_mul_div_left _ _ (Nat.zero_lt_succ _),Nat.div_eq_of_lt low,Nat.zero_add,e]

theorem hits (all : ∀ p, p ∈ ports) (n : Nat) (w : List P) (small : w.length ≤ n)
    (c : Nat) : ∃ j < period ports n, word ports n (c+j) = w := by
  obtain ⟨k,lt,d⟩ := codes ports all n w small
  let t := period ports n
  have lo := Nat.mod_lt c (show 0 < t from Nat.lt_of_le_of_lt (Nat.zero_le _) lt)
  have rem (j : Nat) : (c+j)%t = (c%t+j)%t := by simp
  change k < t at lt
  by_cases a : c%t ≤ k
  · refine ⟨k-c%t,by omega,?_⟩
    unfold word
    rw [rem,Nat.add_sub_of_le a,Nat.mod_eq_of_lt lt,d]
  · refine ⟨t+k-c%t,by omega,?_⟩
    unfold word
    rw [rem,Nat.add_sub_of_le (by omega : c%t ≤ t+k),Nat.add_mod_left,Nat.mod_eq_of_lt lt,d]

variable (G : Arena K) (port : P → I → K)

def Covers (n : Nat) := ∀ i, ∃ w, w.length ≤ n ∧ Selects G port i w

theorem complete [DecidableEq (I → K)] (fields : List (I → K)) (all : ∀ x, x ∈ fields) :
    Full G port ↔ Covers G port (fields.length-1) := by
  constructor
  · intro yes i
    obtain ⟨w,ok⟩ := yes i
    obtain ⟨v,short,eq⟩ := Bond.shortenStrict all (origin G) (send G port) w
    change pattern G port v = pattern G port w at eq
    exact ⟨v,by omega,fun j => by rw [eq]; exact ok j⟩
  intro yes i
  obtain ⟨w,_,ok⟩ := yes i
  exact ⟨w,ok⟩

theorem closureIff [DecidableEq (I → K)] (fields : List (I → K)) (all : ∀ x, x ∈ fields)
    (listed : ∀ p, p ∈ ports) :
    Full G port ↔ ∀ i, ∃ v ∈ Bond.cloud fields ports (origin G) (send G port),
      ∀ j, v j ≠ G.e ↔ j = i := by
  simp only [Bond.cloudIff all listed]
  constructor
  · intro yes i
    obtain ⟨w,ok⟩ := yes i
    exact ⟨_,⟨w,rfl⟩,ok⟩
  intro yes i
  obtain ⟨_,⟨w,rfl⟩,ok⟩ := yes i
  exact ⟨w,ok⟩

/- The monitor sees only the before/after observations. No candidate
is trusted because it happens to be stored at the start. -/
variable [DecidableEq A] [DecidableEq B] [DecidableEq K] [DecidableEq I]
  (D : Arena A) (f : A → B) (sites : List I) (n : Nat)

def trusted (z : I → A) (c : I → Nat) (i : I) :=
  accept G port D f sites i (word ports n (c i)) z

def learn (z : I → A) (c : I → Nat) (i : I) :=
  if trusted ports G port D f sites n z c i then c i else c i+1

def Linked (c : I → Nat) := ∀ i, Selects G port i (word ports n (c i))

omit [DecidableEq A] [DecidableEq B] [DecidableEq K] [DecidableEq I] in
theorem wordLength (k : Nat) : (digits ports n k).length ≤ n := by
  induction n generalizing k with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [digits]
    split
    · exact Nat.zero_le _
    split
    · exact Nat.zero_le _
    · exact Nat.succ_le_succ (ih _)

variable (listed : ∀ p, p ∈ ports) (all : ∀ i, i ∈ sites) (h : Contrast f)
local notation "R" => learn ports G port D f sites n
local notation "T" => trusted ports G port D f sites n
include all h

theorem fixed (z : I → A) (c : I → Nat) :
    R z c = c ↔ Linked ports G port n c := by
  have ok (i : I) : T z c i = true ↔ Selects G port i (word ports n (c i)) :=
    acceptIff G port D f sites all h _ _ _
  constructor
  · intro eq i
    have stable := congrFun eq i
    unfold learn at stable
    split at stable
    · exact (ok i).mp (by assumption)
    · exact False.elim (Nat.succ_ne_self _ stable)
  intro works
  funext i
  simp only [learn,(ok i).mpr (works i),↓reduceIte]

omit all h in
theorem retains (z : I → A) (c : I → Nat) (i : I)
    (ok : T z c i = true) (l : Nat) : T z (run (R z) l c) i = true := by
  induction l with
  | zero => exact ok
  | succ l ih =>
    rw [append]
    change T z (R z (run (R z) l c)) i = true
    unfold trusted at *
    simp only [learn,trusted,ih,↓reduceIte]

include listed in
theorem settles (z : I → A) (c : I → Nat) (cover : Covers G port n) :
    Linked ports G port n (run (R z) (period ports n) c) := by
  intro i
  obtain ⟨w,size,works⟩ := cover i
  obtain ⟨j,lt,eq⟩ := hits ports listed n w size (c i)
  have advance (l : Nat) : T z (run (R z) l c) i = true ∨ (run (R z) l c) i = c i+l := by
    induction l with
    | zero => exact .inr rfl
    | succ l ih =>
      rw [append]
      change T z (R z (run (R z) l c)) i = true ∨ R z (run (R z) l c) i = _
      cases hit : T z (run (R z) l c) i with
      | true => exact .inl (retains ports G port D f sites n z _ i hit 1)
      | false =>
        right
        simp only [learn,hit,Bool.false_eq_true,↓reduceIte]
        rw [ih.resolve_left (by simp [hit]),Nat.add_assoc]
  have found : T z (run (R z) j c) i = true := by
    rcases advance j with yes|position
    · exact yes
    unfold trusted
    rw [position,eq]
    exact (acceptIff G port D f sites all h _ _ _).mpr works
  have stays := retains ports G port D f sites n z _ i found (period ports n-j)
  rw [← append,Nat.add_sub_of_le (Nat.le_of_lt lt)] at stays
  exact (acceptIff G port D f sites all h _ _ _).mp stays

#print axioms closureIff
#print axioms settles
end OperationalNetwork.Actica.Wire
