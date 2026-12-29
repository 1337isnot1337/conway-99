module

public import Mathlib.Combinatorics.SimpleGraph.StronglyRegular
public import Mathlib.Tactic
public import Mathlib.Combinatorics.SimpleGraph.Clique

public section

set_option autoImplicit false

namespace Conway99.Rigidity

open Finset

variable {V : Type*} [Fintype V] [DecidableEq V] {G H : SimpleGraph V}
  [DecidableRel G.Adj] [DecidableRel H.Adj]

def edge (G : SimpleGraph V) [DecidableRel G.Adj] (x y : V) : ℤ := if G.Adj x y then 1 else 0

def hit (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) (x : V) : ℤ :=
  ∑ y ∈ S, edge G x y

def mark (S : Finset V) (x : V) : ℤ := if x ∈ S then 1 else 0

def mass (G : SimpleGraph V) [DecidableRel G.Adj] (S T : Finset V) : ℤ :=
  ∑ x ∈ S, hit G T x

omit [Fintype V] [DecidableEq V] in
lemma symm (x y : V) : edge G x y = edge G y x := by
  simp only [edge, G.adj_comm (u := x) (v := y)]

omit [Fintype V] [DecidableEq V] in
lemma hit_nonneg (S : Finset V) (x : V) : 0 ≤ hit G S x := by
  unfold hit
  apply sum_nonneg
  intro i _
  simp only [edge]
  split <;> norm_num

omit [Fintype V] [DecidableEq V] in
lemma mass_nonneg (S T : Finset V) : 0 ≤ mass G S T :=
  sum_nonneg fun x _ => hit_nonneg _ x

omit [Fintype V] [DecidableEq V] in
lemma mass_symm (S T : Finset V) : mass G S T = mass G T S := by
  unfold mass hit
  rw [sum_comm]
  exact sum_congr rfl fun x _ => sum_congr rfl fun y _ => symm _ _

omit [DecidableEq V] in
lemma degree (h : G.IsSRGWith 99 14 1 2) (x : V) : ∑ y, edge G x y = 14 := by
  simp only [edge, ← sum_filter, sum_const, nsmul_eq_mul, mul_one]
  rw [show univ.filter (G.Adj x) = G.neighborFinset x by ext; simp,
    SimpleGraph.card_neighborFinset_eq_degree, h.regular x]
  norm_num

lemma pair (h : G.IsSRGWith 99 14 1 2) (x y : V) :
    ∑ z, edge G z x * edge G z y =
      (if x = y then 12 else 0) + 2 - edge G x y := by
  rw [sum_congr rfl fun z _ => by rw [symm (G := G) z x, symm (G := G) z y]]
  by_cases e : x = y
  · subst y
    have d := degree h x
    simp [edge, filter_filter, ← sum_filter] at d ⊢
    exact d
  have hc : ∑ z, edge G x z * edge G y z =
      (Fintype.card (G.commonNeighbors x y) : ℤ) := by
    rw [← Set.toFinset_card]
    simp only [edge, ite_mul, one_mul, zero_mul,
      ← ite_and, ← sum_filter, sum_const, nsmul_eq_mul, mul_one]
    congr 2
    ext z
    simp [SimpleGraph.mem_commonNeighbors]
  rw [hc, ite_eq_right e, edge]
  by_cases a : G.Adj x y
  · rw [h.of_adj _ _ a, ite_eq_left a]; norm_num
  · rw [h.of_not_adj e a, ite_eq_right a]; norm_num

lemma hit_nbr (h : G.IsSRGWith 99 14 1 2) (v x : V) :
    hit G (G.neighborFinset v) x = (if x = v then 12 else 0) + 2 - edge G x v := by
  have eq : hit G (G.neighborFinset v) x = ∑ z, edge G z x * edge G z v := by
    unfold hit
    rw [show G.neighborFinset v = univ.filter (G.Adj v) by ext; simp, sum_filter]
    refine sum_congr rfl fun z _ => ?_
    rw [symm (G := G) z v, symm (G := G) z x]
    simp [edge]
  rw [eq, pair h x v]

omit [Fintype V] in
lemma mass_even (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :
    Even (mass G S S) := by
  induction S using Finset.induction_on with
  | empty => simp [mass]
  | @insert a S ha ih =>
    have e : mass G (insert a S) (insert a S) = mass G S S + (hit G S a + hit G S a) := by
      unfold mass hit
      simp only [sum_insert ha, sum_add_distrib, show edge G a a = 0 by simp [edge]]
      rw [sum_congr (s₁ := S) (f := fun x => edge G x a) rfl fun x _ => symm x a]
      ring
    rw [e]
    exact ih.add (Even.add_self _)

end Conway99.Rigidity

namespace Conway99.Independent

open Finset Rigidity

variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
  {S T : Finset V} {x y z a b c : V}

def remnant (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) (x : V) :=
  S.filter fun y => y ≠ x ∧ ¬G.Adj x y

def fan (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) (x : V) :=
  mass G (S.filter (G.Adj x)) (S.filter (G.Adj x))

def triples (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :=
  ∑ x ∈ S, fan G S x

def loop3 (G : SimpleGraph V) [DecidableRel G.Adj] (x y z : V) :=
  edge G x y * edge G x z * edge G y z

@[simp] lemma mem_remnant : y ∈ remnant G S x ↔ y ∈ S ∧ y ≠ x ∧ ¬G.Adj x y :=
  mem_filter

lemma remnant_subset : remnant G S x ⊆ S := filter_subset _ _

omit [DecidableEq V] in
lemma card_adj (S : Finset V) (x : V) :
    ((S.filter (G.Adj x)).card : ℤ) = hit G S x := by
  simp [hit, edge]

lemma card_remnant (hx : x ∈ S) :
    ((remnant G S x).card : ℤ) + 1 + hit G S x = S.card := by
  rw [← card_adj, ← Nat.cast_one (R := ℤ), ← Nat.cast_add, ← Nat.cast_add]
  have e : insert x (remnant G S x) = S.filter (fun y => ¬G.Adj x y) := by
    ext y
    by_cases h : y = x <;> simp [h, hx]
  have k : x ∉ remnant G S x := by simp
  rw [← card_insert_of_notMem k, e, Nat.add_comm, card_filter_add_card_filter_not]

omit [DecidableEq V] in
lemma fan_eq (S : Finset V) (x : V) :
    fan G S x = ∑ y ∈ S, ∑ z ∈ S, loop3 G x y z := by
  unfold fan mass hit
  simp only [sum_filter, loop3]
  apply sum_congr rfl
  intro y _
  by_cases a : G.Adj x y <;> simp [edge, a, ← ite_and, and_comm]

omit [DecidableEq V] in
lemma triples_eq (S : Finset V) :
    triples G S = ∑ x ∈ S, ∑ y ∈ S, ∑ z ∈ S, loop3 G x y z := by
  simp only [triples, fan_eq]

omit [DecidableEq V] in
lemma loop_swap (x y z : V) : loop3 G x y z = loop3 G y x z := by
  unfold loop3
  rw [symm (G := G) x y]
  ring

omit [DecidableEq V] in
lemma loop_cycle (x y z : V) : loop3 G x y z = loop3 G z x y := by
  unfold loop3
  rw [symm (G := G) x z, symm (G := G) y z]
  ring

omit [DecidableEq V] in
lemma swap_sum (S : Finset V) (x : V) :
    (∑ y ∈ S, ∑ z ∈ S, loop3 G y x z) = fan G S x := by
  rw [fan_eq]
  exact sum_congr rfl fun y _ => sum_congr rfl fun z _ => loop_swap _ _ _

omit [DecidableEq V] in
lemma cycle_sum (S : Finset V) (x : V) :
    (∑ y ∈ S, ∑ z ∈ S, loop3 G y z x) = fan G S x := by
  rw [fan_eq]
  exact sum_congr rfl fun y _ => sum_congr rfl fun z _ => loop_cycle _ _ _

lemma triples_insert (hx : x ∉ S) :
    triples G (insert x S) = triples G S + 3 * fan G S x := by
  rw [triples_eq, triples_eq]
  simp only [sum_insert hx, sum_add_distrib, show ∀ y, loop3 G x x y = 0 by simp [loop3, edge],
    show ∀ y, loop3 G x y x = 0 by simp [loop3, edge],
    show ∀ y, loop3 G y x x = 0 by simp [loop3, edge], sum_const_zero, zero_add]
  rw [swap_sum, cycle_sum, ← fan_eq]
  ring

lemma triples_dvd (S : Finset V) : 6 ∣ triples G S := by
  induction S using Finset.induction_on with
  | empty => simp [triples]
  | @insert x S hx ih =>
    rw [triples_insert hx]
    obtain ⟨k, hk⟩ : Even (fan G S x) := mass_even _ _
    exact dvd_add ih ⟨k, by rw [hk]; ring⟩

lemma mass_remnant (S : Finset V) (x : V) :
    mass G (remnant G S x) (remnant G S x) =
      mass G S S - 2 * ∑ y ∈ S, edge G x y * hit G S y + fan G S x := by
  have E (y z : V) :
      (if y ≠ x ∧ ¬G.Adj x y then
        if z ≠ x ∧ ¬G.Adj x z then edge G y z else 0 else 0) =
      edge G y z - edge G x y * edge G y z - edge G x z * edge G z y + loop3 G x y z := by
    unfold loop3
    rw [symm (G := G) z y]
    by_cases h : y = x
    · subst y
      by_cases a : G.Adj x z <;> simp [edge, a]
    by_cases k : z = x
    · subst z
      rw [symm (G := G) y x]
      by_cases a : G.Adj x y <;> simp [edge, a]
    by_cases a : G.Adj x y <;> by_cases b : G.Adj x z <;> simp [edge, a, b, h, k]
  unfold remnant mass hit
  simp only [sum_filter, ite_sum_zero, E, sum_add_distrib, sum_sub_distrib]
  rw [sum_comm (f := fun y z => edge G x z * edge G z y)]
  simp only [← mul_sum, ← fan_eq]
  ring

lemma loop_remnant (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (x a b c : V) :
    (if a ≠ x ∧ ¬G.Adj x a then
      if b ≠ x ∧ ¬G.Adj x b then
        if c ≠ x ∧ ¬G.Adj x c then loop3 G a b c else 0 else 0 else 0) =
    loop3 G a b c - edge G x a * loop3 G a b c - edge G x b * loop3 G a b c -
      edge G x c * loop3 G a b c + (if a = x then loop3 G a b c else 0) +
      (if b = x then loop3 G a b c else 0) + (if c = x then loop3 G a b c else 0) := by
  by_cases hab : G.Adj a b
  · by_cases hac : G.Adj a c
    · by_cases hbc : G.Adj b c
      · by_cases ha : a = x
        · subst x
          simp [edge, hab, hac, hab.ne', hac.ne']
        by_cases hb : b = x
        · subst x
          simp [edge, hab.symm, hbc, ha, hbc.ne']
        by_cases he : c = x
        · subst x
          simp [edge, hac.symm, hbc.symm, ha, hb]
        by_cases xa : G.Adj x a
        · have xb : ¬G.Adj x b := fun h =>
            he (hc hab ⟨hac, hbc⟩ ⟨xa.symm, h.symm⟩)
          have xc : ¬G.Adj x c := fun h =>
            hb (hc hac ⟨hab, hbc.symm⟩ ⟨xa.symm, h.symm⟩)
          simp [edge, xa, xb, xc, ha, hb, he]
        by_cases xb : G.Adj x b
        · have xc : ¬G.Adj x c := fun h =>
            ha (hc hbc ⟨hab.symm, hac.symm⟩ ⟨xb.symm, h.symm⟩)
          simp [edge, xa, xb, xc, ha, hb, he]
        by_cases xc : G.Adj x c <;> simp [edge, xa, xb, xc, ha, hb, he]
      · simp [loop3, edge, hbc]
    · simp [loop3, edge, hac]
  · simp [loop3, edge, hab]

lemma triples_remnant (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (hx : x ∈ S) :
    triples G (remnant G S x) =
      triples G S - 3 * ∑ y ∈ S, edge G x y * fan G S y + 3 * fan G S x := by
  rw [triples_eq]
  unfold remnant
  simp only [sum_filter, ite_sum_zero, loop_remnant hc, sum_add_distrib, sum_sub_distrib]
  rw [sum_comm (f := fun a b => ∑ c ∈ S, edge G x b * loop3 G a b c)]
  have cyc : (∑ a ∈ S, ∑ b ∈ S, ∑ c ∈ S, edge G x c * loop3 G a b c) =
      ∑ c ∈ S, edge G x c * fan G S c := by
    simp_rw [sum_comm (s := S) (t := S) (f := fun b c => edge G x c * loop3 G _ b c)]
    rw [sum_comm]
    simp only [← mul_sum, cycle_sum]
  rw [cyc]
  simp only [sum_ite_eq', hx, ↓reduceIte, ← ite_sum_zero, ← mul_sum, swap_sum, cycle_sum,
    ← fan_eq]
  unfold triples
  ring

omit [DecidableEq V] in
lemma sum_remnant (f : V → ℤ) (S : Finset V) :
    (∑ x ∈ S, ∑ y ∈ S, edge G x y * f y) = ∑ y ∈ S, hit G S y * f y := by
  rw [sum_comm]
  apply sum_congr rfl
  intro y _
  rw [← sum_mul]
  exact congrArg (· * f y) (sum_congr rfl fun x _ => symm x y)

lemma mass_delete (S : Finset V) :
    (∑ x ∈ S, mass G (remnant G S x) (remnant G S x)) =
      ∑ x ∈ S, (((S.card : ℤ) - 2 * hit G S x) * hit G S x + fan G S x) := by
  simp only [mass_remnant, sum_sub_distrib, sum_add_distrib, ← mul_sum, sum_remnant,
    sum_const, nsmul_eq_mul, sub_mul, mul_assoc]
  rfl

lemma triples_delete (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (S : Finset V) :
    (∑ x ∈ S, triples G (remnant G S x)) =
      ∑ x ∈ S, ((S.card : ℤ) + 3 - 3 * hit G S x) * fan G S x := by
  rw [sum_congr rfl fun x hx => triples_remnant hc hx]
  simp only [sum_sub_distrib, sum_add_distrib, ← mul_sum, sum_remnant,
    sum_const, nsmul_eq_mul, sub_mul, mul_assoc]
  unfold triples
  ring

omit [DecidableEq V] in
lemma hit_mono (h : S ⊆ T) (x : V) : hit G S x ≤ hit G T x := by
  rw [← card_adj, ← card_adj]
  exact_mod_cast card_le_card (filter_subset_filter _ h)

omit [DecidableEq V] in
lemma mass_mono (h : S ⊆ T) : mass G S S ≤ mass G T T := by
  apply le_trans (sum_le_sum (s := S) fun x _ => hit_mono (G := G) h x)
  exact sum_le_sum_of_subset_of_nonneg h fun _ _ _ => hit_nonneg _ _

omit [DecidableEq V] in
lemma fan_mono (h : S ⊆ T) (x : V) : fan G S x ≤ fan G T x :=
  mass_mono (filter_subset_filter _ h)

omit [DecidableEq V] in
lemma link_le (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (a : G.Adj x y) (S : Finset V) : hit G (S.filter (G.Adj x)) y ≤ 1 := by
  rw [← card_adj]
  have h : ((S.filter (G.Adj x)).filter (G.Adj y)).card ≤ 1 := by
    refine card_le_one.mpr ?_
    intro z hz w hw
    exact hc a ⟨(mem_filter.mp (mem_filter.mp hz).1).2, (mem_filter.mp hz).2⟩
      ⟨(mem_filter.mp (mem_filter.mp hw).1).2, (mem_filter.mp hw).2⟩
  exact_mod_cast h

omit [DecidableEq V] in
lemma fan_le (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (S : Finset V) (x : V) : fan G S x ≤ hit G S x := by
  unfold fan mass
  refine le_trans (sum_le_sum fun _ hy => link_le hc (mem_filter.mp hy).2 S) ?_
  simp [card_adj]

lemma fan_loss (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (h : S ⊆ T) (x : V) :
    fan G T x ≤ fan G S x + 2 * (hit G T x - hit G S x) := by
  let A := S.filter (G.Adj x)
  let B := T.filter (G.Adj x)
  have ab : A ⊆ B := filter_subset_filter _ h
  have split (U : Finset V) : mass G B U = mass G (B \ A) U + mass G A U :=
    (sum_sdiff ab).symm
  have fee (U : Finset V) (hU : U ⊆ B) : mass G (B \ A) U ≤ hit G T x - hit G S x := by
    apply le_trans (sum_le_sum (s := B \ A) fun y hy =>
      (hit_mono (G := G) hU y).trans (link_le hc (mem_filter.mp (mem_sdiff.mp hy).1).2 T))
    simp [card_sdiff_of_subset ab, Nat.cast_sub (card_le_card ab), A, B, card_adj]
  change mass G B B ≤ mass G A A + _
  rw [split, mass_symm (G := G) A B, split]
  linarith [fee A ab, fee B (Subset.refl B)]
end Conway99.Independent

namespace Conway99.Independent

open Finset Rigidity

variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
  {S T : Finset V} {x y z a b c : V}

structure Table where
  line : ℕ
  face : ℕ
  rows : List (ℕ × ℕ × ℕ)

namespace Table

def row (L : Table) (n : ℕ) := L.rows[n]?.getD (0, 1, 0)
def floor (L : Table) (n : ℕ) := (L.row n).1
def mul (L : Table) (n : ℕ) := (L.row n).2.1
def rate (L : Table) (n : ℕ) := (L.row n).2.2

def test (L M : Table) (n d r : ℕ) : Bool :=
  let p := M.mul n
  let q := M.rate n
  decide (6*p*M.floor n + n*q*(3*L.line*(n*d+r) + L.face*r*(n+3)) <
    n*(p*(3*M.line*d+M.face*r) + q*(6*L.floor (n-d-1) + 6*L.line*d*d + 3*L.face*d*r)) + 6*p)

def check (L M : Table) (bound : ℕ) : Bool :=
  (M.floor 0 == 0) && (List.range bound).all fun k =>
    let n := k+1
    decide (0 < M.mul n) && (List.range (min n 15)).all fun d =>
      L.test M n d 0 && L.test M n d (2*(d/2))

def charge (L : Table) (d r : ℤ) := 3 * (L.line : ℤ) * d + (L.face : ℤ) * r

def debit (L : Table) (n d r : ℤ) := L.charge ((n-2*d)*d+r) ((n+3-3*d)*r)

def gain (L M : Table) (n d : ℕ) (r : ℤ) : ℤ :=
  (M.mul n : ℤ) * M.charge d r + (M.rate n : ℤ) * (6 * (L.floor (n-d-1) : ℤ) - L.debit n d r)

def total (L : Table) (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :=
  L.charge (mass G S S) (triples G S)

variable {L M : Table} {n d r bound : ℕ}

lemma test_lt (t : L.test M n d r = true) :
    6 * (M.mul n : ℤ) * ((M.floor n : ℤ) - 1) < (n : ℤ) * L.gain M n d r := by
  simp only [test, decide_eq_true_eq] at t
  zify at t
  unfold gain debit charge
  linarith

lemma check_lt (t : L.check M bound = true) (hn : 0 < n) (hb : n ≤ bound)
    (hd : d < n) (hd' : d ≤ 14) (hr : r ≤ d) (he : Even r) :
    6 * (M.mul n : ℤ) * ((M.floor n : ℤ) - 1) < (n : ℤ) * L.gain M n d r := by
  simp only [check, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at t
  obtain _ | n := n
  · omega
  obtain ⟨a,b⟩ := (t.2 n hb).2 d (by omega)
  have p := test_lt a
  have q := test_lt b
  let k := 2*(d/2)
  have l : (r : ℤ) ≤ k := by obtain ⟨s,e⟩ := he; dsimp [k]; omega
  let v := ((n+1 : ℕ) : ℤ) * ((M.mul (n+1) : ℤ)*M.face -
    (M.rate (n+1) : ℤ) * (3*(L.line : ℤ) + (L.face : ℤ) * (((n+1 : ℕ) : ℤ)+3-3*d)))
  have add (i : ℕ) :
      ((n+1 : ℕ) : ℤ) * L.gain M (n+1) d i =
      ((n+1 : ℕ) : ℤ) * L.gain M (n+1) d 0 + v * i := by
    unfold v gain debit charge
    ring
  rw [add]
  rcases le_total 0 v with h | h
  · exact lt_of_lt_of_le p (le_add_of_nonneg_right (mul_nonneg h (by positivity)))
  rw [add] at q
  exact lt_of_lt_of_le q (add_le_add_right (mul_le_mul_of_nonpos_left l h) _)

lemma total_dvd (L : Table) (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :
    6 ∣ L.total G S := by
  obtain ⟨e,he⟩ := mass_even G S
  obtain ⟨t,ht⟩ := triples_dvd (G := G) S
  unfold total charge
  exact ⟨L.line * e + L.face * t, by rw [he,ht]; ring⟩

omit [DecidableEq V] in
lemma sum_charge (L : Table) (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) :
    ∑ x ∈ S, L.charge (hit G S x) (fan G S x) = L.total G S := by
  simp only [charge, total, mass, triples, sum_add_distrib, ← mul_sum]

lemma sum_debit (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (L : Table) (S : Finset V) :
    ∑ x ∈ S, L.debit S.card (hit G S x) (fan G S x) =
      ∑ x ∈ S, L.total G (remnant G S x) := by
  simp only [total, debit, charge, sum_add_distrib, ← mul_sum, mass_delete, triples_delete hc]

lemma check_point (t : L.check M bound = true) (hb : S.card ≤ bound)
    (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (hd : ∀ x, hit G S x ≤ 14) (hx : x ∈ S) :
    6 * (M.mul S.card : ℤ) * ((M.floor S.card : ℤ) - 1) <
      (S.card : ℤ) * ((M.mul S.card : ℤ) * M.charge (hit G S x) (fan G S x) +
        (M.rate S.card : ℤ) * (6 * (L.floor (remnant G S x).card : ℤ) -
          L.debit S.card (hit G S x) (fan G S x))) := by
  let d := (hit G S x).toNat
  let r := (fan G S x).toNat
  have ed : (d : ℤ) = hit G S x := Int.toNat_of_nonneg (hit_nonneg _ _)
  have er : (r : ℤ) = fan G S x := Int.toNat_of_nonneg (mass_nonneg _ _)
  have e : Even r := by
    have e : Even (fan G S x) := mass_even _ _
    rw [← er] at e
    simpa using e
  have cn := card_remnant (G := G) hx
  have t' := check_lt (d := d) t (card_pos.mpr ⟨x,hx⟩) hb
    (by omega) (by have := hd x; omega) (by have := fan_le hc S x; omega) e
  unfold gain at t'
  rw [show S.card - d - 1 = (remnant G S x).card by omega, ed, er] at t'
  exact t'

lemma lower_step (t : L.check M bound = true) (hb : S.card ≤ bound)
    (hc : ∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton)
    (hd : ∀ x, hit G S x ≤ 14)
    (h : ∀ x ∈ S, 6 * (L.floor (remnant G S x).card : ℤ) ≤ L.total G (remnant G S x)) :
    6 * (M.floor S.card : ℤ) ≤ M.total G S := by
  have t' := t
  simp only [check, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range, decide_eq_true_eq] at t'
  rcases S.eq_empty_or_nonempty with he | ne
  · subst S
    simp [total, charge, triples, mass, t'.1]
  have np : 0 < (S.card : ℤ) := by exact_mod_cast card_pos.mpr ne
  have A := sum_lt_sum_of_nonempty ne fun _ hx => check_point t hb hc hd hx
  simp only [sum_const, nsmul_eq_mul, ← mul_sum, sum_add_distrib, sum_sub_distrib,
    sum_charge, sum_debit hc] at A
  have B := lt_of_mul_lt_mul_left A np.le
  have C := sum_le_sum h
  rw [← mul_sum] at C
  have D := lt_of_lt_of_le B (add_le_of_nonpos_right
    (mul_nonpos_of_nonneg_of_nonpos (by positivity) (sub_nonpos.mpr C)))
  rw [mul_comm 6, mul_assoc] at D
  have F := lt_of_mul_lt_mul_left D (by positivity)
  have := total_dvd M G S
  omega

variable {k : ℕ}

lemma extend_one (hx : x ∈ S) (ht : T ⊆ remnant G S x) (hi : G.IsNIndepSet k T) :
    insert x T ⊆ S ∧ G.IsNIndepSet (k+1) (insert x T) := by
  have xn : x ∉ T := fun a => (mem_remnant.mp (ht a)).2.1 rfl
  refine ⟨insert_subset hx (Subset.trans ht remnant_subset), ?_, by rw [card_insert_of_notMem xn,
    hi.card_eq]⟩
  intro u hu v hv e
  replace hu := mem_insert.mp hu
  replace hv := mem_insert.mp hv
  rcases hu with rfl | hu <;> rcases hv with rfl | hv
  · exact (e rfl).elim
  · exact (mem_remnant.mp (ht hv)).2.2
  · exact fun a => (mem_remnant.mp (ht hu)).2.2 a.symm
  · exact hi.isIndepSet hu hv e

def Valid (L : Table) (k bound : ℕ) (G : SimpleGraph V) [DecidableRel G.Adj] : Prop :=
  ∀ (S : Finset V), S.card ≤ bound →
    (∀ ⦃u v⦄, G.Adj u v → (G.commonNeighbors u v).Subsingleton) →
    (∀ x, hit G S x ≤ 14) →
    G.IndepSetFreeOn S (k+1) → 6 * (L.floor S.card : ℤ) ≤ L.total G S

omit [DecidableEq V] in
lemma initial (h : L.floor 0 = 0) : L.Valid 0 bound G := by
  intro S _ _ _ hs
  rcases S.eq_empty_or_nonempty with he | ⟨x,hx⟩
  · subst S
    simp [h, total, charge, triples, mass]
  have hi : G.IsNIndepSet 1 ({x} : Finset V) := by
    refine ⟨?_, card_singleton _⟩
    simp [SimpleGraph.isIndepSet_iff]
  exact (hs (show (↑({x} : Finset V) : Set V) ⊆ S by simpa) hi).elim

lemma step (v : L.Valid k bound G) (t : L.check M bound = true) :
    M.Valid (k+1) bound G := by
  intro S hb hc hd hs
  apply lower_step t hb hc hd
  intro x hx
  apply v _ ((card_le_card remnant_subset).trans hb) hc
    (fun y => (hit_mono remnant_subset _).trans (hd y))
  intro T ht hi
  obtain ⟨u,i⟩ := extend_one hx ht hi
  exact hs u i

end Table

end Conway99.Independent

set_option maxHeartbeats 8000000
set_option maxRecDepth 10000

namespace Conway99.Independent.Table

variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]

private def row0 : Table :=
  ⟨0, 0, (0, 1, 0) :: List.replicate 98 (9604, 1, 0)⟩

omit [DecidableEq V] in
private lemma bound0 : row0.Valid 0 98 G := initial (by decide +kernel)

private def row1 : Table :=
  ⟨1, 0,
    [(0,1,0),(0,1,0),(1,150,1),(3,150,1),(6,150,1),(10,150,1),(15,150,1),
     (21,150,1),(28,150,1),(36,150,1),(45,150,1),(55,150,1),(66,150,1),(78,150,1),
     (91,150,1),(105,150,1),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound1 : row1.Valid 1 98 G :=
  step bound0 (by decide +kernel)

private def row2 : Table :=
  ⟨1, 1,
    [(0,1,0),(0,1,0),(0,1,0),(1,3,1),(2,6,1),(5,3,1),(8,3,1),
     (45,1,9),(94,1,9),(186,1,9),(387,1,9),(580,1,9),(804,1,9),(1105,1,9),
     (1568,1,9),(2025,1,9),(2534,1,9),(3151,1,9),(3984,1,9),(4814,1,9),(5714,1,9),
     (6755,1,9),(8067,1,9),(9377,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound2 : row2.Valid 2 98 G :=
  step bound1 (by decide +kernel)

private def row3 : Table :=
  ⟨1, 2,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(1,4,1),(2,5,1),(3,10,1),
     (6,7,1),(10,4,1),(15,3,1),(21,7,2),(31,5,2),(154,1,9),(533,1,9),
     (1057,1,9),(1680,1,9),(2520,1,9),(3604,1,9),(4959,1,9),(6612,1,9),(8590,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound3 : row3.Valid 3 98 G :=
  step bound2 (by decide +kernel)

private def row4 : Table :=
  ⟨1, 2,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(1,5,1),(2,6,1),
     (3,7,1),(4,12,1),(7,9,1),(10,12,1),(15,19,2),(20,15,2),(26,9,1),
     (35,13,2),(44,33,5),(58,26,5),(81,7,2),(738,1,9),(1558,1,9),(2250,1,9),
     (3129,1,9),(4268,1,9),(5405,1,9),(6840,1,9),(8600,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound4 : row4.Valid 4 98 G :=
  step bound3 (by decide +kernel)

private def row5 : Table :=
  ⟨5, 9,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(5,6,5),
     (10,7,5),(15,8,5),(20,9,5),(25,14,5),(40,11,5),(55,12,5),(71,23,9),
     (95,14,5),(120,3,1),(152,23,9),(187,19,9),(225,12,5),(273,17,9),(328,13,9),
     (392,4,3),(476,5,4),(598,1,1),(768,5,6),(2175,1,9),(3757,1,9),(4752,1,9),
     (5880,1,9),(7337,1,9),(9150,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound5 : row5.Valid 5 98 G :=
  step bound4 (by decide +kernel)

private def row6 : Table :=
  ⟨2, 3,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (2,35,2),(4,20,1),(6,45,2),(8,25,1),(10,55,2),(12,40,1),(18,135,4),
     (24,73,2),(30,40,1),(36,44,1),(45,47,1),(54,50,1),(67,44,1),(80,47,1),
     (96,41,1),(112,43,1),(128,87,2),(149,39,1),(172,71,2),(194,33,1),(221,111,4),
     (252,33,1),(290,51,2),(336,39,2),(394,15,1),(462,41,3),(6320,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound6 : row6.Valid 6 98 G :=
  step bound5 (by decide +kernel)

private def row7 : Table :=
  ⟨4, 5,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (0,1,0),(4,4,1),(8,9,2),(12,5,1),(16,11,2),(20,6,1),(24,13,2),
     (28,9,1),(40,8,1),(51,17,2),(63,9,1),(74,86,9),(87,54,5),(103,57,5),
     (119,12,1),(145,54,5),(171,57,5),(199,91,9),(228,54,5),(260,12,1),(297,45,4),
     (335,10,1),(374,45,4),(419,51,5),(464,28,3),(512,23,2),(571,10,1),(632,17,2),
     (697,10,1),(771,17,2),(851,7,1),(936,13,2),(1035,50,9),(1144,37,8),(1271,4,1),
     (1466,29,8),(1706,18,5),(8478,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound7 : row7.Valid 7 98 G :=
  step bound6 (by decide +kernel)

private def row8 : Table :=
  ⟨1, 1,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (0,1,0),(0,1,0),(1,36,1),(2,40,1),(3,44,1),(4,48,1),(5,52,1),
     (6,56,1),(7,60,1),(8,80,1),(11,74,1),(14,77,1),(17,83,1),(19,86,1),
     (22,93,1),(25,101,1),(29,105,1),(32,117,1),(39,102,1),(45,106,1),(52,98,1),
     (59,104,1),(66,110,1),(74,117,1),(82,122,1),(92,110,1),(102,114,1),(113,106,1),
     (124,111,1),(135,116,1),(147,110,1),(161,102,1),(175,110,1),(189,103,1),(205,105,1),
     (221,96,1),(238,89,1),(256,88,1),(275,76,1),(296,102,1),(319,90,1),(345,64,1),
     (376,66,1),(411,67,1),(447,72,1),(485,77,1),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound8 : row8.Valid 8 98 G :=
  step bound7 (by decide +kernel)

private def row9 : Table :=
  ⟨5, 4,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (0,1,0),(0,1,0),(0,1,0),(5,2,1),(10,11,5),(15,12,5),(20,13,5),
     (25,14,5),(30,3,1),(35,16,5),(40,17,5),(45,22,5),(59,29,7),(73,35,8),
     (87,32,7),(99,41,9),(111,5,1),(125,47,9),(140,40,7),(157,17,3),(171,27,4),
     (204,6,1),(236,29,5),(265,32,5),(301,6,1),(337,37,6),(372,32,5),(408,55,8),
     (448,29,5),(492,6,1),(540,7,1),(593,58,9),(648,20,3),(703,7,1),(762,7,1),
     (825,32,5),(889,33,5),(954,31,5),(1025,20,3),(1096,41,6),(1175,33,5),(1256,6,1),
     (1337,7,1),(1430,32,5),(1523,33,5),(1621,6,1),(1719,31,5),(1823,28,5),(1925,33,5),
     (2056,37,7),(2186,43,8),(2326,11,2),(2466,23,4),(2610,6,1),(6365,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound9 : row9.Valid 9 98 G :=
  step bound8 (by decide +kernel)

private def row10 : Table :=
  ⟨3, 2,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (0,1,0),(0,1,0),(0,1,0),(0,1,0),(3,55,3),(6,20,1),(9,65,3),
     (12,70,3),(15,25,1),(18,80,3),(21,85,3),(24,30,1),(27,95,3),(30,118,3),
     (38,149,4),(46,39,1),(54,41,1),(62,125,3),(69,130,3),(76,46,1),(84,145,3),
     (93,51,1),(102,103,2),(110,123,2),(129,109,2),(148,111,2),(166,55,1),(184,105,2),
     (206,115,2),(227,119,2),(249,121,2),(270,125,2),(292,54,1),(318,58,1),(345,125,2),
     (373,59,1),(404,125,2),(437,131,2),(471,135,2),(506,68,1),(543,64,1),(581,135,2),
     (621,127,2),(663,66,1),(705,64,1),(750,131,2),(795,68,1),(843,129,2),(892,65,1),
     (942,123,2),(995,66,1),(1049,61,1),(1106,125,2),(1163,139,2),(1225,129,2),(1289,67,1),
     (1358,57,1),(1430,115,2),(1513,119,2),(1594,123,2),(1678,127,2),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

private lemma bound10 : row10.Valid 10 98 G :=
  step bound9 (by decide +kernel)

def row11 : Table :=
  ⟨2, 1,
    [(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),
     (0,1,0),(0,1,0),(0,1,0),(0,1,0),(0,1,0),(2,18,1),(4,39,2),
     (6,21,1),(8,45,2),(10,24,1),(12,51,2),(14,27,1),(16,57,2),(18,30,1),
     (20,63,2),(22,38,1),(27,75,2),(32,39,1),(37,122,3),(42,127,3),(47,130,3),
     (52,45,1),(56,142,3),(61,99,2),(67,103,2),(72,52,1),(77,62,1),(90,53,1),
     (102,109,2),(114,55,1),(126,109,2),(138,56,1),(151,121,2),(165,123,2),(179,64,1),
     (193,129,2),(208,109,2),(224,57,1),(241,125,2),(259,65,1),(278,64,1),(297,66,1),
     (317,70,1),(339,73,1),(361,129,2),(386,67,1),(411,139,2),(436,135,2),(463,71,1),
     (491,73,1),(518,77,1),(547,68,1),(579,143,2),(611,73,1),(643,71,1),(677,149,2),
     (711,76,1),(744,80,1),(782,145,2),(821,75,1),(859,145,2),(900,149,2),(940,79,1),
     (981,71,1),(1026,147,2),(1071,78,1),(1119,149,2),(1166,76,1),(1213,81,1),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),(9604,1,9),
     (9604,1,9)]⟩

lemma bound11 : row11.Valid 11 98 G :=
  step bound10 (by decide +kernel)

end Conway99.Independent.Table

namespace Conway99.Diagonal

open Finset Rigidity

variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]

def across (G : SimpleGraph V) [DecidableRel G.Adj] (x : V) : Finset V :=
  univ.filter (fun y => x ≠ y ∧ ¬ G.Adj x y)

def common (G : SimpleGraph V) [DecidableRel G.Adj] (x y : V) : Finset V :=
  G.neighborFinset x ∩ G.neighborFinset y

variable {x y z a b u v : V}

@[simp] lemma mem_across : y ∈ across G x ↔ x ≠ y ∧ ¬ G.Adj x y := by
  simp [across]

lemma reverse (xy : y ∈ across G x) : x ∈ across G y := by
  rw [mem_across] at xy ⊢
  exact ⟨xy.1.symm, fun h => xy.2 h.symm⟩

@[simp] lemma mem_common : a ∈ common G x y ↔ G.Adj x a ∧ G.Adj y a := by
  simp [common]

lemma count_across (h : G.IsSRGWith 99 14 1 2) (x : V) : (across G x).card = 84 := by
  have f : across G x = (univ \ G.neighborFinset x).erase x := by
    ext y
    simp [ne_comm]
  rw [f, card_erase_of_mem (by simp), card_sdiff_of_subset (subset_univ _), card_univ,
    SimpleGraph.card_neighborFinset_eq_degree, h.card, h.regular x]

lemma card_common (x y : V) : (common G x y).card = Fintype.card (G.commonNeighbors x y) := by
  rw [← Set.toFinset_card]
  congr 1
  ext u
  simp [SimpleGraph.mem_commonNeighbors]

lemma two (h : G.IsSRGWith 99 14 1 2) (xy : y ∈ across G x) : (common G x y).card = 2 :=
  (card_common _ _).trans (h.of_not_adj (mem_across.mp xy).1 (mem_across.mp xy).2)

lemma one (h : G.IsSRGWith 99 14 1 2) (e : G.Adj x y) : (common G x y).card = 1 :=
  (card_common _ _).trans (h.of_adj _ _ e)

lemma unique (h : G.IsSRGWith 99 14 1 2) (e : G.Adj x y) (xa : G.Adj x a) (ya : G.Adj y a)
    (xb : G.Adj x b) (yb : G.Adj y b) : a = b :=
  card_le_one.mp (one h e).le _ (mem_common.mpr ⟨xa,ya⟩) _ (mem_common.mpr ⟨xb,yb⟩)

lemma independent (h : G.IsSRGWith 99 14 1 2) (xy : y ∈ across G x)
    (ha : a ∈ common G x y) (hb : b ∈ common G x y) : ¬ G.Adj a b := by
  obtain ⟨xa,ya⟩ := mem_common.mp ha
  obtain ⟨xb,yb⟩ := mem_common.mp hb
  exact fun e => (mem_across.mp xy).1 (unique h e xa.symm xb.symm ya.symm yb.symm)

end Conway99.Diagonal

namespace Conway99.Independent

open Finset Rigidity

variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
  {S T : Finset V} {x y z a b c : V}

open Diagonal (across mem_across common mem_common)

variable [Fintype V] (h : G.IsSRGWith 99 14 1 2)

include h

lemma sparse_links ⦃u v : V⦄ (e : G.Adj u v) : (G.commonNeighbors u v).Subsingleton :=
  fun _ a _ b => Diagonal.unique h e a.1 a.2 b.1 b.2

omit h [Fintype V] [DecidableEq V] in
lemma uniform_sum {f : V → ℤ} {n : ℤ} (e : ∀ u ∈ S, f u = n) (x : V) :
    (∑ u ∈ S, edge G x u * f u) = hit G S x * n := by
  rw [hit, sum_mul]
  exact sum_congr rfl fun u hu => by rw [e u hu]

omit h [Fintype V] [DecidableEq V] in
lemma min_sum {f : V → ℤ} {n : ℤ} (e : ∀ u ∈ S, n ≤ f u) (x : V) :
    hit G S x * n ≤ ∑ u ∈ S, edge G x u * f u := by
  rw [hit, sum_mul]
  refine sum_le_sum fun u hu => mul_le_mul_of_nonneg_left (e u hu) ?_
  unfold edge
  split <;> norm_num

omit [DecidableEq V] in
lemma at_most (S : Finset V) (x : V) : hit G S x ≤ 14 :=
  (hit_mono (subset_univ S) x).trans (degree h x).le

lemma fan_full (x : V) : fan G univ x = 14 := by
  have E : univ.filter (G.Adj x) = G.neighborFinset x := by ext; simp
  unfold fan mass
  rw [E, sum_congr (g := fun _ => (1 : ℤ)) rfl (fun y hy => ?_), sum_const,
    SimpleGraph.card_neighborFinset_eq_degree, h.regular]
  · norm_num
  have xy : G.Adj x y := by simpa using hy
  rw [hit_nbr h, ite_eq_right xy.ne']
  simp [edge, xy.symm]

omit h in
lemma hit_remnant (e : y ∈ across G x) (S : Finset V) :
    hit G (remnant G S x) y + ((S ∩ common G x y).card : ℤ) = hit G S y := by
  have a : ((remnant G S x).filter (G.Adj y)) ∪ (S ∩ common G x y) = S.filter (G.Adj y) := by
    ext z
    by_cases hz : z = x
    · simp [hz, (mem_across.mp (Diagonal.reverse e)).2]
    by_cases g : G.Adj x z <;> simp [hz,g]
  have b : Disjoint ((remnant G S x).filter (G.Adj y)) (S ∩ common G x y) := by
    exact disjoint_left.mpr fun _ u v =>
      (mem_remnant.mp (mem_filter.mp u).1).2.2 (mem_common.mp (mem_inter.mp v).2).1
  rw [← card_adj, ← card_adj, ← Nat.cast_add, ← card_union_of_disjoint b, a]

lemma degree_across (e : y ∈ across G x) : hit G (across G x) y = 12 := by
  have E := hit_remnant e univ
  rw [show remnant G univ x = across G x by ext; simp [ne_comm],
    univ_inter, Diagonal.two h e, show hit G univ y = 14 from degree h y] at E
  omega

lemma sum_fan_across (x : V) : triples G (across G x) = 840 := by
  have E := triples_remnant (sparse_links h) (mem_univ x)
  rw [show remnant G univ x = across G x by ext; simp [ne_comm],
    uniform_sum (f := fan G univ) (fun u _ => fan_full h u) x, fan_full h,
    show hit G univ x = 14 from degree h x] at E
  simp only [triples, fan_full h, sum_const, card_univ, h.card, nsmul_eq_mul] at E ⊢
  norm_num at E
  exact E

lemma fan_across (e : y ∈ across G x) : fan G (across G x) y = 10 := by
  have ge u (hu : u ∈ across G x) : 10 ≤ fan G (across G x) u := by
    have H := fan_loss (sparse_links h) (subset_univ (across G x)) u
    rw [fan_full h, degree_across h hu, show hit G univ u = 14 from degree h u] at H
    omega
  by_contra ne
  have t := sum_lt_sum ge ⟨y,e,lt_of_le_of_ne (ge y e) (Ne.symm ne)⟩
  rw [sum_const, Diagonal.count_across h, nsmul_eq_mul, ← triples, sum_fan_across h] at t
  norm_num at t

lemma pair_size (e : y ∈ across G x) :
    (remnant G (across G x) y).card = 71 := by
  have E := card_remnant (G := G) e
  rw [degree_across h e, Diagonal.count_across h] at E
  omega

lemma pair_mass (e : y ∈ across G x) :
    mass G (remnant G (across G x) y) (remnant G (across G x) y) = 730 := by
  have M : mass G (across G x) (across G x) = 1008 := by
    unfold mass
    rw [sum_congr rfl fun _ hy => degree_across h hy, sum_const, Diagonal.count_across h]
    norm_num
  rw [mass_remnant, M, uniform_sum (fun _ hw => degree_across h hw) y, fan_across h e,
      degree_across h e]
  norm_num

lemma pair_triples (e : y ∈ across G x) : triples G (remnant G (across G x) y) = 510 := by
  rw [triples_remnant (sparse_links h) e, sum_fan_across h,
    uniform_sum (fun _ hw => fan_across h hw) y, fan_across h e, degree_across h e]
  norm_num

lemma shared_across (e : y ∈ across G x) (f : z ∈ across G x) (g : z ∈ across G y) :
    ((across G x ∩ common G y z).card : ℤ) ≥ 1 := by
  obtain ⟨a,b,ab,eq⟩ := card_eq_two.mp (Diagonal.two h g)
  have ac : a ∈ common G y z := by simp [eq]
  have bc : b ∈ common G y z := by simp [eq]
  have ay := (mem_common.mp ac).1.symm
  have by' := (mem_common.mp bc).1.symm
  have hz : y ≠ z := (mem_across.mp g).1
  have ha : x ≠ a := by rintro rfl; exact (mem_across.mp e).2 ay
  have hb : x ≠ b := by rintro rfl; exact (mem_across.mp e).2 by'
  suffices 0 < (across G x ∩ common G y z).card by omega
  by_cases xa : G.Adj x a
  swap
  · exact card_pos.mpr ⟨a,mem_inter.mpr ⟨mem_across.mpr ⟨ha,xa⟩,ac⟩⟩
  by_cases xb : G.Adj x b
  swap
  · exact card_pos.mpr ⟨b,mem_inter.mpr ⟨mem_across.mpr ⟨hb,xb⟩,bc⟩⟩
  have ax : x ∈ common G a b := mem_common.mpr ⟨xa.symm,xb.symm⟩
  have ay' : y ∈ common G a b := mem_common.mpr ⟨ay,by'⟩
  have az : z ∈ common G a b :=
    mem_common.mpr ⟨(mem_common.mp ac).2.symm,(mem_common.mp bc).2.symm⟩
  have u : ({x,y,z} : Finset V) ⊆ common G a b := by
    simp [insert_subset_iff, ax, ay', az]
  have p := card_le_card u
  rw [card_insert_of_notMem (by simp [(mem_across.mp e).1,(mem_across.mp f).1]),
    card_pair hz, Diagonal.two h (mem_across.mpr ⟨ab,Diagonal.independent h g ac bc⟩)] at p
  omega

lemma pair_degree (e : y ∈ across G x) (f : z ∈ remnant G (across G x) y) :
    10 ≤ hit G (remnant G (across G x) y) z ∧ hit G (remnant G (across G x) y) z ≤ 11 := by
  obtain ⟨xz,zy,yz⟩ := mem_remnant.mp f
  have g : z ∈ across G y := mem_across.mpr ⟨zy.symm,yz⟩
  have t := hit_remnant g (across G x)
  rw [degree_across h xz] at t
  have u := card_le_card (show across G x ∩ common G y z ⊆ common G y z from inter_subset_right)
  rw [Diagonal.two h g] at u
  have l := shared_across h e xz g
  omega

lemma pair_fan (e : y ∈ across G x) (f : z ∈ remnant G (across G x) y) :
    6 ≤ fan G (remnant G (across G x) y) z ∧ fan G (remnant G (across G x) y) z ≤ 10 := by
  have xz := (mem_remnant.mp f).1
  have a := fan_loss (sparse_links h) (S := remnant G (across G x) y) remnant_subset z
  have b := fan_mono (G := G) (S := remnant G (across G x) y) remnant_subset z
  rw [fan_across h xz, degree_across h xz] at a
  rw [fan_across h xz] at b
  have := pair_degree h e f
  omega

lemma triple_cost (e : y ∈ across G x) (f : z ∈ remnant G (across G x) y) :
    let U := remnant G (remnant G (across G x) y) z
    (U.card = 60 ∧ 6 * mass G U U + triples G U ≤ 3600) ∨
    (U.card = 59 ∧ 6 * mass G U U + triples G U ≤ 3462) := by
  let W := remnant G (across G x) y
  have a := min_sum (G := G) (f := hit G W) (S := W) (fun _ hw => (pair_degree h e hw).1) z
  have b := min_sum (G := G) (f := fan G W) (S := W) (fun _ hw => (pair_fan h e hw).1) z
  have c := pair_degree h e f
  have d := pair_fan h e f
  have k := card_remnant (G := G) f
  rw [pair_size h e] at k
  dsimp only [W] at a b
  dsimp only
  rw [mass_remnant, triples_remnant (sparse_links h) f, pair_mass h e, pair_triples h e]
  omega

lemma twelve_remaining (e : y ∈ across G x) (f : z ∈ remnant G (across G x) y) :
    ∃ T ⊆ remnant G (remnant G (across G x) y) z, G.IsNIndepSet 12 T := by
  let U := remnant G (remnant G (across G x) y) z
  have E : (U.card = 60 ∧ 6 * mass G U U + triples G U ≤ 3600) ∨
    (U.card = 59 ∧ 6 * mass G U U + triples G U ≤ 3462) := triple_cost h e f
  by_contra no
  have P : G.IndepSetFreeOn U 12 := fun T sub i => no ⟨T,sub,i⟩
  have C := Table.bound11 U (by omega) (sparse_links h) (at_most h U) P
  have L : Table.row11.line = 2 := by decide +kernel
  have F : Table.row11.face = 1 := by decide +kernel
  simp only [Table.total, Table.charge, L, F] at C
  have K : 600 < Table.row11.floor 60 ∧ 577 < Table.row11.floor 59 := by decide +kernel
  rcases E with ⟨s,t⟩ | ⟨s,t⟩ <;> rw [s] at C <;> omega
end Conway99.Independent

namespace Conway99.Independent

open Finset Rigidity

variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
  {S T : Finset V} {x y z a b c : V}

open Diagonal (across mem_across)

variable [Fintype V]

theorem triple_extension (h : G.IsSRGWith 99 14 1 2)
    (hs : G.IsNIndepSet 3 S) : ∃ T : Finset V, S ⊆ T ∧ G.IsNIndepSet 15 T := by
  obtain ⟨x,y,z,xy,xz,yz,rfl⟩ := card_eq_three.mp hs.card_eq
  have i := hs.isIndepSet
  have e : y ∈ across G x := mem_across.mpr ⟨xy, i (by simp) (by simp) xy⟩
  have f : z ∈ remnant G (across G x) y :=
    mem_remnant.mpr ⟨mem_across.mpr ⟨xz, i (by simp) (by simp) xz⟩, yz.symm,
      i (by simp) (by simp) yz⟩
  obtain ⟨U,hu,iu⟩ := twelve_remaining h e f
  obtain ⟨hv,iv⟩ := Table.extend_one f hu iu
  obtain ⟨hw,iw⟩ := Table.extend_one e hv iv
  rw [show across G x = remnant G univ x by ext; simp [ne_comm]] at hw
  obtain ⟨_,it⟩ := Table.extend_one (mem_univ x) hw iw
  exact ⟨_, by simp [insert_subset_iff], it⟩

end Conway99.Independent
