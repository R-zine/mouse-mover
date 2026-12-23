include <parameters.scad>
use <geometry.scad>

// Separate blind pilots let the same post screw to the floor and to the PCB.
module battery_standoff() {
    difference() {
        cylinder(d1 = battery_mount_d, d2 = battery_mount_land_d, h = battery_mount_height);
        pilot_up(screw2_pilot, screw2_d, battery_mount_pilot);
        translate([0, 0, battery_mount_height])
            pilot_down(screw2_pilot, screw2_d, battery_pcb_pilot);
    }
}

module battery_mount_slot(d, h, travel) {
    translate([(travel.x + travel.y) / 2, 0, 0]) rotate([0, 0, 90])
        slot_y(d, (travel.y - travel.x) / 2, h);
}

module battery_mount_pads(origin = battery_xy, holes = battery_holes) {
    for (i = [0 : len(holes) - 1]) {
        p = origin + holes[i];
        travel = i < 2 ? battery_usb_mount_travel : battery_mount_travel;
        translate([p.x, p.y, floor_t - eps])
            battery_mount_slot(battery_mount_pad_d, battery_mount_pad_h + eps, travel);
    }
}

module battery_mount_bores(origin = battery_xy, holes = battery_holes) {
    for (i = [0 : len(holes) - 1]) {
        p = origin + holes[i];
        travel = i < 2 ? battery_usb_mount_travel : battery_mount_travel;
        translate([p.x, p.y, -eps]) {
            battery_mount_slot(screw2_clear, battery_mount_z + 2 * eps, travel);
            battery_mount_slot(battery_mount_head_d, battery_mount_head_recess + eps, travel);
        }
    }
}

battery_standoff();
