#!/usr/bin/env python3
"""Generate the analog controller documentation and KiCad schematic."""

import argparse
from collections import defaultdict
from fractions import Fraction
import json
from pathlib import Path
import re

from circuit_schematic import LIBRARY, PROJECT, library_table, project_file, schematic, symbol_library


ROOT = Path(__file__).resolve().parents[1]
ELECTRONICS = ROOT / "electronics"
STAGES = {
    "fast_pwm": "Fast servo pulse oscillator",
    "slow_timer": "Slow timer",
    "coupling": "Optocoupler coupling",
    "power_filter": "Power input and bypass",
    "actuator": "Servo",
}


def validate_netlist(circuit, components):
    """Compare the two representations of every connected pin in circuit.json."""
    expected = {
        (ref, pin): net
        for ref, part in components.items()
        for pin, net in part["pins"].items()
        if net is not None
    }
    indexed = {}
    for net, details in circuit["nets"].items():
        if not details["connections"]:
            raise ValueError(f"{net} has no connections")
        for connection in details["connections"]:
            endpoint = connection["ref"], connection["pin"]
            if endpoint in indexed:
                raise ValueError(f"Duplicate netlist endpoint {endpoint}")
            indexed[endpoint] = net
    for endpoint in sorted(expected.keys() | indexed.keys()):
        if expected.get(endpoint) != indexed.get(endpoint):
            raise ValueError(
                f"{endpoint}: component pins give {expected.get(endpoint)}, "
                f"but the netlist gives {indexed.get(endpoint)}"
            )


def physical_bom(circuit):
    """Expand component realizations and check the recorded BOM quantities."""
    groups = defaultdict(list)
    for part in circuit["components"]:
        kind = part["kind"]
        ref = part["ref"]
        if kind == "resistor":
            realization = part["realization"]
            values = [Fraction(str(value)) for value in realization["resistors_ohm"]]
            connection = realization["connection"]
            if not values or min(values) <= 0:
                raise ValueError(f"{ref} has an invalid resistor realization")
            if (connection == "single" and len(values) == 1) or connection == "series":
                effective = sum(values)
            elif connection == "parallel":
                effective = 1 / sum(1 / value for value in values)
            else:
                raise ValueError(f"{ref} has an invalid realization topology")
            if effective != Fraction(str(part["resistance_ohm"])):
                raise ValueError(f"{ref} realization gives {effective} ohm")
            for value in realization["resistors_ohm"]:
                groups[kind, value].append(ref)
        elif kind == "capacitor":
            groups[kind, part["capacitance_uF"]].append(ref)
        elif kind == "rectifier_diode":
            groups[kind, part["model_marking"] or "rectifier diode, exact model unconfirmed"].append(ref)
        elif kind != "power_input":
            groups[kind, part["model_marking"]].append(ref)

    recorded = {(item["kind"], item["value"]): item["quantity"] for item in circuit["bom"]["items"]}
    if len(recorded) != len(circuit["bom"]["items"]) or recorded != {
        key: len(refs) for key, refs in groups.items()
    }:
        raise ValueError("The BOM in circuit.json disagrees with the expanded component definitions")
    return groups


def markdown(title, circuit):
    status = circuit["document_status"]
    if status == "draft_as_built_reconstruction_not_continuity_verified":
        status = "Draft as-built reconstruction, pending continuity verification"
    else:
        status = status.replace("_", " ").capitalize()
    return [
        "<!-- Generated from circuit.json by scripts/generate_electronics.py. -->",
        "",
        f"# {title}",
        "",
        f"Revision `{circuit['revision']}` · {circuit['documented_on']} · {status}.",
        "",
    ]


def prose(value):
    """Break up semicolon-separated notes from the source for display."""
    return re.sub(r"; ([a-z])", lambda match: ". " + match[1].upper(), value)


def ohms(value):
    if value >= 1000:
        return f"{value / 1000:g} kΩ"
    return f"{value:g} Ω"


def dimensions(values):
    return " × ".join(f"{value:g}" for value in values)


def enclosure(circuit):
    # Read just the literal hardware inputs used below. OpenSCAD owns geometry and print tolerances.
    parameters = {}
    source = (ROOT / "cad" / "parameters.scad").read_text(encoding="utf-8")
    for name in (
        "perf_size", "perf_assembly_h", "perf_component_h", "perf_under_clear", "perf_hole_d",
        "perf_hole_edge", "perf_hole_pitch", "perf_standoff_h", "servo_size", "servo_z_travel",
        "battery_pcb", "battery_assembly_h", "usb_protrusion", "battery_under_clear",
        "battery_pcb_standoff", "usb_opening", "switch_body_d", "switch_flange_d",
        "switch_total_depth", "switch_wire_depth", "switch_cutout_d",
    ):
        match = re.search(rf"^{name}\s*=\s*([^;]+);", source, re.MULTILINE)
        if not match:
            raise ValueError(f"Missing OpenSCAD parameter {name}")
        parameters[name] = json.loads(match[1])

    p = parameters
    interfaces = circuit["mechanical_interfaces"]
    board = interfaces["perfboard"]
    servo = interfaces["servo"]
    module = interfaces["power"]["planned_module"]
    switch = interfaces["power"]["planned_switch"]
    reported_board = dimensions([board["length_mm"], board["width_mm"], board["pcb_thickness_mm"]])
    cad_board = dimensions(p["perf_size"])
    module_length = p["battery_pcb"][0] + p["usb_protrusion"]
    notes = [
        "## Enclosure interfaces",
        "",
        "Dimensions in mm. The enclosure column reads the hardware parameters directly. "
        "Fit observations and measurement assumptions are recorded separately. "
        "[OpenSCAD parameters](../cad/parameters.scad) · [Measurements and fit record](../docs/measurements.md)",
        "",
        "| Interface | Circuit record | Enclosure model |",
        "|---|---|---|",
        f"| Perfboard size (L × W × thickness) | {reported_board} | {cad_board} |",
        f"| Perfboard height | {board['assembled_height_mm_reported']:g} assembled, "
        f"{board['component_height_above_board_mm']:g} above board, {board['underside_clearance_mm']:g} below | "
        f"{p['perf_assembly_h']:g} assembled, {p['perf_component_h']:g} component height parameter, "
        f"{p['perf_under_clear']:g} underside keep-out, {p['perf_standoff_h']:g} standoffs |",
        f"| Perfboard mounting | Ø{board['mounting_hole_diameter_mm_approx']:g} approximate holes, "
        f"{board['assumed_mounting_hole_center_offset_mm']:g} assumed edge offsets | "
        f"Ø{p['perf_hole_d']:g} holes on {dimensions(p['perf_hole_pitch'])} pitch, "
        f"{dimensions(p['perf_hole_edge'])} edge offsets |",
        f"| {servo['model']} | {dimensions(servo['nominal_body_envelope_mm'])} "
        f"({servo['dimension_status']}) | {dimensions(p['servo_size'])} envelope, "
        f"±{p['servo_z_travel']:g} height adjustment |",
        f"| {module['marking']} | {module['length_including_USB_mm']:g} including USB, "
        f"{module['width_mm']:g} wide, {module['assembled_height_mm']:g} assembled, "
        f"{module['usb_connector_protrusion_mm']:g} port protrusion, "
        f"{module['underside_clearance_mm']:g} below | "
        f"{dimensions(p['battery_pcb'])} PCB, {module_length:g} length including USB, "
        f"{p['battery_assembly_h']:g} assembled, {p['usb_protrusion']:g} port protrusion, "
        f"{p['battery_under_clear']:g} underside allowance, {p['battery_pcb_standoff']:g} standoff, "
        f"{dimensions(p['usb_opening'])} case opening |",
        f"| {switch['type'].capitalize()} | Ø{switch['body_diameter_mm']:g} body, "
        f"Ø{switch['flange_diameter_mm']:g} flange, {switch['depth_including_terminals_mm']:g} to terminals | "
        f"Ø{p['switch_body_d']:g} body, Ø{p['switch_flange_d']:g} flange, "
        f"{p['switch_total_depth']:g} to terminals, {p['switch_wire_depth']:g} including leads, "
        f"Ø{p['switch_cutout_d']:g} cutout |",
        "",
    ]
    if board["length_mm"] != p["perf_size"][0]:
        notes += [
            f"The circuit record reports a **{board['length_mm']:g} mm** board length and the enclosure "
            f"models **{p['perf_size'][0]:g} mm**. The fit record covers the mounting hole pattern. "
            "Remeasure the actual board outline, including any overhang, before using that result "
            "to assess clearance in the full case.",
            "",
        ]
    return notes + [
        f"- **Perfboard** · {prose(board['note'])}",
        f"- **Servo** · {prose(servo['attachment'])}",
        f"- **{module['marking']}** · {prose(module['status'])}",
        f"- **Rocker** · {prose(switch['status'])}",
    ]


def circuit_description(circuit):
    stages = circuit["operation"]["stages"]
    estimate = circuit["operation"]["oscillator_estimates"]
    provenance = circuit["provenance"]
    commissioning = circuit["commissioning_and_release"]
    lines = markdown("Circuit description", circuit) + [
        prose(circuit["scope"]),
        "",
        "Read the [wiring instructions](wiring.md) for connections, the [BOM](bom.md) for "
        "physical quantities, and the [KiCad schematic](analog_mouse_mover.kicad_sch) for the circuit.",
        "",
        "## Signal path",
        "",
    ]
    for stage in stages:
        refs = ", ".join(part["ref"] for part in circuit["components"] if part["stage"] == stage["id"])
        lines += [f"- **{STAGES[stage['id']]}** ({refs}) · {prose(stage['function'])}"]
    lines += [
        "",
        "## Timing estimates",
        "",
        f"Status · {estimate['status']}.",
        "",
        "| Quantity | Estimate |",
        "|---|---:|",
        f"| Each fast cross-coupling capacitor | {estimate['fast_capacitance_uF']:g} µF |",
        f"| High pulse with optocoupler off | {estimate['fast_high_time_opto_off_s'] * 1000:.3f} ms |",
        f"| Low time | {estimate['fast_low_time_s'] * 1000:.3f} ms |",
        f"| Repetition with optocoupler off | {estimate['fast_frequency_opto_off_Hz']:.1f} Hz |",
        f"| Effective timing resistance with optocoupler on, ideal | {ohms(round(estimate['ideal_switched_resistance_ohm']))} |",
        f"| High pulse with optocoupler on, ideal | {estimate['fast_high_time_opto_on_ideal_s'] * 1000:.3f} ms |",
        f"| Timing bank capacitance, inferred | {', '.join(f'{bank} · {value:g} µF' for bank, value in estimate['timing_banks_uF'].items())} |",
        f"| Slow state interval | {estimate['slow_nominal_state_interval_s']:.2f} s |",
        f"| Full slow cycle | {estimate['slow_nominal_cycle_s']:.2f} s |",
        "",
        prose(estimate["caveats"]),
        "",
        "## Basis and open questions",
        "",
        prose(provenance["basis"]),
        "",
    ]
    lines += [f"- {prose(item)}" for item in provenance["observed_or_reported"]]
    lines += ["", prose(provenance["interpretation"]), "", prose(provenance["reference_design_notes"]), ""]
    lines += [f"- {prose(item)}" for item in commissioning["known_limitations"]]
    lines += ["", prose(commissioning["release_status"]), ""] + enclosure(circuit)
    lines += ["", "## References in the circuit record", ""]
    for item in provenance["sources"]:
        credit = item.get("author") or item["publisher"]
        if item.get("date"):
            credit += f" ({item['date']})"
        lines += [f"- {credit}. {prose(item['use'])} [{item['title']}]({item['url']})"]
    return lines + ["", prose(provenance["license_note"])]


def bill_of_materials(circuit, components, groups):
    lines = markdown("Bill of materials", circuit) + [
        prose(circuit["bom"]["basis"]),
        "",
        f"The documented realizations account for **{sum(map(len, groups.values()))} individual parts**.",
        "",
        "| Physical part | Qty | Logical references | Notes |",
        "|---|---:|---|---|",
    ]
    for item in circuit["bom"]["items"]:
        kind, value = item["kind"], item["value"]
        name = str(value)
        if item["unit"] == "ohm":
            name = ohms(value)
        elif item["unit"] == "uF":
            name = f"{value:g} µF"
        refs = groups[kind, value]
        labels = [ref if refs.count(ref) == 1 else f"{ref} × {refs.count(ref)}" for ref in dict.fromkeys(refs)]
        note = prose(item["description"]) or "—"
        if kind == "rectifier_diode":
            note = ", ".join(dict.fromkeys(components[ref]["likely_family"] for ref in refs))
        markings = dict.fromkeys(components[ref]["marking"] for ref in refs if "marking" in components[ref])
        if markings:
            note += " · marking " + ", ".join(markings)
        lines.append(f"| {name} | {len(refs)} | {', '.join(labels)} | {note} |")
    lines += [
        "",
        "## Logical resistors built from multiple parts",
        "",
        "Use each pair of endpoints in the [wiring table](wiring.md#net-by-net-connections) "
        "for the complete realization. Join the parts end to end for a series chain, or connect "
        "both parts across the same two endpoints for a parallel pair.",
        "",
        "| Reference | Effective value | Connection | Individual resistors |",
        "|---|---:|---|---|",
    ]
    for ref, part in components.items():
        realization = part.get("realization")
        if realization and realization["connection"] != "single":
            values = ", ".join(ohms(value) for value in realization["resistors_ohm"])
            lines += [f"| {ref} | {ohms(part['resistance_ohm'])} | {realization['connection']} | {values} |"]
    lines += ["", "## Assembly items outside the controller BOM", ""]
    lines += [f"- {prose(item)}" for item in circuit["bom"]["excludes"]]
    lines += [f"- J1 represents the {components['J1']['nominal_voltage_V']:g} V input connection. "
              "The physical termination is unverified."]
    return lines


def wiring(circuit, components):
    power = circuit["mechanical_interfaces"]["power"]
    transistor = circuit["transistor_pinout"]
    lines = markdown("Perfboard wiring and checks", circuit) + [
        "## Prepare the board",
        "",
        "1. Work with power disconnected. Identify the fitted transistors by function. "
        + prose(transistor["orientation_note"]),
        "2. Check diode bands (cathodes) and electrolytic polarity against the net table. "
        "Build each logical resistor from its [recorded realization](bom.md#logical-resistors-built-from-multiple-parts).",
        "3. Make the two supply rails and feed them from a " + power["source"][0].lower() + prose(power["source"][1:]) + " "
        f"The circuit record suggests an initial supply rating of {power['recommended_initial_supply_rating_A']:g} A. "
        "The planned rocker connection still needs verification. " + prose(power["planned_switch"]["wiring_intent"]),
        "4. Wire the fast oscillator, slow timer and optocoupler by net. "
        "Point P is `FAST_B2`. Point S is `SLOW_S`, at Q3's collector after D2. "
        "Each timing bank connects in parallel, with the positive ends together and the negative ends together.",
        "5. Fit the bypass capacitors at the locations below. Bring the servo signal, power and return "
        "to M1 according to their functions. Confirm actual wire assignments on the fitted servo.",
        "",
        "## Connector and optocoupler pin functions",
        "",
        "| Reference | Pin | Function or typical wire color | Net |",
        "|---|---|---|---|",
    ]
    for ref in ("J1", "M1", "U1"):
        part = components[ref]
        for pin, net in part["pins"].items():
            description = part.get("pin_functions", part.get("typical_wire_colors", {})).get(pin, "—")
            lines += [f"| {ref} | {pin} | {prose(description)} | " + (f"`{net}` |" if net else "Open |")]
    lines += [
        "",
        "## Supply capacitor placement",
        "",
        "| Ref | Value | Place | Installation record |",
        "|---|---:|---|---|",
    ]
    for ref, part in components.items():
        if "placement" in part:
            lines += [f"| {ref} | {part['capacitance_uF']:g} µF | {part['placement']} | "
                      f"{part['installation_status'].replace('_', ' ')} |"]
    lines += [
        "",
        "## Net-by-net connections",
        "",
        "Join all terminals in each row. Pin names use the circuit record's functional notation. "
        "For capacitors, `+` and `−` mark the polarized leads. For diodes, `A` is the anode "
        "and `K` is the banded cathode. Leave the open U1 pins above unwired.",
        "",
        "| Net | Purpose | Join these terminals |",
        "|---|---|---|",
    ]
    for net, detail in circuit["nets"].items():
        endpoints = [f"`{entry['ref']}.{entry['pin']}`" for entry in detail["connections"]]
        lines += [f"| `{net}` | {prose(detail['description'])} | {', '.join(endpoints)} |"]
    lines += [
        "",
        "Route the leads through the printed tie loops with slack at the connectors and servo. "
        "Check wire exits and clearance from the horn and disc over the intended sweep. "
        "[Mechanical assembly](../docs/assembly.md) · [Enclosure interfaces](circuit.md#enclosure-interfaces)",
        "",
        "## Commissioning record",
        "",
        "| Check | Procedure | Result in source |",
        "|---|---|---|",
    ]
    for item in circuit["commissioning_and_release"]["required_checks"]:
        lines += [f"| {item['id']} | {prose(item['check'])} | `{item['result']}` |"]
    return lines


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="check the generated files without writing them")
    args = parser.parse_args()
    try:
        circuit = json.loads((ELECTRONICS / "circuit.json").read_text(encoding="utf-8"))
        components = {part["ref"]: part for part in circuit["components"]}
        if len(components) != len(circuit["components"]):
            raise ValueError("Duplicate component reference in circuit.json")
        validate_netlist(circuit, components)
        groups = physical_bom(circuit)
        outputs = {
            "circuit.md": circuit_description(circuit),
            "bom.md": bill_of_materials(circuit, components, groups),
            "wiring.md": wiring(circuit, components),
            f"{PROJECT}.kicad_sch": schematic(circuit, components),
            f"{PROJECT}.kicad_pro": project_file(),
            f"{LIBRARY}.kicad_sym": symbol_library(),
            "sym-lib-table": library_table(),
        }
        stale = []
        for name, lines in outputs.items():
            path = ELECTRONICS / name
            contents = "\n".join(lines) + "\n"
            if args.check:
                if not path.is_file() or path.read_text(encoding="utf-8") != contents:
                    stale.append(name)
            else:
                path.write_text(contents, encoding="utf-8", newline="\n")
        if stale:
            raise ValueError(f"Regenerate these electronics files: {', '.join(stale)}")
        print(f"{'Checked' if args.check else 'Generated'} {len(outputs)} electronics files")
    except (OSError, KeyError, ValueError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
