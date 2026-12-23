# Analog controller electronics

The [structured circuit record](circuit.json) describes the soldered analog servo controller as a draft reconstruction pending continuity verification.

- [Circuit description](circuit.md) explains the signal path, timing estimates, reported behavior and enclosure interfaces.
- [Bill of materials](bom.md) expands the logical resistors into individual parts and records the inferred capacitor counts.
- [Perfboard wiring and checks](wiring.md) lists all terminal connections, bypass locations and commissioning checks.
- [KiCad schematic](analog_mouse_mover.kicad_sch) opens in KiCad 8 or later. It shows logical resistor values and uses functional terminal IDs for the transistors, power input and servo. Open the [KiCad project](analog_mouse_mover.kicad_pro) to work with the accompanying [local symbol library](MouseMover.kicad_sym) and [library table](sym-lib-table).

## Schematic pictures

These pictures show revision `as-built-reconstruction-0.1`. Click any picture to see it at full size. Join matching net names across the pictures, including `VCC_5V` and `GND`. A junction dot marks a connected wire crossing. Check the [terminal connections](wiring.md#net-by-net-connections) and [resistor combinations](bom.md#logical-resistors-built-from-multiple-parts) as you wire.

[![Fast oscillator schematic showing Q1, Q2 and the servo signal output](images/fast-oscillator.png)](images/fast-oscillator.png)

[![Slow timer schematic showing Q3, Q4, the four diodes and both timing capacitor banks](images/slow-timer.png)](images/slow-timer.png)

[![Optocoupler coupling schematic showing Q5, the EL4N35 pin numbers and both open pins](images/opto-coupling.png)](images/opto-coupling.png)

[![Power and servo schematic showing the regulated input, SG90 connections and six bypass capacitors](images/power-and-servo.png)](images/power-and-servo.png)

## Regenerate the electronics files

Edit `circuit.json` for electrical changes and [cad/parameters.scad](../cad/parameters.scad) for enclosure dimensions. The generator checks the component pins against the netlist, compares the expanded quantities with the recorded BOM, and verifies the drawn schematic connections. For a topology change, update the affected schematic routes in [circuit_schematic.py](../scripts/circuit_schematic.py) as well.

Run these commands from the repository root with Python 3.10 or later.

```sh
python scripts/generate_electronics.py
python scripts/generate_electronics.py --check
```

The [enclosure interface table](circuit.md#enclosure-interfaces) compares the original electronics measurements with the current CAD inputs. Use it with the [measurement and fit record](../docs/measurements.md) when checking the final perfboard layout and lead exits.
