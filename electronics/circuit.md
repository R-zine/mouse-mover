<!-- Generated from circuit.json by scripts/generate_electronics.py. -->

# Circuit description

Revision `as-built-reconstruction-0.1` · 2026-12-23 · Draft as-built reconstruction, pending continuity verification.

Low-voltage transistor oscillator controller and positional servo. No firmware or microcontroller. The regulated power module and mechanical design are external interfaces.

Read the [wiring instructions](wiring.md) for connections, the [BOM](bom.md) for physical quantities, and the [KiCad schematic](analog_mouse_mover.kicad_sch) for the circuit.

## Signal path

- **Fast servo pulse oscillator** (Q1, Q2, R1, R2, R3, R4, C1, C2) · Asymmetric astable multivibrator. Generates narrow positive servo command pulses at Q2 collector.
- **Slow timer** (Q3, Q4, R5, R6, R7, R8, D1, D2, D3, D4, CTA1, CTA2, CTA3, CTA4, CTB1, CTB2, CTB3, CTB4) · Cross-coupled RC astable with diode-shifted collectors. Generates a slow alternating state.
- **Optocoupler coupling** (Q5, R9, R10, U1, R11) · Q5 drives optocoupler LED. Its phototransistor sources additional charging current through R11 to point P when on, nominally shortening positive pulses.
- **Power input and bypass** (C5, C6, C7, C8, C9, C10, J1) · Bulk and ceramic bypass capacitors across common regulated supply. Physically distribute near servo and oscillators.
- **Servo** (M1) · SG90 holds a position corresponding to input pulse width. Periodic pulse-width changes are intended to reposition it.

## Timing estimates

Status · idealized calculations, not measured.

| Quantity | Estimate |
|---|---:|
| Each fast cross-coupling capacitor | 0.1 µF |
| High pulse with optocoupler off | 1.525 ms |
| Low time | 15.246 ms |
| Repetition with optocoupler off | 59.6 Hz |
| Effective timing resistance with optocoupler on, ideal | 18.033 kΩ |
| High pulse with optocoupler on, ideal | 1.250 ms |
| Timing bank capacitance, inferred | A · 1300 µF, B · 1300 µF |
| Slow state interval | 90.09 s |
| Full slow cycle | 180.18 s |

Fast timing assumes ideal switching. Slow estimate uses conventional 0.693RC and is especially approximate because collector diodes, large capacitor leakage and transistor loading change the waveform. The actual intervals and pulse widths must be measured.

## Basis and open questions

Conversation connection tables, equipment identification and user reports of additions to the assembled circuit. Not extracted from a verified schematic or continuity trace.

- User identified NPN transistor pins with FNIRSI DSO-TC3 M-Tester. Example measured hFE 224, Vbe 0.69 V at displayed Ic 7.4 mA.
- SG90 moved into position when connected to fast oscillator.
- Combined system produced intermittent movement and jitter. User reported supply capacitors helped slightly.
- User soldered circuit onto perfboard.
- User confirmed adding all recommended supply capacitors and retaining the original 100 uF servo capacitor alongside 1000 uF.
- User said both original timing banks were expanded by another pair of original capacitors and a pair of the newly found large capacitors.

Original two 100 uF per timing bank, plus one new 100 uF and one 1000 uF per bank, giving 1300 uF per bank. This interprets each added pair as one capacitor per side. Exact resistor substitutions, placement, timing-bank count and wiring should be checked against the board before tagging a release.

The fast oscillator is adapted from Pololu. Component reference designations are local to this file (Pololu labels its cross-coupling capacitors differently). The slow generator and optocoupler coupling are experimental additions from the project conversation, not from Pololu.

- Combined prototype exhibited jitter and did not consistently hold just two distinct positions. No final jitter measurements or endurance test reported.
- Large electrolytic capacitor banks may leak enough to affect timing or startup. Measured delay may not match the RC estimate.
- The 4N35 is driven at low LED current (roughly 1-2 mA nominal). Switching strength and pulse-width change are not guaranteed.
- Fast oscillator can drive transistor base negative during switching. Verify reverse base-emitter rating for fitted components. Do not run directly at 9 V or 12 V.
- Series diodes in slow collector branches were intended to limit capacitor reverse bias. Confirm actual voltage across each bank on an oscilloscope, rather than assuming guaranteed protection.
- The optocoupler uses the same supply and ground, so the system is not galvanically isolated for safety purposes.
- Do not assume loose industrial lithium-ion cells or unidentified charging boards are suitable for unattended operation.

Prototype circuit description only. No SPICE simulation, PCB layout, final measurement record, reliability verification, or certification is represented.

## Enclosure interfaces

Dimensions in mm. The enclosure column reads the hardware parameters directly. Fit observations and measurement assumptions are recorded separately. [OpenSCAD parameters](../cad/parameters.scad) · [Measurements and fit record](../docs/measurements.md)

| Interface | Circuit record | Enclosure model |
|---|---|---|
| Perfboard size (L × W × thickness) | 93.5 × 70 × 2.5 | 90 × 70 × 2.5 |
| Perfboard height | 25 assembled, 19 above board, 4 below | 25 assembled, 19 component height parameter, 4 underside keep-out, 6 standoffs |
| Perfboard mounting | Ø2 approximate holes, 3 assumed edge offsets | Ø2 holes on 84 × 64 pitch, 3 × 3 edge offsets |
| SG90 9g positional | 23 × 12.2 × 29 (nominal not measured) | 23 × 12.2 × 29 envelope, ±2 height adjustment |
| JL-1P | 90 including USB, 21.5 wide, 28.5 assembled, 1 port protrusion, 5 below | 89 × 21.5 × 1 PCB, 90 length including USB, 28.5 assembled, 1 port protrusion, 5 underside allowance, 9.6 standoff, 10 × 4 case opening |
| Round rocker | Ø20 body, Ø22 flange, 29 to terminals | Ø20 body, Ø22 flange, 29 to terminals, 40 including leads, Ø20.2 cutout |

The circuit record reports a **93.5 mm** board length and the enclosure models **90 mm**. The fit record covers the mounting hole pattern. Remeasure the actual board outline, including any overhang, before using that result to assess clearance in the full case.

- **Perfboard** · Reported before final capacitor positions were verified. Remeasure installed component envelope and wire exits before final CAD.
- **Servo** · Use existing horn. Adjustable bracket recommended.
- **JL-1P** · Mechanical dimensions user-reported. Actual output voltage, current capacity, charging compatibility and final electrical wiring unverified.
- **Rocker** · Not confirmed wired. Verify contacts, DC rating, pinout and any illumination separately.

## References in the circuit record

- Jan, Pololu (2011-02-23). Fast asymmetric astable topology, output node and limitations. No source artwork reproduced. [Simple hardware approach to controlling a servo](https://www.pololu.com/blog/18/simple-hardware-approach-to-controlling-a-servo)
- onsemi. Example of E-B-C device pinout and ratings. Does not establish exact manufacturer of fitted kit transistors. [PN2222A NPN General-Purpose Amplifier](https://www.onsemi.com/pdf/datasheet/pn2222a-d.pdf)
- Broadcom. Reference for 4N35-family package pin functions. Not a verified EL4N35 manufacturer batch datasheet. [4N35 Data Sheet](https://docs.broadcom.com/doc/AV02-0773EN)

Repository owner should choose hardware/documentation licenses and preserve attribution. No license for external source material is implied.
