include <parameters.scad>
use <geometry.scad>

// In assembly coordinates the lid's underside is Z=0.
module lid() {
    difference() {
        union() {
            linear_extrude(lid_t) rounded_rect(box_xy, corner_r);
            for (p = lid_screw_xy)
                translate([p.x, p.y, -lid_boss_h]) cylinder(d = lid_boss_d, h = lid_boss_h + eps);
            for (x = lid_tab_x, side = [-1, 1]) {
                y = side * (inner_xy.y / 2 - lid_tab_size.y / 2 - fit);
                hull() {
                    translate([x - lid_tab_size.x / 2, y - lid_tab_size.y / 2,
                            -lid_tab_size.z + lid_tab_tip])
                        cube([lid_tab_size.x, lid_tab_size.y, lid_tab_size.z - lid_tab_tip + eps]);
                    translate([x - lid_tab_size.x / 2 + lid_tab_tip,
                            y - lid_tab_size.y / 2 + lid_tab_tip, -lid_tab_size.z])
                        cube([lid_tab_size.x - 2 * lid_tab_tip, lid_tab_size.y - 2 * lid_tab_tip, eps]);
                }
            }
        }
        for (p = lid_screw_xy)
            translate([p.x, p.y, -lid_boss_h]) pilot_up(screw3_pilot, screw3_d, lid_pilot_depth);
        translate([disc_xy.x, disc_xy.y, -eps])
            cylinder(d = disc_d + 2 * disc_radial_clearance, h = lid_t + 2 * eps);
    }
}

module printable_lid() {
    rotate([180, 0, 0]) translate([0, 0, -lid_t]) lid();
}

printable_lid();
