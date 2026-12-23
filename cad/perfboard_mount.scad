include <parameters.scad>
use <geometry.scad>

module perf_standoff(pilot = screw2_pilot, embed = 0) {
    difference() {
        union() {
            translate([0, 0, -embed])
                cylinder(d = perf_standoff_d, h = perf_standoff_h - perf_land_h + embed + eps);
            translate([0, 0, perf_standoff_h - perf_land_h])
                cylinder(d1 = perf_standoff_d, d2 = perf_land_d, h = perf_land_h);
        }
        translate([0, 0, perf_standoff_h]) pilot_down(pilot, screw2_d, perf_pilot_depth);
    }
}

module perfboard_mount() {
    for (p = perf_holes)
        translate([perf_xy.x + p.x, perf_xy.y + p.y, floor_t]) perf_standoff(embed = eps);
}

perf_standoff();
