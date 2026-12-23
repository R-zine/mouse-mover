include <parameters.scad>
use <geometry.scad>
use <battery_mount.scad>
use <perfboard_mount.scad>
use <servo_mount.scad>

module label_on_surface(value, xy, z = floor_t) {
    translate([xy.x, xy.y, z - eps])
        linear_extrude(coupon_label_h + eps)
            text(value, size = coupon_label_size, halign = "center", valign = "center");
}

module coupon_panel(width, height, thickness) {
    translate([-width / 2, -coupon_foot, 0])
        cube([width, coupon_foot + thickness, floor_t]);
    translate([-width / 2, 0, 0]) cube([width, thickness, height]);
}

module switch_coupon() {
    max_d = max(switch_coupon_sizes);
    step = max_d + 2 * coupon_wall_margin;
    count = len(switch_coupon_sizes);
    cube_width = step * count;
    // A continuous foot keeps the four upright panels together.
    translate([-cube_width / 2, -coupon_foot, 0])
        cube([cube_width, coupon_foot + switch_panel_t, floor_t]);
    for (i = [0 : count - 1]) {
        d = switch_coupon_sizes[i];
        translate([(i - (count - 1) / 2) * step, 0, 0]) {
            difference() {
                coupon_panel(step - coupon_gap, step, switch_panel_t);
                translate([0, switch_panel_t, step / 2]) rotate([90, 0, 0])
                    switch_aperture(d, switch_panel_t);
            }
            label_on_surface(str(floor(d), ".", round(10 * (d - floor(d)))), [0, -coupon_foot / 2]);
        }
    }
}

module usb_coupon() {
    size = usb_opening + [2 * coupon_wall_margin, 2 * coupon_wall_margin];
    label_y = (usb_opening.y + coupon_wall_margin) / 2;
    // Print the hole in XY so no layers bridge across it.
    difference() {
        translate([-size.x / 2, -size.y / 2, 0]) cube([size.x, size.y, usb_panel_t]);
        usb_aperture(usb_panel_t);
    }
    label_on_surface("USB", [0, label_y], usb_panel_t);
    label_on_surface(str(usb_opening.x, " x ", usb_opening.y), [0, -label_y], usb_panel_t);
}

module perfboard_coupon() {
    for (pair = [[0, 1], [1, 3], [3, 2], [2, 0]])
        hull()
            for (i = pair)
                translate(perf_holes[i]) cylinder(d = coupon_rail_width, h = coupon_perf_corner_t);
    for (p = perf_holes)
        translate([p.x, p.y, coupon_perf_corner_t]) perf_standoff(embed = eps);
}

module battery_coupon() {
    holes = [battery_holes[0], battery_holes[1]];
    difference() {
        union() {
            hull()
                for (p = holes)
                    translate(p) battery_mount_slot(battery_mount_pad_d + 2 * fit, floor_t,
                        battery_usb_mount_travel);
            battery_mount_pads([0, 0], holes);
        }
        battery_mount_bores([0, 0], holes);
    }
}

module servo_coupon() {
    width = servo_ear_pitch + 2 * coupon_servo_extra;
    intersection() {
        servo_bracket();
        translate([-width / 2, -servo_bracket_size.y / 2 - eps, -eps])
            cube([width, servo_bracket_size.y + 2 * eps, servo_bracket_t + 2 * eps]);
    }
}

module pilot_row(sizes, major, boss_d, height, depth, row) {
    for (i = [0 : len(sizes) - 1]) {
        x = i * coupon_pilot_boss_pitch;
        y = row * coupon_pilot_row_pitch;
        translate([x, y, floor_t - eps]) difference() {
            cylinder(d = boss_d, h = height + eps);
            translate([0, 0, height + eps]) pilot_down(sizes[i], major, depth);
        }
        label_on_surface(str(sizes[i]), [x, y + coupon_pilot_row_pitch / 2 - coupon_label_size]);
    }
}

module screw_pilot_coupon() {
    count = max(len(pilot3_coupon_sizes), len(pilot2_coupon_sizes), len(pilot_horn_coupon_sizes));
    translate([-coupon_pilot_boss_pitch / 2, -coupon_pilot_row_pitch / 2, 0])
        cube([count * coupon_pilot_boss_pitch, 3 * coupon_pilot_row_pitch, floor_t]);
    pilot_row(pilot3_coupon_sizes, screw3_d, lid_boss_d, lid_boss_h, lid_pilot_depth, 0);
    pilot_row(pilot2_coupon_sizes, screw2_d, perf_land_d, perf_standoff_h, perf_pilot_depth, 1);
    pilot_row(pilot_horn_coupon_sizes, horn_screw_d, coupon_horn_boss_d, disc_hub_h + disc_t,
        disc_horn_pilot_depth, 2);
}

switch_coupon();
