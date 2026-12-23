include <parameters.scad>
use <geometry.scad>

module servo_bracket() {
    difference() {
        linear_extrude(servo_bracket_t)
            rounded_rect(servo_bracket_size, servo_bracket_corner);
        translate([-servo_body_cutout.x / 2, -servo_body_cutout.y / 2, -eps])
            cube([servo_body_cutout.x, servo_body_cutout.y, servo_bracket_t + 2 * eps]);
        for (p = servo_ear_xy)
            translate([p.x, p.y, -eps])
                slot_y(screw2_clear, servo_slot_travel, servo_bracket_t + 2 * eps);
        for (x = [-servo_post_dx, servo_post_dx])
            translate([x, 0, -eps]) cylinder(d = screw3_clear, h = servo_bracket_t + 2 * eps);
    }
}

// Rotate 180 degrees for the opposite ear. Print pilot opening upward.
module servo_shoe() {
    difference() {
        translate([servo_shoe_offset - servo_shoe_size.x / 2, -servo_shoe_size.y / 2, 0])
            cube(servo_shoe_size);
        translate([0, 0, servo_shoe_size.z])
            pilot_down(screw2_pilot, screw2_d, servo_shoe_pilot);
    }
}

module servo_shim(height) {
    difference() {
        cylinder(d = servo_post_d, h = height);
        translate([0, 0, -eps]) cylinder(d = screw3_clear, h = height + 2 * eps);
    }
}

module servo_posts() {
    for (p = servo_post_xy)
        translate([p.x, p.y, floor_t - eps]) difference() {
            cylinder(d = servo_post_d, h = servo_post_z - floor_t + eps);
            translate([0, 0, servo_post_z - floor_t + eps])
                pilot_down(screw3_pilot, screw3_d, servo_post_pilot);
        }
}

servo_bracket();
