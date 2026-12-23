#!/usr/bin/env python3
"""Export the printable OpenSCAD targets as binary STL files."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
PRINTABLE = ROOT / "cad" / "print.scad"
TEST_PARTS = (
    "switch_fit", "usb_fit", "perfboard_fit", "battery_fit", "servo_fit", "screw_pilots",
)
PARTS = (
    "base", "lid", "rotating_disc", "servo_bracket", "servo_shoe",
    "servo_shim_1", "servo_shim_2", "battery_mount",
    "mouse_support_1", "mouse_support_2", "mouse_support_3",
) + TEST_PARTS


def find_openscad():
    for name in ("openscad.com", "openscad"):
        command = shutil.which(name)
        if command:
            return command
    windows_path = Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "OpenSCAD" / "openscad.com"
    if os.name == "nt" and windows_path.is_file():
        return str(windows_path)
    mac_path = Path("/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD")
    if mac_path.is_file():
        return str(mac_path)
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--openscad", default=find_openscad(), help="OpenSCAD command or executable path")
    parser.add_argument(
        "--output", type=Path, default=ROOT / "stl",
        help="STL destination directory, with fit coupons in its tests subdirectory",
    )
    parser.add_argument("--part", action="append", choices=PARTS, help="Export one part; repeat to select more")
    args = parser.parse_args()
    if not args.openscad:
        parser.error("OpenSCAD was not found. Pass its executable with --openscad.")

    output = args.output.resolve()
    try:
        output.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=output) as temp:
            for name in dict.fromkeys(args.part or PARTS):
                rendered = Path(temp) / f"{name}.stl"
                subprocess.run(
                    [args.openscad, "--hardwarnings", "--export-format", "binstl",
                     "-o", str(rendered), "-D", f'part="{name}"', str(PRINTABLE)],
                    check=True, capture_output=True, text=True,
                )
                if not rendered.is_file() or rendered.stat().st_size <= 84:
                    parser.exit(1, f"OpenSCAD did not produce geometry for {name}.\n")
                destination = output / "tests" if name in TEST_PARTS else output
                destination.mkdir(exist_ok=True)
                exported = rendered.replace(destination / rendered.name)
                print(f"Exported {exported.relative_to(output).as_posix()}", flush=True)
    except subprocess.CalledProcessError as error:
        parser.exit(1, f"OpenSCAD failed on {name}.\n{error.stdout}{error.stderr}")
    except OSError as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
