import Mathlib.Tactic
import spec_v4.certificates.ErdosStraus_RecursiveDescent

/-!
# ErdosStraus_MordellPrimes_100k.lean -- 500x bounded Erdős–Straus range

Combines the conditional Mordell prime reduction theorem with exact witness
certificates for every Mordell-class prime p <= 100,000.

## Epistemic Boundary: FORMAL_FINITE_THEOREM
Scope: FORMAL_FINITE_THEOREM -- `erdos_straus_all_integers_up_to_100000` proves
`∀ n, 2 ≤ n → n ≤ 100000 → IsErdosStrausDecomposable n` unconditionally.
This is a 500x upgrade of the legacy n <= 200 explicit range. Witnesses are
stored only for the 273 Mordell-class primes <= 100,000; every other
integer in the range is handled by the general residue families or
multiplicative scaling. The unbounded conjecture
`∀ n ≥ 2, IsErdosStrausDecomposable n` stays OPEN.
-/

namespace Math30.Certificates

/-- Mordell residue 1 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_1_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 1) :
    IsErdosStrausDecomposable p := by
  have h2521 : IsErdosStrausDecomposable 2521 := by
    refine ⟨636, 70588, 5611746, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3361 : IsErdosStrausDecomposable 3361 := by
    refine ⟨841, 942210, 91836266490, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4201 : IsErdosStrausDecomposable 4201 := by
    refine ⟨1053, 403296, 141556896, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5881 : IsErdosStrausDecomposable 5881 := by
    refine ⟨1473, 788054, 1160803542, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h7561 : IsErdosStrausDecomposable 7561 := by
    refine ⟨1895, 756100, 286561900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9241 : IsErdosStrausDecomposable 9241 := by
    refine ⟨2312, 3053574, 6639547608, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h12601 : IsErdosStrausDecomposable 12601 := by
    refine ⟨3151, 13235296, 3835893192608, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h13441 : IsErdosStrausDecomposable 13441 := by
    refine ⟨3362, 6455532, 3557521030092, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h14281 : IsErdosStrausDecomposable 14281 := by
    refine ⟨3572, 7287397, 7909420058332, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h15121 : IsErdosStrausDecomposable 15121 := by
    refine ⟨3782, 8169669, 7659081026838, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h18481 : IsErdosStrausDecomposable 18481 := by
    refine ⟨4625, 4620250, 170949250, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h20161 : IsErdosStrausDecomposable 20161 := by
    refine ⟨5041, 33877224, 48492908627544, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21001 : IsErdosStrausDecomposable 21001 := by
    refine ⟨5251, 36758780, 45546297188020, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21841 : IsErdosStrausDecomposable 21841 := by
    refine ⟨5463, 10847090, 2132201634210, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h26041 : IsErdosStrausDecomposable 26041 := by
    refine ⟨6511, 56517778, 25020250767266, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h26881 : IsErdosStrausDecomposable 26881 := by
    refine ⟨6721, 60222416, 231493943322928, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h29401 : IsErdosStrausDecomposable 29401 := by
    refine ⟨7353, 19653236, 98808039369756, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h30241 : IsErdosStrausDecomposable 30241 := by
    refine ⟨7562, 32668923, 393200478376314, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h31081 : IsErdosStrausDecomposable 31081 := by
    refine ⟨7774, 16111615, 77040785510, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33601 : IsErdosStrausDecomposable 33601 := by
    refine ⟨8403, 25671164, 215714791092, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h35281 : IsErdosStrausDecomposable 35281 := by
    refine ⟨8823, 28298574, 172723544147862, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h41161 : IsErdosStrausDecomposable 41161 := by
    refine ⟨10291, 141196034, 238282568174434, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h42841 : IsErdosStrausDecomposable 42841 := by
    refine ⟨10712, 65558985, 292095697544040, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h45361 : IsErdosStrausDecomposable 45361 := by
    refine ⟨11341, 171480044, 85563569034724, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h47041 : IsErdosStrausDecomposable 47041 := by
    refine ⟨11765, 29128330, 17812935029890, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h47881 : IsErdosStrausDecomposable 47881 := by
    refine ⟨11972, 81921403, 214930339564, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h51241 : IsErdosStrausDecomposable 51241 := by
    refine ⟨12811, 218816336, 257884461078448, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h52081 : IsErdosStrausDecomposable 52081 := by
    refine ⟨13021, 226049050, 341412956618450, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h54601 : IsErdosStrausDecomposable 54601 := by
    refine ⟨13651, 248452756, 10893312451075868, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h55441 : IsErdosStrausDecomposable 55441 := by
    refine ⟨13861, 256155956, 1178728015597468, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h63841 : IsErdosStrausDecomposable 63841 := by
    refine ⟨15961, 339655884, 238523684194884, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h65521 : IsErdosStrausDecomposable 65521 := by
    refine ⟨16383, 99854004, 4293722172, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h66361 : IsErdosStrausDecomposable 66361 := by
    refine ⟨16591, 366998568, 1144656422639256, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h68041 : IsErdosStrausDecomposable 68041 := by
    refine ⟨17013, 122609882, 742599474, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h68881 : IsErdosStrausDecomposable 68881 := by
    refine ⟨17221, 395400238, 463004584492526, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h74761 : IsErdosStrausDecomposable 74761 := by
    refine ⟨18694, 93180243, 1071730484142, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h76441 : IsErdosStrausDecomposable 76441 := by
    refine ⟨19111, 486954870, 1079476199312430, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h78121 : IsErdosStrausDecomposable 78121 := by
    refine ⟨19532, 217979947, 1294189669408612, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h79801 : IsErdosStrausDecomposable 79801 := by
    refine ⟨19951, 530703344, 3006896686372624, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h89041 : IsErdosStrausDecomposable 89041 := by
    refine ⟨22261, 660713966, 6647861443866478, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h92401 : IsErdosStrausDecomposable 92401 := by
    refine ⟨23103, 194067314, 2743598123779842, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h93241 : IsErdosStrausDecomposable 93241 := by
    refine ⟨23312, 310519177, 14360746816997872, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h96601 : IsErdosStrausDecomposable 96601 := by
    refine ⟨24153, 272608022, 955770294, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h97441 : IsErdosStrausDecomposable 97441 := by
    refine ⟨24361, 791253878, 1310709675145366, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h99961 : IsErdosStrausDecomposable 99961 := by
    refine ⟨24998, 80781037, 37470780694, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 1 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 2521 := by omega
    subst p
    exact h2521
  · have hp_eq : p = 3361 := by omega
    subst p
    exact h3361
  · have hp_eq : p = 4201 := by omega
    subst p
    exact h4201
  · have hp_eq : p = 5041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 5881 := by omega
    subst p
    exact h5881
  · have hp_eq : p = 6721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7561 := by omega
    subst p
    exact h7561
  · have hp_eq : p = 8401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 9241 := by omega
    subst p
    exact h9241
  · have hp_eq : p = 10081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 10921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12601 := by omega
    subst p
    exact h12601
  · have hp_eq : p = 13441 := by omega
    subst p
    exact h13441
  · have hp_eq : p = 14281 := by omega
    subst p
    exact h14281
  · have hp_eq : p = 15121 := by omega
    subst p
    exact h15121
  · have hp_eq : p = 15961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 16801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 17641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 18481 := by omega
    subst p
    exact h18481
  · have hp_eq : p = 19321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 20161 := by omega
    subst p
    exact h20161
  · have hp_eq : p = 21001 := by omega
    subst p
    exact h21001
  · have hp_eq : p = 21841 := by omega
    subst p
    exact h21841
  · have hp_eq : p = 22681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 23521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 24361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 25201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 26041 := by omega
    subst p
    exact h26041
  · have hp_eq : p = 26881 := by omega
    subst p
    exact h26881
  · have hp_eq : p = 27721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 28561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 29401 := by omega
    subst p
    exact h29401
  · have hp_eq : p = 30241 := by omega
    subst p
    exact h30241
  · have hp_eq : p = 31081 := by omega
    subst p
    exact h31081
  · have hp_eq : p = 31921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33601 := by omega
    subst p
    exact h33601
  · have hp_eq : p = 34441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 35281 := by omega
    subst p
    exact h35281
  · have hp_eq : p = 36121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 36961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 38641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 40321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 41161 := by omega
    subst p
    exact h41161
  · have hp_eq : p = 42001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 42841 := by omega
    subst p
    exact h42841
  · have hp_eq : p = 43681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 44521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 45361 := by omega
    subst p
    exact h45361
  · have hp_eq : p = 46201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 47041 := by omega
    subst p
    exact h47041
  · have hp_eq : p = 47881 := by omega
    subst p
    exact h47881
  · have hp_eq : p = 48721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 49561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 50401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 51241 := by omega
    subst p
    exact h51241
  · have hp_eq : p = 52081 := by omega
    subst p
    exact h52081
  · have hp_eq : p = 52921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 53761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 54601 := by omega
    subst p
    exact h54601
  · have hp_eq : p = 55441 := by omega
    subst p
    exact h55441
  · have hp_eq : p = 56281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 57121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 57961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 58801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 59641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 60481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 61321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 62161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63841 := by omega
    subst p
    exact h63841
  · have hp_eq : p = 64681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 65521 := by omega
    subst p
    exact h65521
  · have hp_eq : p = 66361 := by omega
    subst p
    exact h66361
  · have hp_eq : p = 67201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 68041 := by omega
    subst p
    exact h68041
  · have hp_eq : p = 68881 := by omega
    subst p
    exact h68881
  · have hp_eq : p = 69721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 71401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 72241 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74761 := by omega
    subst p
    exact h74761
  · have hp_eq : p = 75601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 76441 := by omega
    subst p
    exact h76441
  · have hp_eq : p = 77281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 78121 := by omega
    subst p
    exact h78121
  · have hp_eq : p = 78961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79801 := by omega
    subst p
    exact h79801
  · have hp_eq : p = 80641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 81481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 82321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 83161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 84001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 84841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 86521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 87361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 88201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 89041 := by omega
    subst p
    exact h89041
  · have hp_eq : p = 89881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 90721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 91561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 92401 := by omega
    subst p
    exact h92401
  · have hp_eq : p = 93241 := by omega
    subst p
    exact h93241
  · have hp_eq : p = 94081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 94921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 95761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96601 := by omega
    subst p
    exact h96601
  · have hp_eq : p = 97441 := by omega
    subst p
    exact h97441
  · have hp_eq : p = 98281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 99121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 99961 := by omega
    subst p
    exact h99961

/-- Mordell residue 121 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_121_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 121) :
    IsErdosStrausDecomposable p := by
  have h1801 : IsErdosStrausDecomposable 1801 := by
    refine ⟨451, 270764, 5364105604, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h6841 : IsErdosStrausDecomposable 6841 := by
    refine ⟨1711, 3901670, 774048409630, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h7681 : IsErdosStrausDecomposable 7681 := by
    refine ⟨1921, 4918438, 642234878726, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8521 : IsErdosStrausDecomposable 8521 := by
    refine ⟨2132, 2595259, 1149938500828, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h12721 : IsErdosStrausDecomposable 12721 := by
    refine ⟨3185, 2132442, 6646064697090, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h14401 : IsErdosStrausDecomposable 14401 := by
    refine ⟨3605, 2736190, 1972792990, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h15241 : IsErdosStrausDecomposable 15241 := by
    refine ⟨3813, 6614594, 26245002, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h16921 : IsErdosStrausDecomposable 16921 := by
    refine ⟨4233, 6511516, 5619249474036, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h17761 : IsErdosStrausDecomposable 17761 := by
    refine ⟨4443, 7175444, 31880497692, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h19441 : IsErdosStrausDecomposable 19441 := by
    refine ⟨4862, 13550377, 3875407822, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21121 : IsErdosStrausDecomposable 21121 := by
    refine ⟨5282, 15937323, 12791263565154, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21961 : IsErdosStrausDecomposable 21961 := by
    refine ⟨5491, 40195956, 285126114878268, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h24481 : IsErdosStrausDecomposable 24481 := by
    refine ⟨6123, 13627016, 157127002965816, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h25321 : IsErdosStrausDecomposable 25321 := by
    refine ⟨6333, 14584896, 30788715456, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h26161 : IsErdosStrausDecomposable 26161 := by
    refine ⟨6546, 7455885, 5422913690, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33721 : IsErdosStrausDecomposable 33721 := by
    refine ⟨8432, 40768689, 11089083408, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h35401 : IsErdosStrausDecomposable 35401 := by
    refine ⟨8851, 104444806, 195964880591918, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h36241 : IsErdosStrausDecomposable 36241 := by
    refine ⟨9061, 109459914, 876693020263554, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h41281 : IsErdosStrausDecomposable 41281 := by
    refine ⟨10322, 60871785, 1995201436328490, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h42961 : IsErdosStrausDecomposable 42961 := by
    refine ⟨10741, 153814856, 151984920658168, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h43801 : IsErdosStrausDecomposable 43801 := by
    refine ⟨10951, 159888328, 329153626772216, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h44641 : IsErdosStrausDecomposable 44641 := by
    refine ⟨11163, 45302504, 370089881834712, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h45481 : IsErdosStrausDecomposable 45481 := by
    refine ⟨11371, 172388196, 650752166008908, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h47161 : IsErdosStrausDecomposable 47161 := by
    refine ⟨11795, 29711430, 2002550382, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h49681 : IsErdosStrausDecomposable 49681 := by
    refine ⟨12423, 56107924, 342862225986012, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h51361 : IsErdosStrausDecomposable 51361 := by
    refine ⟨12843, 60092370, 28583937330, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h52201 : IsErdosStrausDecomposable 52201 := by
    refine ⟨13052, 97332529, 264204478009108, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h53881 : IsErdosStrausDecomposable 53881 := by
    refine ⟨13476, 31574266, 212747404308, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h54721 : IsErdosStrausDecomposable 54721 := by
    refine ⟨13683, 68072924, 931441819092, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h56401 : IsErdosStrausDecomposable 56401 := by
    refine ⟨14101, 265103580, 882174313919220, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h57241 : IsErdosStrausDecomposable 57241 := by
    refine ⟨14311, 273059084, 171931925299684, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h58921 : IsErdosStrausDecomposable 58921 := by
    refine ⟨14735, 45695340, 3769381179396, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h60601 : IsErdosStrausDecomposable 60601 := by
    refine ⟨15155, 48359598, 104698529670, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h61441 : IsErdosStrausDecomposable 61441 := by
    refine ⟨15363, 85810890, 47450762032410, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h68161 : IsErdosStrausDecomposable 68161 := by
    refine ⟨17043, 105606176, 9436869779222496, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h69001 : IsErdosStrausDecomposable 69001 := by
    refine ⟨17252, 172295497, 13094457772, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h75721 : IsErdosStrausDecomposable 75721 := by
    refine ⟨18931, 477825324, 397995524944644, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h76561 : IsErdosStrausDecomposable 76561 := by
    refine ⟨19142, 215519215, 7327653310, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h78241 : IsErdosStrausDecomposable 78241 := by
    refine ⟨19564, 102047138, 1069892196650572, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h80761 : IsErdosStrausDecomposable 80761 := by
    refine ⟨20193, 266672822, 333865974, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h84121 : IsErdosStrausDecomposable 84121 := by
    refine ⟨21033, 160855710, 2970294844590, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h84961 : IsErdosStrausDecomposable 84961 := by
    refine ⟨21241, 601552844, 562193842969924, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h87481 : IsErdosStrausDecomposable 87481 := by
    refine ⟨21878, 61739716, 5401052095396, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h88321 : IsErdosStrausDecomposable 88321 := by
    refine ⟨22081, 650072104, 4076466299114264, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h90001 : IsErdosStrausDecomposable 90001 := by
    refine ⟨22503, 184142046, 1381249487046, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h90841 : IsErdosStrausDecomposable 90841 := by
    refine ⟨22712, 294740137, 3641330474789512, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h94201 : IsErdosStrausDecomposable 94201 := by
    refine ⟨23551, 739509964, 766288359306404, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h95881 : IsErdosStrausDecomposable 95881 := by
    refine ⟨23972, 328351399, 1637098345350988, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h97561 : IsErdosStrausDecomposable 97561 := by
    refine ⟨24393, 275122020, 1012683180, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h99241 : IsErdosStrausDecomposable 99241 := by
    refine ⟨24813, 223887696, 1851775133616, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1801 := by omega
    subst p
    exact h1801
  · have hp_eq : p = 2641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 3481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 4321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 5161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 6001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 6841 := by omega
    subst p
    exact h6841
  · have hp_eq : p = 7681 := by omega
    subst p
    exact h7681
  · have hp_eq : p = 8521 := by omega
    subst p
    exact h8521
  · have hp_eq : p = 9361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 10201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12721 := by omega
    subst p
    exact h12721
  · have hp_eq : p = 13561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 14401 := by omega
    subst p
    exact h14401
  · have hp_eq : p = 15241 := by omega
    subst p
    exact h15241
  · have hp_eq : p = 16081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 16921 := by omega
    subst p
    exact h16921
  · have hp_eq : p = 17761 := by omega
    subst p
    exact h17761
  · have hp_eq : p = 18601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 19441 := by omega
    subst p
    exact h19441
  · have hp_eq : p = 20281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 21121 := by omega
    subst p
    exact h21121
  · have hp_eq : p = 21961 := by omega
    subst p
    exact h21961
  · have hp_eq : p = 22801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 23641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 24481 := by omega
    subst p
    exact h24481
  · have hp_eq : p = 25321 := by omega
    subst p
    exact h25321
  · have hp_eq : p = 26161 := by omega
    subst p
    exact h26161
  · have hp_eq : p = 27001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 27841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 28681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 29521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 30361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 31201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33721 := by omega
    subst p
    exact h33721
  · have hp_eq : p = 34561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 35401 := by omega
    subst p
    exact h35401
  · have hp_eq : p = 36241 := by omega
    subst p
    exact h36241
  · have hp_eq : p = 37081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 38761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 40441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 41281 := by omega
    subst p
    exact h41281
  · have hp_eq : p = 42121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 42961 := by omega
    subst p
    exact h42961
  · have hp_eq : p = 43801 := by omega
    subst p
    exact h43801
  · have hp_eq : p = 44641 := by omega
    subst p
    exact h44641
  · have hp_eq : p = 45481 := by omega
    subst p
    exact h45481
  · have hp_eq : p = 46321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 47161 := by omega
    subst p
    exact h47161
  · have hp_eq : p = 48001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 48841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 49681 := by omega
    subst p
    exact h49681
  · have hp_eq : p = 50521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 51361 := by omega
    subst p
    exact h51361
  · have hp_eq : p = 52201 := by omega
    subst p
    exact h52201
  · have hp_eq : p = 53041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 53881 := by omega
    subst p
    exact h53881
  · have hp_eq : p = 54721 := by omega
    subst p
    exact h54721
  · have hp_eq : p = 55561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 56401 := by omega
    subst p
    exact h56401
  · have hp_eq : p = 57241 := by omega
    subst p
    exact h57241
  · have hp_eq : p = 58081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 58921 := by omega
    subst p
    exact h58921
  · have hp_eq : p = 59761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 60601 := by omega
    subst p
    exact h60601
  · have hp_eq : p = 61441 := by omega
    subst p
    exact h61441
  · have hp_eq : p = 62281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 65641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 66481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 67321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 68161 := by omega
    subst p
    exact h68161
  · have hp_eq : p = 69001 := by omega
    subst p
    exact h69001
  · have hp_eq : p = 69841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 71521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 72361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 75721 := by omega
    subst p
    exact h75721
  · have hp_eq : p = 76561 := by omega
    subst p
    exact h76561
  · have hp_eq : p = 77401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 78241 := by omega
    subst p
    exact h78241
  · have hp_eq : p = 79081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80761 := by omega
    subst p
    exact h80761
  · have hp_eq : p = 81601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 82441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 83281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 84121 := by omega
    subst p
    exact h84121
  · have hp_eq : p = 84961 := by omega
    subst p
    exact h84961
  · have hp_eq : p = 85801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 86641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 87481 := by omega
    subst p
    exact h87481
  · have hp_eq : p = 88321 := by omega
    subst p
    exact h88321
  · have hp_eq : p = 89161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 90001 := by omega
    subst p
    exact h90001
  · have hp_eq : p = 90841 := by omega
    subst p
    exact h90841
  · have hp_eq : p = 91681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 92521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 93361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 94201 := by omega
    subst p
    exact h94201
  · have hp_eq : p = 95041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 95881 := by omega
    subst p
    exact h95881
  · have hp_eq : p = 96721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 97561 := by omega
    subst p
    exact h97561
  · have hp_eq : p = 98401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 99241 := by omega
    subst p
    exact h99241
  · have hp_eq : p = 100081 := by omega
    exfalso
    omega

/-- Mordell residue 169 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_169_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 169) :
    IsErdosStrausDecomposable p := by
  have h1009 : IsErdosStrausDecomposable 1009 := by
    refine ⟨253, 85100, 944524900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h2689 : IsErdosStrausDecomposable 2689 := by
    refine ⟨676, 121186, 8472598004, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3529 : IsErdosStrausDecomposable 3529 := by
    refine ⟨884, 446199, 370502652, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5209 : IsErdosStrausDecomposable 5209 := by
    refine ⟨1305, 617990, 28971989190, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h14449 : IsErdosStrausDecomposable 14449 := by
    refine ⟨3614, 7459852, 1401236220124, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h15289 : IsErdosStrausDecomposable 15289 := by
    refine ⟨3825, 5718086, 75680550, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h19489 : IsErdosStrausDecomposable 19489 := by
    refine ⟨4873, 31656780, 6786548839620, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21169 : IsErdosStrausDecomposable 21169 := by
    refine ⟨5300, 3619899, 19185464700, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h23689 : IsErdosStrausDecomposable 23689 := by
    refine ⟨5925, 12759764, 22669953704700, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h26209 : IsErdosStrausDecomposable 26209 := by
    refine ⟨6555, 15620564, 102392797020, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h28729 : IsErdosStrausDecomposable 28729 := by
    refine ⟨7183, 68787020, 21738005273380, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h29569 : IsErdosStrausDecomposable 29569 := by
    refine ⟨7395, 19879732, 304046790780, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h31249 : IsErdosStrausDecomposable 31249 := by
    refine ⟨7818, 10624660, 41531795940, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h32089 : IsErdosStrausDecomposable 32089 := by
    refine ⟨8023, 85816720, 195517863693680, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33769 : IsErdosStrausDecomposable 33769 := by
    refine ⟨8445, 26002130, 8783519514, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h35449 : IsErdosStrausDecomposable 35449 := by
    refine ⟨8865, 28571894, 253289840310, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h42169 : IsErdosStrausDecomposable 42169 := by
    refine ⟨10545, 40566578, 11561474730, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h48049 : IsErdosStrausDecomposable 48049 := by
    refine ⟨12013, 192404310, 379038222338790, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h48889 : IsErdosStrausDecomposable 48889 := by
    refine ⟨12223, 199190322, 165549666088386, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h52249 : IsErdosStrausDecomposable 52249 := by
    refine ⟨13065, 62176310, 32493339606, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h53089 : IsErdosStrausDecomposable 53089 := by
    refine ⟨13277, 37905546, 1741425378, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h55609 : IsErdosStrausDecomposable 55609 := by
    refine ⟨13907, 40705788, 566095393716, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h58129 : IsErdosStrausDecomposable 58129 := by
    refine ⟨14534, 120692416, 3921792762362176, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h59809 : IsErdosStrausDecomposable 59809 := by
    refine ⟨14955, 81340240, 243288657840, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h60649 : IsErdosStrausDecomposable 60649 := by
    refine ⟨15163, 306540348, 1096890568385268, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h64849 : IsErdosStrausDecomposable 64849 := by
    refine ⟨16218, 49609485, 584289490, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h66529 : IsErdosStrausDecomposable 66529 := by
    refine ⟨16637, 58254900, 507708871715100, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h67369 : IsErdosStrausDecomposable 67369 := by
    refine ⟨16850, 36618420, 12334731684900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h68209 : IsErdosStrausDecomposable 68209 := by
    refine ⟨17056, 77558183, 2200709099366752, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h70729 : IsErdosStrausDecomposable 70729 := by
    refine ⟨17685, 113873690, 80554248306, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h71569 : IsErdosStrausDecomposable 71569 := by
    refine ⟨17893, 426861578, 885951632000578, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h74929 : IsErdosStrausDecomposable 74929 := by
    refine ⟨18733, 467881696, 5013280786740512, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h80809 : IsErdosStrausDecomposable 80809 := by
    refine ⟨20203, 544194818, 3913849675250818, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h81649 : IsErdosStrausDecomposable 81649 := by
    refine ⟨20413, 555567062, 6214524821197606, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h85009 : IsErdosStrausDecomposable 85009 := by
    refine ⟨21253, 602232226, 2713343442901802, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h86689 : IsErdosStrausDecomposable 86689 := by
    refine ⟨21675, 170950708, 217962152700, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h89209 : IsErdosStrausDecomposable 89209 := by
    refine ⟨22304, 284247055, 47731568055520, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h92569 : IsErdosStrausDecomposable 92569 := by
    refine ⟨23146, 142840143, 4310557558341642, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h95089 : IsErdosStrausDecomposable 95089 := by
    refine ⟨23777, 119002056, 2493308890488, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h95929 : IsErdosStrausDecomposable 95929 := by
    refine ⟨23983, 766888678, 2133439055763998, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h96769 : IsErdosStrausDecomposable 96769 := by
    refine ⟨24195, 212891800, 1030183420200, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h97609 : IsErdosStrausDecomposable 97609 := by
    refine ⟨24403, 793984496, 1782500751411472, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h99289 : IsErdosStrausDecomposable 99289 := by
    refine ⟨24827, 133245838, 4930096006, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1009 := by omega
    subst p
    exact h1009
  · have hp_eq : p = 1849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 2689 := by omega
    subst p
    exact h2689
  · have hp_eq : p = 3529 := by omega
    subst p
    exact h3529
  · have hp_eq : p = 4369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 5209 := by omega
    subst p
    exact h5209
  · have hp_eq : p = 6049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 6889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 8569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 9409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 10249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 13609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 14449 := by omega
    subst p
    exact h14449
  · have hp_eq : p = 15289 := by omega
    subst p
    exact h15289
  · have hp_eq : p = 16129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 16969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 17809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 18649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 19489 := by omega
    subst p
    exact h19489
  · have hp_eq : p = 20329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 21169 := by omega
    subst p
    exact h21169
  · have hp_eq : p = 22009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 22849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 23689 := by omega
    subst p
    exact h23689
  · have hp_eq : p = 24529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 25369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 26209 := by omega
    subst p
    exact h26209
  · have hp_eq : p = 27049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 27889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 28729 := by omega
    subst p
    exact h28729
  · have hp_eq : p = 29569 := by omega
    subst p
    exact h29569
  · have hp_eq : p = 30409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 31249 := by omega
    subst p
    exact h31249
  · have hp_eq : p = 32089 := by omega
    subst p
    exact h32089
  · have hp_eq : p = 32929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33769 := by omega
    subst p
    exact h33769
  · have hp_eq : p = 34609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 35449 := by omega
    subst p
    exact h35449
  · have hp_eq : p = 36289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 38809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 40489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 41329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 42169 := by omega
    subst p
    exact h42169
  · have hp_eq : p = 43009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 43849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 44689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 45529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 46369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 47209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 48049 := by omega
    subst p
    exact h48049
  · have hp_eq : p = 48889 := by omega
    subst p
    exact h48889
  · have hp_eq : p = 49729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 50569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 51409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 52249 := by omega
    subst p
    exact h52249
  · have hp_eq : p = 53089 := by omega
    subst p
    exact h53089
  · have hp_eq : p = 53929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 54769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 55609 := by omega
    subst p
    exact h55609
  · have hp_eq : p = 56449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 57289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 58129 := by omega
    subst p
    exact h58129
  · have hp_eq : p = 58969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 59809 := by omega
    subst p
    exact h59809
  · have hp_eq : p = 60649 := by omega
    subst p
    exact h60649
  · have hp_eq : p = 61489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 62329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64849 := by omega
    subst p
    exact h64849
  · have hp_eq : p = 65689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 66529 := by omega
    subst p
    exact h66529
  · have hp_eq : p = 67369 := by omega
    subst p
    exact h67369
  · have hp_eq : p = 68209 := by omega
    subst p
    exact h68209
  · have hp_eq : p = 69049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 69889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70729 := by omega
    subst p
    exact h70729
  · have hp_eq : p = 71569 := by omega
    subst p
    exact h71569
  · have hp_eq : p = 72409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74929 := by omega
    subst p
    exact h74929
  · have hp_eq : p = 75769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 76609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 77449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 78289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80809 := by omega
    subst p
    exact h80809
  · have hp_eq : p = 81649 := by omega
    subst p
    exact h81649
  · have hp_eq : p = 82489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 83329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 84169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85009 := by omega
    subst p
    exact h85009
  · have hp_eq : p = 85849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 86689 := by omega
    subst p
    exact h86689
  · have hp_eq : p = 87529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 88369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 89209 := by omega
    subst p
    exact h89209
  · have hp_eq : p = 90049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 90889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 91729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 92569 := by omega
    subst p
    exact h92569
  · have hp_eq : p = 93409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 94249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 95089 := by omega
    subst p
    exact h95089
  · have hp_eq : p = 95929 := by omega
    subst p
    exact h95929
  · have hp_eq : p = 96769 := by omega
    subst p
    exact h96769
  · have hp_eq : p = 97609 := by omega
    subst p
    exact h97609
  · have hp_eq : p = 98449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 99289 := by omega
    subst p
    exact h99289
  · have hp_eq : p = 100129 := by omega
    exfalso
    omega

/-- Mordell residue 289 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_289_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 289) :
    IsErdosStrausDecomposable p := by
  have h1129 : IsErdosStrausDecomposable 1129 := by
    refine ⟨285, 29354, 8365890, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8689 : IsErdosStrausDecomposable 8689 := by
    refine ⟨2173, 6293750, 2242142143750, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h10369 : IsErdosStrausDecomposable 10369 := by
    refine ⟨2595, 2447084, 6350182980, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h12049 : IsErdosStrausDecomposable 12049 := by
    refine ⟨3013, 12101256, 3353584771512, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h12889 : IsErdosStrausDecomposable 12889 := by
    refine ⟨3223, 13847180, 1963239333220, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h13729 : IsErdosStrausDecomposable 13729 := by
    refine ⟨3434, 6933145, 235726930, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h16249 : IsErdosStrausDecomposable 16249 := by
    refine ⟨4063, 22006642, 6078960739586, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h17929 : IsErdosStrausDecomposable 17929 := by
    refine ⟨4484, 11635921, 884329996, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h19609 : IsErdosStrausDecomposable 19609 := by
    refine ⟨4905, 8745614, 42897236670, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h22129 : IsErdosStrausDecomposable 22129 := by
    refine ⟨5533, 40813420, 9934761882980, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h30529 : IsErdosStrausDecomposable 30529 := by
    refine ⟨7633, 77676102, 40313353205286, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33049 : IsErdosStrausDecomposable 33049 := by
    refine ⟨8265, 24918946, 7101899610, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33889 : IsErdosStrausDecomposable 33889 := by
    refine ⟨8474, 41025087, 52831368587034, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h34729 : IsErdosStrausDecomposable 34729 := by
    refine ⟨8684, 43083829, 77805431461732, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h35569 : IsErdosStrausDecomposable 35569 := by
    refine ⟨8895, 28810890, 17084857770, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h39769 : IsErdosStrausDecomposable 39769 := by
    refine ⟨9945, 36189790, 5537037870, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h40609 : IsErdosStrausDecomposable 40609 := by
    refine ⟨10153, 137434416, 798093610506192, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h43969 : IsErdosStrausDecomposable 43969 := by
    refine ⟨10995, 43969000, 96687831000, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h44809 : IsErdosStrausDecomposable 44809 := by
    refine ⟨11203, 167331962, 127465624049386, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h46489 : IsErdosStrausDecomposable 46489 := by
    refine ⟨11623, 180113948, 494025722385748, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h49009 : IsErdosStrausDecomposable 49009 := by
    refine ⟨12255, 54792062, 15615737670, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h52369 : IsErdosStrausDecomposable 52369 := by
    refine ⟨13098, 32940101, 315156642, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h54049 : IsErdosStrausDecomposable 54049 := by
    refine ⟨13515, 80208716, 385909860, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h56569 : IsErdosStrausDecomposable 56569 := by
    refine ⟨14144, 114439087, 95213320384, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h59929 : IsErdosStrausDecomposable 59929 := by
    refine ⟨14986, 60108787, 15267631898, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h61609 : IsErdosStrausDecomposable 61609 := by
    refine ⟨15405, 86280640, 207310894040640, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h64969 : IsErdosStrausDecomposable 64969 := by
    refine ⟨16244, 151052925, 79151732700, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h65809 : IsErdosStrausDecomposable 65809 := by
    refine ⟨16454, 154688817, 386836821602214, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h67489 : IsErdosStrausDecomposable 67489 := by
    refine ⟨16873, 379580752, 1204023692471216, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h68329 : IsErdosStrausDecomposable 68329 := by
    refine ⟨17083, 389088620, 292446399475780, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h70009 : IsErdosStrausDecomposable 70009 := by
    refine ⟨17503, 408456096, 657698864971872, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h70849 : IsErdosStrausDecomposable 70849 := by
    refine ⟨17714, 184561645, 6275095930, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h73369 : IsErdosStrausDecomposable 73369 := by
    refine ⟨18343, 448602550, 7273888028499950, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h74209 : IsErdosStrausDecomposable 74209 := by
    refine ⟨18558, 59886663, 370458897318, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h77569 : IsErdosStrausDecomposable 77569 := by
    refine ⟨19393, 501431886, 18397604593508382, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h80929 : IsErdosStrausDecomposable 80929 := by
    refine ⟨20235, 149394934, 42577556190, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h81769 : IsErdosStrausDecomposable 81769 := by
    refine ⟨20444, 241954471, 18388539796, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h82609 : IsErdosStrausDecomposable 82609 := by
    refine ⟨20655, 157287536, 11241432720, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h83449 : IsErdosStrausDecomposable 83449 := by
    refine ⟨20865, 158386202, 254209854210, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h87649 : IsErdosStrausDecomposable 87649 := by
    refine ⟨21913, 640217942, 953945860772086, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h89329 : IsErdosStrausDecomposable 89329 := by
    refine ⟨22333, 664995176, 1366277143768792, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h91009 : IsErdosStrausDecomposable 91009 := by
    refine ⟨22754, 300602727, 18637369074, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h93529 : IsErdosStrausDecomposable 93529 := by
    refine ⟨23385, 198842654, 4649935463790, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h97729 : IsErdosStrausDecomposable 97729 := by
    refine ⟨24433, 795937706, 4122668391692722, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h99409 : IsErdosStrausDecomposable 99409 := by
    refine ⟨24853, 823537578, 2374144365650658, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1129 := by omega
    subst p
    exact h1129
  · have hp_eq : p = 1969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 2809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 3649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 4489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 5329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 6169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 8689 := by omega
    subst p
    exact h8689
  · have hp_eq : p = 9529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 10369 := by omega
    subst p
    exact h10369
  · have hp_eq : p = 11209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12049 := by omega
    subst p
    exact h12049
  · have hp_eq : p = 12889 := by omega
    subst p
    exact h12889
  · have hp_eq : p = 13729 := by omega
    subst p
    exact h13729
  · have hp_eq : p = 14569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 15409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 16249 := by omega
    subst p
    exact h16249
  · have hp_eq : p = 17089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 17929 := by omega
    subst p
    exact h17929
  · have hp_eq : p = 18769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 19609 := by omega
    subst p
    exact h19609
  · have hp_eq : p = 20449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 21289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 22129 := by omega
    subst p
    exact h22129
  · have hp_eq : p = 22969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 23809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 24649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 25489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 26329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 27169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 28009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 28849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 29689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 30529 := by omega
    subst p
    exact h30529
  · have hp_eq : p = 31369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33049 := by omega
    subst p
    exact h33049
  · have hp_eq : p = 33889 := by omega
    subst p
    exact h33889
  · have hp_eq : p = 34729 := by omega
    subst p
    exact h34729
  · have hp_eq : p = 35569 := by omega
    subst p
    exact h35569
  · have hp_eq : p = 36409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 38089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 38929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39769 := by omega
    subst p
    exact h39769
  · have hp_eq : p = 40609 := by omega
    subst p
    exact h40609
  · have hp_eq : p = 41449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 42289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 43129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 43969 := by omega
    subst p
    exact h43969
  · have hp_eq : p = 44809 := by omega
    subst p
    exact h44809
  · have hp_eq : p = 45649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 46489 := by omega
    subst p
    exact h46489
  · have hp_eq : p = 47329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 48169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 49009 := by omega
    subst p
    exact h49009
  · have hp_eq : p = 49849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 50689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 51529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 52369 := by omega
    subst p
    exact h52369
  · have hp_eq : p = 53209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 54049 := by omega
    subst p
    exact h54049
  · have hp_eq : p = 54889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 55729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 56569 := by omega
    subst p
    exact h56569
  · have hp_eq : p = 57409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 58249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 59089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 59929 := by omega
    subst p
    exact h59929
  · have hp_eq : p = 60769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 61609 := by omega
    subst p
    exact h61609
  · have hp_eq : p = 62449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64969 := by omega
    subst p
    exact h64969
  · have hp_eq : p = 65809 := by omega
    subst p
    exact h65809
  · have hp_eq : p = 66649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 67489 := by omega
    subst p
    exact h67489
  · have hp_eq : p = 68329 := by omega
    subst p
    exact h68329
  · have hp_eq : p = 69169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70009 := by omega
    subst p
    exact h70009
  · have hp_eq : p = 70849 := by omega
    subst p
    exact h70849
  · have hp_eq : p = 71689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 72529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73369 := by omega
    subst p
    exact h73369
  · have hp_eq : p = 74209 := by omega
    subst p
    exact h74209
  · have hp_eq : p = 75049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 75889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 76729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 77569 := by omega
    subst p
    exact h77569
  · have hp_eq : p = 78409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80929 := by omega
    subst p
    exact h80929
  · have hp_eq : p = 81769 := by omega
    subst p
    exact h81769
  · have hp_eq : p = 82609 := by omega
    subst p
    exact h82609
  · have hp_eq : p = 83449 := by omega
    subst p
    exact h83449
  · have hp_eq : p = 84289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 86809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 87649 := by omega
    subst p
    exact h87649
  · have hp_eq : p = 88489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 89329 := by omega
    subst p
    exact h89329
  · have hp_eq : p = 90169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 91009 := by omega
    subst p
    exact h91009
  · have hp_eq : p = 91849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 92689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 93529 := by omega
    subst p
    exact h93529
  · have hp_eq : p = 94369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 95209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 97729 := by omega
    subst p
    exact h97729
  · have hp_eq : p = 98569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 99409 := by omega
    subst p
    exact h99409
  · have hp_eq : p = 100249 := by omega
    exfalso
    omega

/-- Mordell residue 361 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_361_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 361) :
    IsErdosStrausDecomposable p := by
  have h1201 : IsErdosStrausDecomposable 1201 := by
    refine ⟨306, 15980, 172727820, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4561 : IsErdosStrausDecomposable 4561 := by
    refine ⟨1143, 474344, 542175192, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8761 : IsErdosStrausDecomposable 8761 := by
    refine ⟨2193, 1787244, 76851492, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9601 : IsErdosStrausDecomposable 9601 := by
    refine ⟨2405, 1248130, 46180810, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h19681 : IsErdosStrausDecomposable 19681 := by
    refine ⟨4923, 8856450, 1614826050, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h20521 : IsErdosStrausDecomposable 20521 := by
    refine ⟨5133, 9685912, 842674344, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h23041 : IsErdosStrausDecomposable 23041 := by
    refine ⟨5763, 12073484, 69579488292, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h25561 : IsErdosStrausDecomposable 25561 := by
    refine ⟨6391, 54453478, 107175172039166, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h27241 : IsErdosStrausDecomposable 27241 := by
    refine ⟨6812, 26559975, 13917426900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h28081 : IsErdosStrausDecomposable 28081 := by
    refine ⟨7021, 65718920, 219608906109880, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h28921 : IsErdosStrausDecomposable 28921 := by
    refine ⟨7236, 9098801, 28419813761868, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h29761 : IsErdosStrausDecomposable 29761 := by
    refine ⟨7442, 31640212, 57440305309252, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33961 : IsErdosStrausDecomposable 33961 := by
    refine ⟨8493, 26221020, 16919349144180, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h37321 : IsErdosStrausDecomposable 37321 := by
    refine ⟨9333, 31872134, 4876436502, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h39841 : IsErdosStrausDecomposable 39841 := by
    refine ⟨9962, 58367065, 1984480210, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h41521 : IsErdosStrausDecomposable 41521 := by
    refine ⟨10383, 39195824, 406970240592, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h43201 : IsErdosStrausDecomposable 43201 := by
    refine ⟨10803, 42427536, 7942618591856, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h44041 : IsErdosStrausDecomposable 44041 := by
    refine ⟨11011, 161645154, 7126133241541314, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h49081 : IsErdosStrausDecomposable 49081 := by
    refine ⟨12272, 86046013, 878430667723024, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h49921 : IsErdosStrausDecomposable 49921 := by
    refine ⟨12483, 56909940, 12463276860, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h53281 : IsErdosStrausDecomposable 53281 := by
    refine ⟨13321, 236585458, 970624253652746, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h54121 : IsErdosStrausDecomposable 54121 := by
    refine ⟨13532, 104623653, 385038897232884, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h58321 : IsErdosStrausDecomposable 58321 := by
    refine ⟨14583, 77333646, 375918853206, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h61681 : IsErdosStrausDecomposable 61681 := by
    refine ⟨15428, 30697254, 71950618311012, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h63361 : IsErdosStrausDecomposable 63361 := by
    refine ⟨15842, 143395020, 808623015737580, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h65881 : IsErdosStrausDecomposable 65881 := by
    refine ⟨16473, 98660350, 17446945707150, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h66721 : IsErdosStrausDecomposable 66721 := by
    refine ⟨16682, 159005800, 201571493654200, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h70921 : IsErdosStrausDecomposable 70921 := by
    refine ⟨17731, 419166800, 3537599706113200, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h71761 : IsErdosStrausDecomposable 71761 := by
    refine ⟨17941, 429154778, 2371336353852466, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h76801 : IsErdosStrausDecomposable 76801 := by
    refine ⟨19203, 134073616, 1142965643848176, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h77641 : IsErdosStrausDecomposable 77641 := by
    refine ⟨19411, 502363170, 12832309052168130, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h81001 : IsErdosStrausDecomposable 81001 := by
    refine ⟨20251, 546783838, 3410332899961526, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h85201 : IsErdosStrausDecomposable 85201 := by
    refine ⟨21301, 604955560, 6133595421439640, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h87721 : IsErdosStrausDecomposable 87721 := by
    refine ⟨21933, 174915674, 3836425477842, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h91081 : IsErdosStrausDecomposable 91081 := by
    refine ⟨22774, 138431759, 130658062606, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h91921 : IsErdosStrausDecomposable 91921 := by
    refine ⟨22984, 140847499, 1346471667380216, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h92761 : IsErdosStrausDecomposable 92761 := by
    refine ⟨23192, 310285545, 32269696680, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h93601 : IsErdosStrausDecomposable 93601 := by
    refine ⟨23403, 201429352, 17524353624, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h94441 : IsErdosStrausDecomposable 94441 := by
    refine ⟨23617, 82607972, 85817374320172, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h98641 : IsErdosStrausDecomposable 98641 := by
    refine ⟨24662, 347526343, 14329184627942734, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1201 := by omega
    subst p
    exact h1201
  · have hp_eq : p = 2041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 2881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 3721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 4561 := by omega
    subst p
    exact h4561
  · have hp_eq : p = 5401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 6241 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7921 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 8761 := by omega
    subst p
    exact h8761
  · have hp_eq : p = 9601 := by omega
    subst p
    exact h9601
  · have hp_eq : p = 10441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 13801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 14641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 15481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 16321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 17161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 18001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 18841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 19681 := by omega
    subst p
    exact h19681
  · have hp_eq : p = 20521 := by omega
    subst p
    exact h20521
  · have hp_eq : p = 21361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 22201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 23041 := by omega
    subst p
    exact h23041
  · have hp_eq : p = 23881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 24721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 25561 := by omega
    subst p
    exact h25561
  · have hp_eq : p = 26401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 27241 := by omega
    subst p
    exact h27241
  · have hp_eq : p = 28081 := by omega
    subst p
    exact h28081
  · have hp_eq : p = 28921 := by omega
    subst p
    exact h28921
  · have hp_eq : p = 29761 := by omega
    subst p
    exact h29761
  · have hp_eq : p = 30601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 31441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33961 := by omega
    subst p
    exact h33961
  · have hp_eq : p = 34801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 35641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 36481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37321 := by omega
    subst p
    exact h37321
  · have hp_eq : p = 38161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 39841 := by omega
    subst p
    exact h39841
  · have hp_eq : p = 40681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 41521 := by omega
    subst p
    exact h41521
  · have hp_eq : p = 42361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 43201 := by omega
    subst p
    exact h43201
  · have hp_eq : p = 44041 := by omega
    subst p
    exact h44041
  · have hp_eq : p = 44881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 45721 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 46561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 47401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 48241 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 49081 := by omega
    subst p
    exact h49081
  · have hp_eq : p = 49921 := by omega
    subst p
    exact h49921
  · have hp_eq : p = 50761 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 51601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 52441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 53281 := by omega
    subst p
    exact h53281
  · have hp_eq : p = 54121 := by omega
    subst p
    exact h54121
  · have hp_eq : p = 54961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 55801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 56641 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 57481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 58321 := by omega
    subst p
    exact h58321
  · have hp_eq : p = 59161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 60001 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 60841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 61681 := by omega
    subst p
    exact h61681
  · have hp_eq : p = 62521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63361 := by omega
    subst p
    exact h63361
  · have hp_eq : p = 64201 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 65041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 65881 := by omega
    subst p
    exact h65881
  · have hp_eq : p = 66721 := by omega
    subst p
    exact h66721
  · have hp_eq : p = 67561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 68401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 69241 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70081 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70921 := by omega
    subst p
    exact h70921
  · have hp_eq : p = 71761 := by omega
    subst p
    exact h71761
  · have hp_eq : p = 72601 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73441 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 74281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 75121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 75961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 76801 := by omega
    subst p
    exact h76801
  · have hp_eq : p = 77641 := by omega
    subst p
    exact h77641
  · have hp_eq : p = 78481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 79321 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80161 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 81001 := by omega
    subst p
    exact h81001
  · have hp_eq : p = 81841 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 82681 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 83521 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 84361 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85201 := by omega
    subst p
    exact h85201
  · have hp_eq : p = 86041 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 86881 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 87721 := by omega
    subst p
    exact h87721
  · have hp_eq : p = 88561 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 89401 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 90241 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 91081 := by omega
    subst p
    exact h91081
  · have hp_eq : p = 91921 := by omega
    subst p
    exact h91921
  · have hp_eq : p = 92761 := by omega
    subst p
    exact h92761
  · have hp_eq : p = 93601 := by omega
    subst p
    exact h93601
  · have hp_eq : p = 94441 := by omega
    subst p
    exact h94441
  · have hp_eq : p = 95281 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96121 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96961 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 97801 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 98641 := by omega
    subst p
    exact h98641
  · have hp_eq : p = 99481 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 100321 := by omega
    exfalso
    omega

/-- Mordell residue 529 mod 840: every prime p ≤ 100,000 in this class is
decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite
candidates are discharged by `norm_num at hp_prime`.
-/
theorem erdos_straus_residue_529_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (hr : p % 840 = 529) :
    IsErdosStrausDecomposable p := by
  have h3049 : IsErdosStrausDecomposable 3049 := by
    refine ⟨765, 213430, 32654790, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h3889 : IsErdosStrausDecomposable 3889 := by
    refine ⟨975, 344708, 100542705900, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h4729 : IsErdosStrausDecomposable 4729 := by
    refine ⟨1185, 520190, 24657006, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h5569 : IsErdosStrausDecomposable 5569 := by
    refine ⟨1394, 1141645, 38815930, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8089 : IsErdosStrausDecomposable 8089 := by
    refine ⟨2023, 5454688, 5250633576608, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h8929 : IsErdosStrausDecomposable 8929 := by
    refine ⟨2233, 6646162, 4569455698346, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h9769 : IsErdosStrausDecomposable 9769 := by
    refine ⟨2444, 3428919, 644636772, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h12289 : IsErdosStrausDecomposable 12289 := by
    refine ⟨3075, 3440920, 2116165800, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h15649 : IsErdosStrausDecomposable 15649 := by
    refine ⟨3914, 8750056, 2601662900536, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h18169 : IsErdosStrausDecomposable 18169 := by
    refine ⟨4543, 27513942, 38492362539246, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h19009 : IsErdosStrausDecomposable 19009 := by
    refine ⟨4756, 6027123, 13290071408412, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h21529 : IsErdosStrausDecomposable 21529 := by
    refine ⟨5385, 10549210, 11361499170, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h22369 : IsErdosStrausDecomposable 22369 := by
    refine ⟨5593, 41703288, 111010441063368, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h23209 : IsErdosStrausDecomposable 23209 := by
    refine ⟨5805, 12300770, 2856238794, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h24049 : IsErdosStrausDecomposable 24049 := by
    refine ⟨6014, 20994777, 1301676174, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h24889 : IsErdosStrausDecomposable 24889 := by
    refine ⟨6225, 14087174, 87692658150, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h27409 : IsErdosStrausDecomposable 27409 := by
    refine ⟨6853, 62611322, 132140756801746, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h33289 : IsErdosStrausDecomposable 33289 := by
    refine ⟨8323, 92354796, 624102957220932, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h34129 : IsErdosStrausDecomposable 34129 := by
    refine ⟨8533, 97074270, 533400689493630, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h35809 : IsErdosStrausDecomposable 35809 := by
    refine ⟨8958, 13965510, 10425253215, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h37489 : IsErdosStrausDecomposable 37489 := by
    refine ⟨9378, 15295512, 23906885256, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h38329 : IsErdosStrausDecomposable 38329 := by
    refine ⟨9588, 15983193, 51082284828, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h40009 : IsErdosStrausDecomposable 40009 := by
    refine ⟨10004, 57412915, 14008751260, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h40849 : IsErdosStrausDecomposable 40849 := by
    refine ⟨10215, 37933970, 13946082664770, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h47569 : IsErdosStrausDecomposable 47569 := by
    refine ⟨11894, 80826616, 73051984633576, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h48409 : IsErdosStrausDecomposable 48409 := by
    refine ⟨12104, 83706079, 2885114835757432, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h50929 : IsErdosStrausDecomposable 50929 := by
    refine ⟨12733, 216159688, 1310046813268088, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h51769 : IsErdosStrausDecomposable 51769 := by
    refine ⟨12947, 66471396, 75168588, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h52609 : IsErdosStrausDecomposable 52609 := by
    refine ⟨13155, 62920364, 827717388420, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h56809 : IsErdosStrausDecomposable 56809 := by
    refine ⟨14207, 42478930, 2413185534370, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h57649 : IsErdosStrausDecomposable 57649 := by
    refine ⟨14413, 276965036, 3241251744153892, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h60169 : IsErdosStrausDecomposable 60169 := by
    refine ⟨15045, 82300162, 1258962317130, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h66889 : IsErdosStrausDecomposable 66889 := by
    refine ⟨16728, 48649903, 1904864406888, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h70249 : IsErdosStrausDecomposable 70249 := by
    refine ⟨17568, 53740485, 34967142240, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h71089 : IsErdosStrausDecomposable 71089 := by
    refine ⟨17775, 114879824, 2041988871600, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h73609 : IsErdosStrausDecomposable 73609 := by
    refine ⟨18403, 451542222, 2559292999278246, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h74449 : IsErdosStrausDecomposable 74449 := by
    refine ⟨18614, 197970559, 1208574232053262, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h75289 : IsErdosStrausDecomposable 75289 := by
    refine ⟨18824, 204409635, 21258602040, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h76129 : IsErdosStrausDecomposable 76129 := by
    refine ⟨19034, 210344427, 13041354474, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h78649 : IsErdosStrausDecomposable 78649 := by
    refine ⟨19663, 515491780, 15041420724936620, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h80329 : IsErdosStrausDecomposable 80329 := by
    refine ⟨20085, 146680754, 2946082944090, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h82009 : IsErdosStrausDecomposable 82009 := by
    refine ⟨20503, 560476876, 9330722069148452, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h83689 : IsErdosStrausDecomposable 83689 := by
    refine ⟨20928, 76156990, 796906743360, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h85369 : IsErdosStrausDecomposable 85369 := by
    refine ⟨21346, 121485833, 269649226011802, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h86209 : IsErdosStrausDecomposable 86209 := by
    refine ⟨21554, 265449945, 594988532021130, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h87049 : IsErdosStrausDecomposable 87049 := by
    refine ⟨21765, 172357020, 250090036020, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h88729 : IsErdosStrausDecomposable 88729 := by
    refine ⟨22184, 281194885, 9381252997638040, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h91249 : IsErdosStrausDecomposable 91249 := by
    refine ⟨22814, 297393529, 36417668975401582, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h96289 : IsErdosStrausDecomposable 96289 := by
    refine ⟨24075, 210741850, 182629097951850, by norm_num, by norm_num, by norm_num, by norm_num⟩
  have h98809 : IsErdosStrausDecomposable 98809 := by
    refine ⟨24705, 221925014, 5482657470870, by norm_num, by norm_num, by norm_num, by norm_num⟩
  let q := p / 840
  have hq_le : q ≤ 119 := by
    have h_p_le : p ≤ 100000 := hp_le
    dsimp [q]
    omega
  have hdecomp : p = 840 * q + p % 840 := by
    dsimp [q]
    rw [Nat.mul_comm]
    exact (by simp [Nat.mul_comm, Nat.div_add_mod])
  rw [hr] at hdecomp
  interval_cases q
  · have hp_eq : p = 529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 1369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 2209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 3049 := by omega
    subst p
    exact h3049
  · have hp_eq : p = 3889 := by omega
    subst p
    exact h3889
  · have hp_eq : p = 4729 := by omega
    subst p
    exact h4729
  · have hp_eq : p = 5569 := by omega
    subst p
    exact h5569
  · have hp_eq : p = 6409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 7249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 8089 := by omega
    subst p
    exact h8089
  · have hp_eq : p = 8929 := by omega
    subst p
    exact h8929
  · have hp_eq : p = 9769 := by omega
    subst p
    exact h9769
  · have hp_eq : p = 10609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 11449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 12289 := by omega
    subst p
    exact h12289
  · have hp_eq : p = 13129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 13969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 14809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 15649 := by omega
    subst p
    exact h15649
  · have hp_eq : p = 16489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 17329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 18169 := by omega
    subst p
    exact h18169
  · have hp_eq : p = 19009 := by omega
    subst p
    exact h19009
  · have hp_eq : p = 19849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 20689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 21529 := by omega
    subst p
    exact h21529
  · have hp_eq : p = 22369 := by omega
    subst p
    exact h22369
  · have hp_eq : p = 23209 := by omega
    subst p
    exact h23209
  · have hp_eq : p = 24049 := by omega
    subst p
    exact h24049
  · have hp_eq : p = 24889 := by omega
    subst p
    exact h24889
  · have hp_eq : p = 25729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 26569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 27409 := by omega
    subst p
    exact h27409
  · have hp_eq : p = 28249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 29089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 29929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 30769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 31609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 32449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 33289 := by omega
    subst p
    exact h33289
  · have hp_eq : p = 34129 := by omega
    subst p
    exact h34129
  · have hp_eq : p = 34969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 35809 := by omega
    subst p
    exact h35809
  · have hp_eq : p = 36649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 37489 := by omega
    subst p
    exact h37489
  · have hp_eq : p = 38329 := by omega
    subst p
    exact h38329
  · have hp_eq : p = 39169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 40009 := by omega
    subst p
    exact h40009
  · have hp_eq : p = 40849 := by omega
    subst p
    exact h40849
  · have hp_eq : p = 41689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 42529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 43369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 44209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 45049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 45889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 46729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 47569 := by omega
    subst p
    exact h47569
  · have hp_eq : p = 48409 := by omega
    subst p
    exact h48409
  · have hp_eq : p = 49249 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 50089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 50929 := by omega
    subst p
    exact h50929
  · have hp_eq : p = 51769 := by omega
    subst p
    exact h51769
  · have hp_eq : p = 52609 := by omega
    subst p
    exact h52609
  · have hp_eq : p = 53449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 54289 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 55129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 55969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 56809 := by omega
    subst p
    exact h56809
  · have hp_eq : p = 57649 := by omega
    subst p
    exact h57649
  · have hp_eq : p = 58489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 59329 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 60169 := by omega
    subst p
    exact h60169
  · have hp_eq : p = 61009 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 61849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 62689 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 63529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 64369 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 65209 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 66049 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 66889 := by omega
    subst p
    exact h66889
  · have hp_eq : p = 67729 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 68569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 69409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 70249 := by omega
    subst p
    exact h70249
  · have hp_eq : p = 71089 := by omega
    subst p
    exact h71089
  · have hp_eq : p = 71929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 72769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 73609 := by omega
    subst p
    exact h73609
  · have hp_eq : p = 74449 := by omega
    subst p
    exact h74449
  · have hp_eq : p = 75289 := by omega
    subst p
    exact h75289
  · have hp_eq : p = 76129 := by omega
    subst p
    exact h76129
  · have hp_eq : p = 76969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 77809 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 78649 := by omega
    subst p
    exact h78649
  · have hp_eq : p = 79489 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 80329 := by omega
    subst p
    exact h80329
  · have hp_eq : p = 81169 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 82009 := by omega
    subst p
    exact h82009
  · have hp_eq : p = 82849 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 83689 := by omega
    subst p
    exact h83689
  · have hp_eq : p = 84529 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 85369 := by omega
    subst p
    exact h85369
  · have hp_eq : p = 86209 := by omega
    subst p
    exact h86209
  · have hp_eq : p = 87049 := by omega
    subst p
    exact h87049
  · have hp_eq : p = 87889 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 88729 := by omega
    subst p
    exact h88729
  · have hp_eq : p = 89569 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 90409 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 91249 := by omega
    subst p
    exact h91249
  · have hp_eq : p = 92089 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 92929 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 93769 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 94609 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 95449 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 96289 := by omega
    subst p
    exact h96289
  · have hp_eq : p = 97129 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 97969 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 98809 := by omega
    subst p
    exact h98809
  · have hp_eq : p = 99649 := by omega
    subst p
    norm_num at hp_prime
  · have hp_eq : p = 100489 := by omega
    exfalso
    omega

/-- Exact witness table: one decomposition per Mordell-class prime
    <= 100,000. -/
theorem erdos_straus_mordell_primes_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)
    (hp_prime : Nat.Prime p) (h_exc : IsMordellException p) :
    IsErdosStrausDecomposable p := by
  rcases h_exc with hr1 | hr121 | hr169 | hr289 | hr361 | hr529
  · exact erdos_straus_residue_1_up_to_100000 p hp_le hp_prime hr1
  · exact erdos_straus_residue_121_up_to_100000 p hp_le hp_prime hr121
  · exact erdos_straus_residue_169_up_to_100000 p hp_le hp_prime hr169
  · exact erdos_straus_residue_289_up_to_100000 p hp_le hp_prime hr289
  · exact erdos_straus_residue_361_up_to_100000 p hp_le hp_prime hr361
  · exact erdos_straus_residue_529_up_to_100000 p hp_le hp_prime hr529

/-- Full bounded Erdős–Straus theorem: every `2 ≤ n ≤ 100000` is decomposable. -/
theorem erdos_straus_all_integers_up_to_100000 (n : ℕ) (hn2 : 2 ≤ n)
    (hn100 : n ≤ 100000) : IsErdosStrausDecomposable n := by
  rcases erdos_straus_mordell_prime_factor n hn2 with h_dec | ⟨p, hp, hpn, h_exc⟩
  · exact h_dec
  · have hp_le : p ≤ 100000 := le_trans (Nat.le_of_dvd (by omega) hpn) hn100
    exact erdos_straus_of_decomposable_divisor n p hpn hn2
      (erdos_straus_mordell_primes_up_to_100000 p hp_le hp h_exc)

#print axioms erdos_straus_residue_1_up_to_100000
#print axioms erdos_straus_residue_121_up_to_100000
#print axioms erdos_straus_residue_169_up_to_100000
#print axioms erdos_straus_residue_289_up_to_100000
#print axioms erdos_straus_residue_361_up_to_100000
#print axioms erdos_straus_residue_529_up_to_100000
#print axioms erdos_straus_mordell_primes_up_to_100000
#print axioms erdos_straus_all_integers_up_to_100000

end Math30.Certificates
