include <parameters.scad>

module rounded_rect(size, radius) {
    hull()
        for (x = [-1, 1], y = [-1, 1])
            translate([x * (size.x / 2 - radius), y * (size.y / 2 - radius)])
                circle(r = radius);
}

module slot_y(d, travel, h) {
    hull()
        for (y = [-travel, travel]) translate([0, y, 0]) cylinder(d = d, h = h);
}

// Maps local XY to the panel's world YZ. Local +Z points toward +X.
module yz_plane(x, yz) {
    translate([x, yz.x, yz.y]) rotate([90, 0, 90]) children();
}

// A slightly flared entry guides the screw. Thread is formed in the printed pilot.
module pilot_up(d, major, depth) {
    translate([0, 0, -eps]) cylinder(d = d, h = depth + eps);
    translate([0, 0, -eps])
        cylinder(d1 = major + pilot_lead_extra, d2 = d, h = pilot_lead_depth + eps);
}

module pilot_down(d, major, depth) {
    mirror([0, 0, 1]) pilot_up(d, major, depth);
}

module usb_aperture(thickness) {
    translate([0, 0, -eps])
        linear_extrude(thickness + 2 * eps) rounded_rect(usb_opening, usb_opening_corner_r);
}

module switch_aperture(diameter, thickness) {
    translate([0, 0, -eps]) linear_extrude(thickness + 2 * eps) union() {
        circle(d = diameter);
        rotate(switch_key_angle)
            translate([diameter / 2 - switch_key.y, -(switch_key.y + fit) / 2])
                square([switch_key.y + switch_key.z + fit, switch_key.y + fit]);
    }
}

module roof_slot(width, height) {
    polygon([[-width / 2, 0], [width / 2, 0], [width / 2, height - width / 2],
        [0, height], [-width / 2, height - width / 2]]);
}
