<!-- Generated from circuit.json by scripts/generate_electronics.py. -->

# Perfboard wiring and checks

Revision `as-built-reconstruction-0.1` · 2026-12-23 · Draft as-built reconstruction, pending continuity verification.

## Prepare the board

1. Work with power disconnected. Identify the fitted transistors by function. Tester result was interpreted as E-B-C in insertion order. Do not assume flat-face left-to-right pinout without confirming insertion orientation. Different 2222-family parts use different lead orders.
2. Check diode bands (cathodes) and electrolytic polarity against the net table. Build each logical resistor from its [recorded realization](bom.md#logical-resistors-built-from-multiple-parts).
3. Make the two supply rails and feed them from a regulated 5 V DC source with sufficient servo transient current. Separate servo and controller power branches share ground. The circuit record suggests an initial supply rating of 1 A. The planned rocker connection still needs verification. Switch regulated module output before J1. Charge function should not depend on load switch.
4. Wire the fast oscillator, slow timer and optocoupler by net. Point P is `FAST_B2`. Point S is `SLOW_S`, at Q3's collector after D2. Each timing bank connects in parallel, with the positive ends together and the negative ends together.
5. Fit the bypass capacitors at the locations below. Bring the servo signal, power and return to M1 according to their functions. Confirm actual wire assignments on the fitted servo.

## Connector and optocoupler pin functions

| Reference | Pin | Function or typical wire color | Net |
|---|---|---|---|
| J1 | positive | — | `VCC_5V` |
| J1 | negative | — | `GND` |
| M1 | power | red | `VCC_5V` |
| M1 | ground | brown | `GND` |
| M1 | signal | orange | `SERVO_SIGNAL` |
| U1 | 1 | LED anode | `OPTO_A` |
| U1 | 2 | LED cathode | `OPTO_K` |
| U1 | 3 | NC | Open |
| U1 | 4 | phototransistor emitter | `OPTO_E` |
| U1 | 5 | phototransistor collector | `VCC_5V` |
| U1 | 6 | phototransistor base. Intentionally open | Open |

## Supply capacitor placement

| Ref | Value | Place | Installation record |
|---|---:|---|---|
| C5 | 100 µF | at servo power connections | user confirmed retained |
| C6 | 0.1 µF | at servo power connections | user reported all additional caps |
| C7 | 1000 µF | at servo power connections | user confirmed |
| C8 | 1000 µF | at oscillator supply input | user reported all additional caps |
| C9 | 0.1 µF | near Q1/Q2 | user reported all additional caps |
| C10 | 0.1 µF | near Q3/Q4 | user reported all additional caps |

## Net-by-net connections

Join all terminals in each row. Pin names use the circuit record's functional notation. For capacitors, `+` and `−` mark the polarized leads. For diodes, `A` is the anode and `K` is the banded cathode. Leave the open U1 pins above unwired.

| Net | Purpose | Join these terminals |
|---|---|---|
| `VCC_5V` | Regulated positive supply shared by servo and all controller stages | `R1.1`, `R2.1`, `R3.1`, `R4.1`, `R5.1`, `R6.1`, `R7.1`, `R8.1`, `R10.1`, `U1.5`, `C5.+`, `C6.1`, `C7.+`, `C8.+`, `C9.1`, `C10.1`, `M1.power`, `J1.positive` |
| `GND` | Common return | `Q1.E`, `Q2.E`, `Q3.E`, `Q4.E`, `Q5.E`, `C5.-`, `C6.2`, `C7.-`, `C8.-`, `C9.2`, `C10.2`, `M1.ground`, `J1.negative` |
| `FAST_C1` | Q1 collector | `Q1.C`, `R1.2`, `C1.1` |
| `FAST_B1` | Q1 base | `Q1.B`, `R3.2`, `C2.2` |
| `FAST_B2` | Q2 base (point P) | `Q2.B`, `R2.2`, `C1.2`, `R11.2` |
| `SERVO_SIGNAL` | Q2 collector, positive pulse output to SG90 | `Q2.C`, `R4.2`, `C2.1`, `M1.signal` |
| `SLOW_A` | Pull-up and capacitor positive node A, before series diodes | `R5.2`, `D1.A`, `CTA1.+`, `CTA2.+`, `CTA3.+`, `CTA4.+` |
| `SLOW_B` | Pull-up and capacitor positive node B, before series diodes | `R6.2`, `D3.A`, `CTB1.+`, `CTB2.+`, `CTB3.+`, `CTB4.+` |
| `SLOW_B3` | Q3 base | `Q3.B`, `R7.2`, `CTB1.-`, `CTB2.-`, `CTB3.-`, `CTB4.-` |
| `SLOW_B4` | Q4 base | `Q4.B`, `R8.2`, `CTA1.-`, `CTA2.-`, `CTA3.-`, `CTA4.-` |
| `SLOW_S` | Actual Q3 collector, point S, after diodes | `Q3.C`, `D2.K`, `R9.1` |
| `SLOW_C4` | Actual Q4 collector, after diodes | `Q4.C`, `D4.K` |
| `SLOW_D12` | D1 cathode / D2 anode | `D1.K`, `D2.A` |
| `SLOW_D34` | D3 cathode / D4 anode | `D3.K`, `D4.A` |
| `DRIVER_B` | Q5 base | `Q5.B`, `R9.2` |
| `OPTO_A` | EL4N35 LED anode | `R10.2`, `U1.1` |
| `OPTO_K` | EL4N35 LED cathode / Q5 collector | `Q5.C`, `U1.2` |
| `OPTO_E` | EL4N35 phototransistor emitter | `U1.4`, `R11.1` |

Route the leads through the printed tie loops with slack at the connectors and servo. Check wire exits and clearance from the horn and disc over the intended sweep. [Mechanical assembly](../docs/assembly.md) · [Enclosure interfaces](circuit.md#enclosure-interfaces)

## Commissioning record

| Check | Procedure | Result in source |
|---|---|---|
| T1 | Power-off visual and continuity check: confirm all components, resistor combinations, polarities, transistor pinouts and net connections against soldered board. | `not_recorded` |
| T2 | With servo disconnected, verify regulated 5 V rails and observe positive pulses at SERVO_SIGNAL. Tune for actual servo, initially around 1-2 ms and repeat near 50-65 Hz. Ensure no excursions past mechanical travel. | `not_recorded_final` |
| T3 | Measure both timing nodes and SLOW_S over several periods with optocoupler connected. Record intervals and voltage of polarized timing banks. | `not_recorded` |
| T4 | Measure SERVO_SIGNAL pulse width in both slow states, and 5 V rail sag during motion. Confirm servo does not strain against stops. | `not_recorded` |
| T5 | Test the final mechanical assembly under supervision for sustained buzzing, heat, stalls, supply instability and tracking performance. Stop on overheating or stalled servo. | `not_recorded` |
| T6 | Verify safe, protected power source, correct 5 V output and current capacity before battery integration. Do not publish unverified battery circuitry as a validated design. | `not_recorded` |
