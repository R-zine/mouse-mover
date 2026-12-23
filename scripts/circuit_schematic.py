"""Lay out circuit.json as a self-contained KiCad 8 schematic."""

from collections import defaultdict
from itertools import pairwise
import json
from uuid import NAMESPACE_URL, uuid5


PROJECT = "analog_mouse_mover"
LIBRARY = "MouseMover"


def quote(value):
    return json.dumps(value, ensure_ascii=False)


def uid(key):
    return uuid5(NAMESPACE_URL, f"mouse-mover/electronics/{key}")


def xy(point, library=False):
    x, y = point
    # Work in 2.54 mm grid units, with Y increasing down the sheet.
    return f"{x * 2.54:g} {y * (-2.54 if library else 2.54):g}"


def at(point, angle=0, library=False):
    return f"(at {xy(point, library)} {angle})"


def effects(size=1.27, justify="", hidden=False):
    alignment = f" (justify {justify})" if justify else ""
    hide = " (hide yes)" if hidden else ""
    return f"(effects (font (size {size} {size})){alignment}{hide})"


def stroke(width=0):
    return f"(stroke (width {width}) (type default))"


def polyline(points):
    vertices = " ".join(f"(xy {xy(p, library=True)})" for p in points)
    return f"(polyline (pts {vertices}) {stroke(0.254)} (fill (type none)))"


def box(left, top, right, bottom):
    return [(left, top), (right, top), (right, bottom), (left, bottom), (left, top)]


def capacitor(polarized):
    plates = [[(-.75, -.18), (.75, -.18)], [(-.75, .18), (.75, .18)]]
    if polarized:
        plates += [[(-.8, -.55), (-.4, -.55)], [(-.6, -.75), (-.6, -.35)]]
    return plates


def two_pins(first, second, body_edge, horizontal=False):
    if horizontal:
        return {first: (-2, 0, 0, 2 - body_edge), second: (2, 0, 180, 2 - body_edge)}
    return {first: (0, -2, 270, 2 - body_edge), second: (0, 2, 90, 2 - body_edge)}


RESISTOR = [box(-.38, -1.12, .38, 1.12)]
DIODE = [[(-.63, -.65), (.63, -.65), (0, .65), (-.63, -.65)], [(-.72, .65), (.72, .65)]]
NPN = [
    [(-2, 0), (-.75, 0)], [(-.75, -1), (-.75, 1)],
    [(-.75, -.4), (1, -1.65), (1, -2)], [(-.75, .4), (1, 1.65), (1, 2)],
    [(.15, 1.44), (.85, 1.54), (.53, .90)],
]
OPTO = [
    box(-4, -3.4, 4, 4.7),
    [(-4, -2), (-2.35, -2), (-2.35, -.65)],
    [(-4, 2), (-2.35, 2), (-2.35, .65)],
    *[[(x - 2.35, y) for x, y in path] for path in DIODE],
    [(-1.35, -.7), (-.2, -1.1), (-.55, -1.23)],
    [(-1.35, .2), (-.2, -.2), (-.47, .12)],
    [(1.2, -.85), (1.2, .85)],
    [(1.2, -.36), (2.65, -1.4), (2.65, -2), (4, -2)],
    [(1.2, .36), (2.65, 1.4), (2.65, 2), (4, 2)],
    [(2, 1.36), (2.54, 1.31), (2.32, .82)],
    [(1.2, 0), (.6, 0), (.6, 3.8), (4, 3.8)],
]

# Pin identifiers are the ones in circuit.json. Only the optocoupler uses physical
# package numbers. Displaying functional pins avoids assuming a transistor lead order.
SYMBOLS = {
    "R": ("R", RESISTOR, two_pins("1", "2", 1.12)),
    "R_H": ("R", [[(y, -x) for x, y in path] for path in RESISTOR], two_pins("1", "2", 1.12, True)),
    "C": ("C", capacitor(False), two_pins("1", "2", .18)),
    "C_H": ("C", [[(y, -x) for x, y in path] for path in capacitor(False)], two_pins("1", "2", .18, True)),
    "C_Polarized": ("C", capacitor(True), two_pins("+", "-", .18)),
    "D": ("D", DIODE, two_pins("A", "K", .65)),
    "NPN_Functional": ("Q", NPN, {"B": (-3, 0, 0, 1), "C": (1, -3, 270, 1), "E": (1, 3, 90, 1)}),
    "Optocoupler": ("U", OPTO, {
        "1": (-6, -2, 0, 2), "2": (-6, 2, 0, 2), "3": (-6, 4, 0, 2),
        "4": (6, 2, 180, 2), "5": (6, -2, 180, 2), "6": (6, 4, 180, 2),
    }),
    "DC_Input": ("J", [box(-3, -1, 6, 3)], {"positive": (-6, 0, 0, 3), "negative": (-6, 2, 0, 3)}),
    "Servo": ("M", [box(-3, -1, 6, 5)], {
        "power": (-6, 0, 0, 3), "ground": (-6, 2, 0, 3), "signal": (-6, 4, 0, 3),
    }),
}


def symbol_type(part, horizontal):
    kind = part["kind"]
    if kind == "resistor":
        return "R_H" if horizontal else "R"
    if kind == "capacitor":
        if part["polarized"]:
            return "C_Polarized"
        return "C_H" if horizontal else "C"
    return {
        "rectifier_diode": "D", "npn_bjt": "NPN_Functional", "phototransistor_optocoupler": "Optocoupler",
        "power_input": "DC_Input", "positional_servo": "Servo",
    }[kind]


def symbol_value(part):
    if part["kind"] == "resistor":
        value = part["resistance_ohm"]
        return f"{value / 1000:g}k" if value >= 1000 else f"{value:g}R"
    if part["kind"] == "capacitor":
        return f"{part['capacitance_uF']:g} µF"
    if part["kind"] == "power_input":
        return f"{part['nominal_voltage_V']:g} V DC in"
    return part["model_marking"] or "Rectifier diode"


def property_line(key, value, point, **style):
    return f"(property {quote(key)} {quote(value)} {at(point)} {effects(**style)})"


def library_symbol(name, embedded=False):
    prefix, shapes, pins = SYMBOLS[name]
    show_names = name in {"DC_Input", "Servo"}
    show_numbers = name == "Optocoupler"
    in_bom = "no" if name == "DC_Input" else "yes"
    on_board = "no" if show_names else "yes"
    identifier = f"{LIBRARY}:{name}" if embedded else name
    lines = [f"(symbol {quote(identifier)}"]
    if not show_numbers:
        lines += ["  (pin_numbers hide)"]
    lines += ["  (pin_names (offset 0.762))" if show_names else "  (pin_names hide)"]
    lines += [f"  (in_bom {in_bom}) (on_board {on_board})"]
    lines += ["  " + property_line("Reference", prefix, (0, 0)),
              "  " + property_line("Value", name, (0, 0)),
              f'  (symbol "{name}_0_1"']
    lines += ["    " + polyline(shape) for shape in shapes]
    lines += ["  )", f'  (symbol "{name}_1_1"']
    for pin, (x, y, angle, length) in pins.items():
        pin_type = "no_connect" if name == "Optocoupler" and pin == "3" else "passive"
        if name == "DC_Input":
            pin_type = "power_out"
        if name == "Servo" and pin != "signal":
            pin_type = "power_in"
        lines += [
            f"    (pin {pin_type} line {at((x, y), angle, library=True)} (length {length * 2.54:g})",
            f"      (name {quote(pin)} {effects(1.05)}) (number {quote(pin)} {effects(1.0)}))",
        ]
    return lines + ["  )", ")"]


def symbol_library():
    lines = ['(kicad_symbol_lib (version 20231120) (generator "generate_electronics")']
    for name in sorted(SYMBOLS):
        lines += ["  " + line for line in library_symbol(name)]
    return lines + [")"]


def library_table():
    return [
        "(sym_lib_table",
        "  (version 7)",
        f'  (lib (name "{LIBRARY}") (type "KiCad") (uri "${{KIPRJMOD}}/{LIBRARY}.kicad_sym")'
        ' (options "") (descr "Analog Mouse Mover schematic symbols"))',
        ")",
    ]


def project_file():
    return json.dumps({"meta": {"filename": f"{PROJECT}.kicad_pro", "version": 1}}, indent=2).splitlines()


class Sheet:
    def __init__(self, components):
        self.components = components
        self.items = []
        self.symbols = {}
        self.pins = {}
        self.labels = {}
        self.wires = []
        self.notes = []

    def place(self, ref, x, y, horizontal=False, reverse=False):
        if ref in self.symbols:
            raise ValueError(f"{ref} was placed twice")
        part = self.components[ref]
        name = symbol_type(part, horizontal)
        self.symbols[ref] = name
        pins = SYMBOLS[name][2]
        if pins.keys() != part["pins"].keys():
            raise ValueError(f"{ref} pin identifiers do not match schematic symbol {name}")
        direction = -1 if reverse else 1
        for pin, (dx, dy, *_rest) in pins.items():
            self.pins[f"{ref}.{pin}"] = (x + direction * dx, y + direction * dy)
        if horizontal or name in {"DC_Input", "Servo", "Optocoupler"}:
            above = 5 if name == "Optocoupler" else 2.6 if not horizontal else 1.65
            ref_at, value_at, align = (x, y - above), (x, y - above + .7), ""
        else:
            dx = 1.8 if name == "NPN_Functional" else .95
            ref_at, value_at, align = (x + dx, y - .42), (x + dx, y + .33), "left"
        in_bom = "no" if name == "DC_Input" else "yes"
        on_board = "no" if name in {"DC_Input", "Servo"} else "yes"
        self.items += [
            f'(symbol (lib_id "{LIBRARY}:{name}") {at((x, y), 180 if reverse else 0)} (unit 1)',
            f'  (in_bom {in_bom}) (on_board {on_board}) (dnp no) (uuid "{uid(ref)}")',
            "  " + property_line("Reference", ref, ref_at, justify=align),
            "  " + property_line("Value", symbol_value(part), value_at, justify=align),
        ]
        for pin in pins:
            self.items += [f'  (pin {quote(pin)} (uuid "{uid(f"{ref}/{pin}")}"))']
        self.items += [
            f'  (instances (project "{PROJECT}"',
            f'    (path "/{uid("sheet")}" (reference {quote(ref)}) (unit 1))))',
            ")",
        ]

    def wire(self, *points):
        resolved = (self.pins[p] if isinstance(p, str) else p for p in points)
        for start, end in pairwise(resolved):
            if start == end or (start[0] != end[0] and start[1] != end[1]):
                raise ValueError(f"Wire segment must be horizontal or vertical: {start}, {end}")
            self.wires.append(tuple(sorted((start, end))))

    def label(self, pin, point):
        ref, pin_name = pin.split(".")
        net = self.components[ref]["pins"][pin_name]
        if net is None or point in self.labels:
            raise ValueError(f"Cannot label {pin} at {point}")
        self.labels[point] = net

    def stub(self, pin, point):
        self.wire(point, pin)
        self.label(pin, point)

    def rail(self, pins, y):
        xs = [self.pins[pin][0] for pin in pins]
        self.wire((min(xs), y), (max(xs), y))
        for pin, x in zip(pins, xs):
            self.wire(pin, (x, y))
        self.label(pins[0], (min(xs), y))

    def note(self, point, message, size=1.27):
        self.notes += [
            f'(text {quote(message)} {at(point)} '
            f'{effects(size, "left")} (uuid "{uid(f"note/{point}")}"))'
        ]

    def connectivity(self):
        """Split wires at connection points and validate the drawn circuit."""
        if self.symbols.keys() != self.components.keys():
            raise ValueError(f"Schematic is missing references: {self.components.keys() - self.symbols.keys()}")
        endpoints = {point for wire in self.wires for point in wire}
        endpoints.update(self.pins.values())
        endpoints.update(self.labels)
        segments = set()
        for start, end in self.wires:
            on_wire = sorted(p for p in endpoints if start[0] <= p[0] <= end[0] and start[1] <= p[1] <= end[1])
            segments.update(pairwise(on_wire))
        neighbors = defaultdict(set)
        for start, end in segments:
            neighbors[start].add(end)
            neighbors[end].add(start)
        junctions = sorted(point for point, adjacent in neighbors.items() if len(adjacent) >= 3)
        names = defaultdict(list)
        for point, label in self.labels.items():
            if point not in neighbors:
                raise ValueError(f"Schematic label {label} has no wire at {point}")
            names[label].append(point)
        for points in names.values():
            for start, end in pairwise(points):
                neighbors[start].add(end)
                neighbors[end].add(start)

        seen = {}
        for point in neighbors:
            if point in seen:
                continue
            pending = [point]
            connected = {point}
            while pending:
                current = pending.pop()
                for adjacent in neighbors[current] - connected:
                    connected.add(adjacent)
                    pending.append(adjacent)
            labels = {self.labels[p] for p in connected if p in self.labels}
            if len(labels) != 1:
                raise ValueError(f"Schematic wiring at {point} has labels {sorted(labels)}, expected one net")
            seen.update(dict.fromkeys(connected, labels.pop()))

        if len(set(self.pins.values())) != len(self.pins):
            raise ValueError("Schematic has overlapping symbol pins")
        open_pins = []
        for endpoint, point in self.pins.items():
            ref, pin = endpoint.split(".")
            expected = self.components[ref]["pins"][pin]
            if seen.get(point) != expected:
                raise ValueError(f"Schematic connects {endpoint} to {seen.get(point)}, expected {expected}")
            if expected is None:
                open_pins.append(point)
        return sorted(segments), junctions, open_pins

    def render(self, circuit):
        segments, junctions, open_pins = self.connectivity()
        revision = circuit["revision"]
        short_revision = revision.rsplit("-", 1)[-1]
        status = circuit["document_status"].replace("_", " ").replace("as built", "as-built")
        lines = [
            '(kicad_sch (version 20231120) (generator "generate_electronics")',
            f'  (uuid "{uid("sheet")}")',
            '  (paper "A3")',
            f'  (title_block (title {quote(circuit["project"])}) (date {quote(circuit["documented_on"])})',
            f'    (rev {quote(short_revision)}) (comment 1 {quote(status.capitalize())})',
            f'    (comment 2 "Generated from electronics/circuit.json") (comment 3 {quote(revision)}))',
            '  (lib_symbols',
        ]
        for name in sorted(set(self.symbols.values())):
            lines += ["    " + line for line in library_symbol(name, embedded=True)]
        lines += ["  )"]
        for point in junctions:
            lines += [f'  (junction (at {xy(point)}) (diameter 0) (color 0 0 0 0) '
                      f'(uuid "{uid(f"junction/{point}")}"))']
        for point in open_pins:
            lines += [f'  (no_connect (at {xy(point)}) (uuid "{uid(f"open/{point}")}"))']
        for start, end in segments:
            lines += [f'  (wire (pts (xy {xy(start)}) (xy {xy(end)})) '
                      f'{stroke()} (uuid "{uid(f"wire/{start}/{end}")}"))']
        for point, label in self.labels.items():
            lines += [f'  (label {quote(label)} {at(point)} {effects(1.15, "left bottom")} '
                      f'(uuid "{uid(f"label/{point}")}"))']
        lines += ["  " + line for line in self.notes + self.items]
        return lines + ['  (sheet_instances (path "/" (page "1")))', ")"]


def fast_oscillator(sheet):
    sheet.note((10, 10), "Fast servo pulse oscillator", 2.2)
    for ref, x in (("R3", 14), ("R1", 24), ("R2", 44), ("R4", 55)):
        sheet.place(ref, x, 22)
    sheet.place("C1", 34, 27, horizontal=True)
    sheet.place("C2", 34, 30, horizontal=True, reverse=True)
    sheet.place("Q1", 23, 34)
    sheet.place("Q2", 54, 34)
    sheet.rail(["R3.1", "R1.1", "R2.1", "R4.1"], 17)
    sheet.rail(["Q1.E", "Q2.E"], 40)
    sheet.wire("R1.2", "Q1.C")
    sheet.stub("C1.1", (24, 27))
    sheet.wire("R2.2", (44, 34), "Q2.B")
    sheet.stub("C1.2", (44, 27))
    sheet.wire("R3.2", (14, 34), "Q1.B")
    sheet.stub("C2.2", (14, 30))
    sheet.wire("R4.2", "Q2.C")
    sheet.wire("C2.1", (55, 30))
    sheet.wire((55, 28), (60, 28))
    sheet.label("Q2.C", (60, 28))
    sheet.note((10, 44), "Point P is FAST_B2. The servo takes positive pulses from Q2 collector.")


def slow_oscillator(sheet):
    sheet.note((10, 51), "Slow timer and timing banks", 2.2)
    for ref, x in (("R7", 14), ("R5", 25), ("R8", 54), ("R6", 65)):
        sheet.place(ref, x, 61)
    sheet.rail(["R7.1", "R5.1", "R8.1", "R6.1"], 57)
    for q, first, second, x in (("Q3", "D1", "D2", 25), ("Q4", "D3", "D4", 65)):
        sheet.place(q, x - 1, 81)
        sheet.place(first, x, 68)
        sheet.place(second, x, 74)
        pullup = "R5" if first == "D1" else "R6"
        base = "R7" if first == "D1" else "R8"
        sheet.wire(f"{pullup}.2", f"{first}.A")
        sheet.wire((x, 64.5), (x + 2, 64.5))
        sheet.label(f"{first}.A", (x + 2, 64.5))
        sheet.wire(f"{first}.K", f"{second}.A")
        sheet.label(f"{first}.K", (x, 71.5))
        sheet.wire(f"{second}.K", f"{q}.C")
        sheet.wire((x, 77), (x + 2, 77))
        sheet.label(f"{q}.C", (x + 2, 77))
        bx = sheet.pins[f"{base}.2"][0]
        sheet.wire(f"{base}.2", (bx, 81), f"{q}.B")
        sheet.label(f"{q}.B", (bx, 81))
    sheet.rail(["Q3.E", "Q4.E"], 87)
    for bank, x in (("A", 14), ("B", 48)):
        refs = [f"CT{bank}{index}" for index in range(1, 5)]
        for index, ref in enumerate(refs):
            sheet.place(ref, x + index * 8, 96)
        sheet.rail([f"{ref}.+" for ref in refs], 92)
        sheet.rail([f"{ref}.-" for ref in refs], 100)
    sheet.note((10, 104), "Point S is SLOW_S. Both timing-bank counts are inferred from the build report.")


def coupling(sheet):
    sheet.note((84, 10), "Optocoupler coupling", 2.2)
    sheet.place("U1", 126, 24)
    sheet.place("Q5", 106, 33)
    sheet.place("R9", 96, 33, horizontal=True)
    sheet.place("R10", 113, 22, horizontal=True)
    sheet.place("R11", 143, 26, horizontal=True)
    sheet.stub("R10.1", (102, 22))
    sheet.wire("R10.2", "U1.1")
    sheet.label("U1.1", (115, 22))
    sheet.wire("Q5.C", (107, 26), "U1.2")
    sheet.label("Q5.C", (108, 26))
    sheet.stub("R9.1", (85, 33))
    sheet.wire("R9.2", "Q5.B")
    sheet.label("Q5.B", (98, 33))
    sheet.stub("Q5.E", (107, 40))
    sheet.stub("U1.5", (134, 22))
    sheet.wire("U1.4", "R11.1")
    sheet.label("U1.4", (134, 26))
    sheet.stub("R11.2", (146, 26))
    sheet.note((84, 44), "U1 pin 3 is NC. Pin 6 is intentionally open. Both sides share the controller supply.")


def power_and_servo(sheet):
    sheet.note((84, 51), "Regulated input, bypass and servo", 2.2)
    sheet.place("J1", 103, 61)
    sheet.place("M1", 142, 61)
    sheet.stub("J1.positive", (85, 61))
    sheet.stub("J1.negative", (85, 63))
    sheet.stub("M1.power", (124, 61))
    sheet.stub("M1.ground", (124, 63))
    sheet.stub("M1.signal", (124, 65))
    for ref, x in (("C5", 88), ("C6", 98), ("C7", 108), ("C8", 121), ("C9", 132), ("C10", 143)):
        sheet.place(ref, x, 78)
    plus = ["C5.+", "C6.1", "C7.+", "C8.+", "C9.1", "C10.1"]
    minus = ["C5.-", "C6.2", "C7.-", "C8.-", "C9.2", "C10.2"]
    sheet.rail(plus[:3], 74)
    sheet.rail(minus[:3], 82)
    sheet.rail(plus[3:], 74)
    sheet.rail(minus[3:], 82)
    sheet.note((88, 85), "At servo power leads")
    sheet.note((121, 85), "At oscillator supply / Q1–Q2 / Q3–Q4")
    sheet.note((84, 91), "J1 is a connection interface. Supply module and switch are external.")
    sheet.note((84, 94), "Confirm actual transistor lead order and servo wire colors before wiring.")
    sheet.note((84, 97), "Resistor values shown are logical values. See bom.md for physical realizations.")


def schematic(circuit, components):
    sheet = Sheet(components)
    fast_oscillator(sheet)
    slow_oscillator(sheet)
    coupling(sheet)
    power_and_servo(sheet)
    return sheet.render(circuit)
