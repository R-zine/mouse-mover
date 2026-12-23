include <parameters.scad>
use <geometry.scad>
use <battery_mount.scad>
use <perfboard_mount.scad>
use <servo_mount.scad>

module enclosure_outline() {
    linear_extrude(lid_z) rounded_rect(box_xy, corner_r);
}

module wall_and_floor() {
    difference() {
        enclosure_outline();
        translate([0, 0, floor_t])
            linear_extrude(lid_z - floor_t + eps)
                rounded_rect(inner_xy, corner_r - wall);
        if (usb_panel_t < wall) usb_panel_relief();
    }
}

module lid_screw_towers() {
    // Clip the towers to the external outline where they join the wall.
    intersection() {
        enclosure_outline();
        union()
            for (p = lid_screw_xy)
                translate([p.x, p.y, floor_t - eps])
                    cylinder(d = tower_d, h = tower_top_z - floor_t + eps);
    }
}

module lid_screw_bores() {
    seat_z = tower_top_z - tower_grip;
    taper = (tower_access_d - tower_seat_d) / 2;
    for (p = lid_screw_xy)
        translate([p.x, p.y, 0]) {
            translate([0, 0, -eps])
                cylinder(d = tower_access_d, h = seat_z - taper + 2 * eps);
            translate([0, 0, seat_z - taper])
                cylinder(d1 = tower_access_d, d2 = tower_seat_d, h = taper);
            translate([0, 0, seat_z - eps])
                cylinder(d = screw3_clear, h = tower_grip + 2 * eps);
        }
}

module cable_ties() {
    for (p = tie_positions)
        translate([p.x, p.y, floor_t - eps]) difference() {
            translate([-tie_size.x / 2, -tie_size.y / 2, 0]) cube(tie_size);
            translate([0, tie_size.y / 2 + eps, tie_slot.z])
                rotate([90, 0, 0]) linear_extrude(tie_size.y + 2 * eps)
                    roof_slot(tie_slot.x, tie_slot.y + tie_slot.x / 2);
        }
}

module wall_vents(positions, side) {
    for (x = positions)
        translate([x, side * (box_size.y / 2 - wall / 2) + wall / 2 + eps, vent_bottom])
            rotate([90, 0, 0]) linear_extrude(wall + 2 * eps)
                roof_slot(vent_size.x, vent_size.y);
}

module usb_panel_relief() {
    depth = wall - usb_panel_t;
    width = max(battery_pcb.y, usb_opening.x + 2 * abs(usb_opening_shift.x)) + 2 * fit;
    bottom = max(floor_t, min(battery_mount_z, usb_opening_yz.y - usb_opening.y / 2) - fit);
    top = max(battery_pcb_z + battery_pcb.z, usb_axis.y + usb_connector_size.z / 2,
        usb_opening_yz.y + usb_opening.y / 2) + fit;
    height = top - bottom;
    // The sloped ceiling returns to full wall thickness above the connector.
    translate([-box_size.x / 2 + usb_panel_t, usb_axis.x + width / 2, bottom])
        rotate([90, 0, 0]) linear_extrude(width)
            polygon([[0, 0], [depth + eps, 0], [depth + eps, height + depth + eps], [0, height]]);
}

module base() {
    difference() {
        union() {
            wall_and_floor();
            lid_screw_towers();
            perfboard_mount();
            battery_mount_pads();
            servo_posts();
            cable_ties();
        }
        battery_mount_bores();
        lid_screw_bores();
        yz_plane(-box_size.x / 2, usb_opening_yz) usb_aperture(usb_panel_t);
        if (led_holes)
            for (offset = led_offsets)
                yz_plane(-box_size.x / 2 - eps, usb_opening_yz + offset)
                    cylinder(d = led_d, h = wall + 2 * eps);
        yz_plane(box_size.x / 2 - switch_panel_t, switch_yz)
            switch_aperture(switch_cutout_d, switch_panel_t);
        if (switch_panel_t < wall)
            yz_plane(box_size.x / 2 - wall - eps, switch_yz)
                translate([-switch_relief_size / 2, -switch_relief_size / 2, 0])
                    cube([switch_relief_size, switch_relief_size, wall - switch_panel_t + eps]);
        wall_vents(front_vents, -1);
        wall_vents(rear_vents, 1);
        if (foot_recesses)
            for (x = [-1, 1], y = [-1, 1])
                translate([x * (box_size.x / 2 - foot_inset.x),
                        y * (box_size.y / 2 - foot_inset.y), -eps])
                    cylinder(d = foot_d, h = foot_depth + eps);
    }
}

base();
