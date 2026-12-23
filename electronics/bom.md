<!-- Generated from circuit.json by scripts/generate_electronics.py. -->

# Bill of materials

Revision `as-built-reconstruction-0.1` · 2026-12-23 · Draft as-built reconstruction, pending continuity verification.

Logical component list expanded into the originally proposed resistor combinations and interpreted physical capacitor counts. Quantities are not independently verified against final soldered board.

The documented realizations account for **49 individual parts**.

| Physical part | Qty | Logical references | Notes |
|---|---:|---|---|
| 0.1 µF | 5 | C1, C2, C6, C9, C10 | ceramic · marking 104 |
| 100 µF | 7 | CTA1, CTA2, CTA3, CTB1, CTB2, CTB3, C5 | electrolytic |
| 1000 µF | 4 | CTA4, CTB4, C7, C8 | electrolytic |
| 2N2222A | 5 | Q1, Q2, Q3, Q4, Q5 | TO-92-style |
| EL4N35 | 1 | U1 | DIP-6 |
| SG90 9g | 1 | M1 | — |
| rectifier diode, exact model unconfirmed | 4 | D1, D2, D3, D4 | 1N400x (unverified) |
| 10 Ω | 5 | R4 × 5 | through-hole. Suggested 0.25 W or higher |
| 1 kΩ | 1 | R1 | through-hole. Suggested 0.25 W or higher |
| 10 kΩ | 4 | R2 × 2, R3 × 2 | through-hole. Suggested 0.25 W or higher |
| 100 kΩ | 7 | R3 × 2, R7, R8, R9 × 2, R11 | through-hole. Suggested 0.25 W or higher |
| 2 kΩ | 2 | R2, R10 | through-hole. Suggested 0.25 W or higher |
| 220 Ω | 1 | R4 | through-hole. Suggested 0.25 W or higher |
| 5.1 kΩ | 2 | R5, R6 | through-hole. Suggested 0.25 W or higher |

## Logical resistors built from multiple parts

Use each pair of endpoints in the [wiring table](wiring.md#net-by-net-connections) for the complete realization. Join the parts end to end for a series chain, or connect both parts across the same two endpoints for a parallel pair.

| Reference | Effective value | Connection | Individual resistors |
|---|---:|---|---|
| R2 | 22 kΩ | series | 10 kΩ, 10 kΩ, 2 kΩ |
| R3 | 220 kΩ | series | 100 kΩ, 100 kΩ, 10 kΩ, 10 kΩ |
| R4 | 270 Ω | series | 220 Ω, 10 Ω, 10 Ω, 10 Ω, 10 Ω, 10 Ω |
| R9 | 50 kΩ | parallel | 100 kΩ, 100 kΩ |

## Assembly items outside the controller BOM

- Power source/charger, rocker switch and wires. External connector not verified
- Perfboard, fasteners, printed parts and other mechanical hardware
- J1 represents the 5 V input connection. The physical termination is unverified.
