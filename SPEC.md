# Analog Mouse Jiggler — Parametric Mechanical Design

## Project objective

Create a fully parametric, open-source, 3D-printable enclosure and mechanical assembly for a physical mouse-moving device powered by an analog transistor-based servo controller.

The electronics are already assembled on a soldered perfboard. The device uses a standard SG90 positional servo to oscillate a textured disc beneath a stationary optical mouse.

The design must not require a microcontroller or software during operation.

## CAD requirements

Use OpenSCAD as the primary CAD language.

- Store all hardware measurements and print tolerances in `cad/parameters.scad`.
- Make every hardware mounting feature parameterized.
- Provide individual printable parts and a complete assembly preview.
- Include simplified hardware models for collision and clearance visualization.
- Avoid hard-coded dimensions scattered throughout the geometry.
- Include an exploded assembly view.
- Provide commands or scripts for exporting individual STL files.
- Document unverified dimensions and assumptions.
- Do not claim physical compatibility until validated by test prints.

## Hardware dimensions

All measurements are in millimetres.

### Battery and USB charging module

Model: JL-1P.

- Overall length including USB connector: 90
- Approximate PCB length: 89
- Overall width: 21.5
- Overall assembled height: 28.5
- PCB thickness: 1
- Mounting hole diameter: 2
- Longitudinal hole centre spacing: 83
- Transverse hole centre spacing: 15.5
- Required underside clearance: 5
- USB connector protrusion: 1

The exact mounting hole edge offsets and connector height have not been verified. Make them configurable and use adjustable mounting slots.

Place the USB connector adjacent to an external enclosure wall, allowing charging without opening the enclosure. Start with a chamfered 16 × 10 mm cable-access opening and allow its position and dimensions to be adjusted.

Provide access for battery replacement, ventilation and optional status LED viewing holes.

The power module mount should be interchangeable with other suitable protected battery or USB power sources.

### Rocker switch

- Circular flange diameter: 22
- Cylindrical body diameter: 20
- Body depth: 16
- Total depth including terminals: 29
- Proposed internal clearance including wiring: 40
- Anti-rotation feature: 8 × 1 × 1
- Initial panel cutout diameter: 20.3
- Initial mounting panel thickness: 2

Retaining clip geometry is unknown. Generate a test coupon with cutout diameters of 20.0, 20.2, 20.4 and 20.6 mm.

### Electronics perfboard

- Length: 93.5
- Width: 70
- PCB thickness: 2.5
- Total assembled height: 25
- Tallest component above board: 19
- Underside solder clearance: 4
- Proposed mounting standoff height: 6
- Mounting hole diameter: approximately 2
- Assumed hole centre offset from both adjacent PCB edges: 3
- Longitudinal hole centre spacing: 87.5
- Transverse hole centre spacing: 64

Use insulated standoffs and removable screw mounting. Prevent contact between solder joints and mounting features. Allow additional room for wiring.

### Servo

Generic Chinese SG90 9 g positional servo.

Use nominal standard SG90 dimensions of 23 × 12.2 × 29 mm as the initial bounding envelope.

The mounting ear geometry, shaft location and horn dimensions have not been physically verified. Use adjustable mounting slots and a separate replaceable mounting bracket.

Initial body cutout: 24 × 13 mm.

Provide vertical adjustment for the servo and disc assembly.

Retain the original servo horn. Do not attempt to print the servo shaft spline.

### Rotating disc

- Diameter: 60
- Thickness: 2.5
- Radial clearance: 0.6
- Initial vertical adjustment range: ±2

Provide a configurable attachment pattern for the original servo horn.

The disc surface will be covered with matte textured paper to ensure reliable optical tracking.

The mouse's optical sensor must be positioned away from the rotational axis.

The rotating disc must not support the weight of the mouse. Ensure stationary portions of the lid or adjustable support strips carry that load.

## Universal mouse compatibility

Do not design the enclosure around a particular mouse model.

Create an open, flat upper platform without fixed mouse-shaped retaining walls.

The mouse should be freely repositionable so its optical sensor can be aligned above the rotating disc.

Provide optional adjustable support strips or spacers for mice with different dimensions, feet and optical sensor clearances.

Avoid raised screw heads or other protrusions on the usable mouse platform.

## Enclosure

Initial external dimensions: 190 × 125 × 45 mm.

These are starting dimensions, not fixed requirements. Optimize after checking internal hardware placement, wiring clearance and assembly access.

Use separate internal mounting areas for the battery module, perfboard, servo and rocker switch.

Include:

- Removable top plate.
- Bottom-access enclosure screws.
- Replaceable servo mounting bracket.
- USB-C access opening.
- External rocker switch mounting.
- Ventilation openings.
- Internal cable management.
- Optional battery module LED viewing openings.
- Optional rubber foot recesses.
- Access for maintenance and battery replacement.

## Printing parameters

Target printer: Anycubic Kobra Max.

Build volume: 400 × 400 × 450 mm.

Assume standard FDM printing with a 0.4 mm nozzle and 0.2 mm layer height.

Starting parameters:

- Wall thickness: 2.4 mm
- Bottom thickness: 2.4 mm
- Lid thickness: 3 mm
- General fitting clearance: 0.4 mm per side
- External corner radius: 5 mm
- Enclosure screws: M3
- PCB screws: M2

Design for support-free printing where practical. Make all printing tolerances configurable.

## Repository structure

```text
analog-mouse-jiggler/
├── README.md
├── AGENTS.md
├── cad/
│   ├── parameters.scad
│   ├── assembly.scad
│   ├── base.scad
│   ├── lid.scad
│   ├── servo_mount.scad
│   ├── rotating_disc.scad
│   ├── battery_mount.scad
│   ├── perfboard_mount.scad
│   ├── mouse_supports.scad
│   ├── hardware_models.scad
│   └── test_fittings.scad
├── electronics/
├── scripts/
├── stl/
└── docs/
    ├── measurements.md
    └── assembly.md
```

## Development sequence

1. Create the repository structure and central parameter file.
2. Model simplified hardware envelopes.
3. Establish the internal component layout.
4. Implement the enclosure and mounting features.
5. Implement the removable lid and rotating disc mechanism.
6. Generate test coupons for the switch, USB opening, PCB mounts and servo bracket.
7. Render the complete assembly and exploded view.
8. Check for collisions and inadequate clearances.
9. Export printable STL files.
10. Document assembly instructions, assumptions and dimensions requiring physical verification.

Do not finalize the design based solely on nominal component measurements. Keep the CAD source adjustable so changes after physical test fitting are straightforward.
