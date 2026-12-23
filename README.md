# Analog Mouse Jiggler

A parametric OpenSCAD enclosure for a soldered analog servo controller, an SG90 servo, and a 60 mm disc. The mouse sits on a flat deck and can slide into position over the disc. The assembled device runs from its analog controller.

The printed joints take **small pan-head thread-forming screws for plastic** driven into blind pilots. Start with the screw and fit coupons. The CAD and STL files use nominal hardware dimensions and still need physical test fitting.

## Open and export

- Open [cad/assembly.scad](cad/assembly.scad) and press F5. Set `view` to `exploded` to inspect part order or `clearance` to highlight intersections. Turn off `show_lid` to see the installed hardware.
- Edit [cad/parameters.scad](cad/parameters.scad) with your component measurements, screw dimensions, and printer clearances.
- Open [cad/print.scad](cad/print.scad) to select a part, render with F6, and export STL. Find the build parts in [stl/](stl/) and the test coupons in [stl/tests/](stl/tests/), all in their print orientations.

With OpenSCAD and Python 3 installed, run either command from the repository root.

```sh
python scripts/export_stl.py
python scripts/export_stl.py --part screw_pilots --part switch_fit --part usb_fit
```

For a portable Windows install, pass the path to `openscad.com` with `--openscad`. Use `--output` to select another destination. The exporter places test coupons in its `tests/` subdirectory.

## Print and build

- Start with a 0.4 mm nozzle and 0.2 mm layers. Print the switch coupon upright to match the base wall. Print the USB coupon flat at 100% scale with supports off. Its 20 × 14 mm frame gauges the same 10 × 4 mm receptacle opening as the case. [USB coupon](stl/tests/usb_fit.stl)
- Print the base, lid, disc, and servo bracket once. Print two servo shoes and four battery standoffs from `battery_mount.stl`. Print matched pairs of the 1 and 2 mm servo shims as needed. The mouse support strips are optional and come in three heights.
- Print the lid and disc with their smooth outer faces on the bed, as supplied in the STLs. Inspect the base screw access bores, switch opening, and USB opening in the slicer for bridging. Use the same material and settings for the final parts and pilot coupon.
- Keep the original servo horn and its shaft screw. Cover the disc with thin matte textured paper after mounting the horn.

Use the [fastener list and assembly steps](docs/assembly.md) and [measurement checklist](docs/measurements.md) before printing the full enclosure. The design is available under the [MIT License](LICENSE).

## Electronics

Use the [schematic pictures](electronics/README.md#schematic-pictures) and [perfboard wiring table](electronics/wiring.md#net-by-net-connections) to wire the controller. The [electronics guide](electronics/README.md) also links to the circuit description, bill of materials, and KiCad project.
