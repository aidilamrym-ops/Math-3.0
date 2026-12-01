# Targeted Mutation Receipt -- ErdosStraus_MordellPrimes_100k

- Generated: 2026-12-01T11:33:56.296673+00:00
- Source: `lean/spec_v4/certificates/ErdosStraus_MordellPrimes_100k.lean`
- Source SHA-256: `8957cbe6bb421a386853bd3a37016db4d3cf46e77e65c824386115957e9164a9`
- Witness receipt: `reports/erdos_straus_mordell_primes_100k.json`
- Control: **COMPILES** (exit 0, 25.255s)
- Mutants: **6** KILLED: **6** SURVIVED: **0** TIMEOUT: **0**
- Verdict: **PASS**

| Mutant | Kind | Verdict | Exit | Seconds |
|---|---|---|---|---|
| `witness_x_1009` | witness_coordinate | **KILLED** | 1 | 22.893 |
| `witness_y_2521` | witness_coordinate | **KILLED** | 1 | 23.038 |
| `witness_z_99961` | witness_coordinate | **KILLED** | 1 | 24.176 |
| `range_hn100_true` | range_bound | **KILLED** | 1 | 23.702 |
| `range_hn100_100001` | range_bound | **KILLED** | 1 | 24.334 |
| `range_hp_le_true` | range_bound | **KILLED** | 1 | 26.521 |

## Mutations

### `witness_x_1009`

- Note: witness x of p=1009 incremented by 1
- Old: `refine ⟨253, 85100, 944524900,`
- New: `refine ⟨254, 85100, 944524900,`
- Verdict: **KILLED** (exit 1, 22.893s)

### `witness_y_2521`

- Note: witness y of p=2521 incremented by 1
- Old: `refine ⟨636, 70588, 5611746,`
- New: `refine ⟨636, 70589, 5611746,`
- Verdict: **KILLED** (exit 1, 23.038s)

### `witness_z_99961`

- Note: witness z of p=99961 incremented by 1
- Old: `refine ⟨24998, 80781037, 37470780694,`
- New: `refine ⟨24998, 80781037, 37470780695,`
- Verdict: **KILLED** (exit 1, 24.176s)

### `range_hn100_true`

- Note: replace the final theorem's upper bound with True
- Old: `(hn100 : n ≤ 100000)`
- New: `(hn100 : True)`
- Verdict: **KILLED** (exit 1, 23.702s)

### `range_hn100_100001`

- Note: weaken the final theorem's upper bound by one
- Old: `(hn100 : n ≤ 100000)`
- New: `(hn100 : n ≤ 100001)`
- Verdict: **KILLED** (exit 1, 24.334s)

### `range_hp_le_true`

- Note: replace the witness-table upper bound with True
- Old: `theorem erdos_straus_mordell_primes_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)`
- New: `theorem erdos_straus_mordell_primes_up_to_100000 (p : ℕ) (hp_le : True)`
- Verdict: **KILLED** (exit 1, 26.521s)

