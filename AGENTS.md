# Analog Mouse Jiggler

Keep hardware measurements and print tolerances in `cad/parameters.scad`. Use the same feature modules for printable parts, assembly previews, and fitting coupons. Run `python scripts/export_stl.py` after changing printable geometry. Check the assembly and its clearance view at the minimum, nominal, and maximum servo heights after changes that can affect fit.

Put exported build parts in `stl/` and test coupons in `stl/tests/`.

Use pan-head thread-forming screws for plastic and maintain printable pilot bosses. Record measurement assumptions in `docs/measurements.md`. Describe physical compatibility after test fitting the actual hardware.
