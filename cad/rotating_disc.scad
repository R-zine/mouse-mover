include <parameters.scad>
use <geometry.scad>

// Z=0 is the underside of the disc web. The horn seats below the hub.
module rotating_disc() {
    difference() {
        union() {
            cylinder(d = disc_d, h = disc_t);
            translate([0, 0, -disc_hub_h]) cylinder(d = disc_hub_d, h = disc_hub_h + eps);
        }
        for (p = disc_horn_pattern)
            translate([p.x, p.y, -disc_hub_h])
                pilot_up(horn_screw_pilot, horn_screw_d, disc_horn_pilot_depth);
        translate([0, 0, -disc_hub_h - eps])
            cylinder(d = horn_service_d, h = disc_t + disc_hub_h + 2 * eps);
    }
}

module printable_disc() {
    rotate([180, 0, 0]) translate([0, 0, -disc_t]) rotating_disc();
}

printable_disc();
