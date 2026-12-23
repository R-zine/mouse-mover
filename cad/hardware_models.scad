include <parameters.scad>
use <geometry.scad>

module board_outline(size, holes, hole_d) {
    difference() {
        translate([-size.x / 2, -size.y / 2, 0]) cube(size);
        for (p = holes)
            translate([p.x, p.y, -eps]) cylinder(d = hole_d, h = size.z + 2 * eps);
    }
}

module battery_pcb_model() {
    board_outline(battery_pcb, battery_holes, battery_hole_d);
}

module battery_pack_model() {
    translate([battery_pack_offset.x - battery_pack_size.x / 2,
            battery_pack_offset.y - battery_pack_size.y / 2, battery_pcb.z])
        cube([battery_pack_size.x, battery_pack_size.y, battery_assembly_h - battery_pcb.z]);
}

module usb_connector_profile() {
    rounded_rect([usb_connector_size.y, usb_connector_size.z], usb_connector_corner_r);
}

module usb_connector_model() {
    yz_plane(-battery_pcb.x / 2 - usb_protrusion, [0, usb_axis_from_pcb_bottom])
        linear_extrude(usb_connector_size.x) usb_connector_profile();
}

module perfboard_model() {
    board_outline(perf_size, perf_holes, perf_hole_d);
}

module perf_components_model() {
    translate([-perf_size.x / 2 + perf_component_inset, -perf_size.y / 2 + perf_component_inset,
            perf_size.z])
        cube([perf_size.x - 2 * perf_component_inset, perf_size.y - 2 * perf_component_inset,
            max(perf_component_h, perf_assembly_h - perf_size.z)]);
}

module perf_solder_keepout() {
    difference() {
        translate([-perf_size.x / 2, -perf_size.y / 2, -perf_under_clear])
            cube([perf_size.x, perf_size.y, perf_under_clear]);
        for (p = perf_holes)
            translate([p.x, p.y, -perf_under_clear - eps])
                cylinder(d = perf_standoff_d + 2 * fit, h = perf_under_clear + 2 * eps);
    }
}

// The outer face is X=0. Terminals and leads run inward (negative X).
module rocker_model(flange_gap = 0) {
    yz_plane(0, [0, 0]) {
        translate([0, 0, flange_gap]) cylinder(d = switch_flange_d, h = switch_flange_h - flange_gap);
        translate([0, 0, -switch_body_depth])
            cylinder(d = switch_body_d, h = switch_body_depth);
        rotate([0, 0, switch_key_angle])
            translate([switch_body_d / 2 - eps, -switch_key.y / 2, -switch_key.x])
                cube([switch_key.z + eps, switch_key.y, switch_key.x]);
        translate([-switch_tail_box.x / 4, -switch_tail_box.y / 4, -switch_total_depth])
            cube([switch_tail_box.x / 2, switch_tail_box.y / 2,
                switch_total_depth - switch_body_depth + eps]);
    }
}

module switch_lead_keepout() {
    translate([-switch_wire_depth, -switch_tail_box.x / 2, -switch_tail_box.y / 2])
        cube([switch_wire_depth - switch_body_depth, switch_tail_box.x, switch_tail_box.y]);
}

module servo_model() {
    translate([-servo_size.x / 2, -servo_size.y / 2, 0])
        cube([servo_size.x, servo_size.y, servo_size.z - servo_shaft_above_case]);
    translate([servo_shaft_xy.x, servo_shaft_xy.y,
            servo_size.z - servo_shaft_above_case - eps])
        cylinder(d = servo_shaft_d, h = servo_shaft_above_case + eps);
    for (p = servo_ear_xy)
        translate([p.x, p.y, servo_ear_from_bottom])
            difference() {
                hull() {
                    cylinder(d = servo_ear_w, h = servo_ear_t);
                    translate([-sign(p.x) * (abs(p.x) - servo_size.x / 2), 0, 0])
                        cylinder(d = servo_ear_w, h = servo_ear_t);
                }
                translate([0, 0, -eps]) cylinder(d = servo_ear_hole_d, h = servo_ear_t + 2 * eps);
            }
}

module servo_wire_keepout() {
    translate([-servo_size.x / 2 - servo_lead_keepout.x, -servo_lead_keepout.y / 2, servo_lead_bottom])
        cube(servo_lead_keepout);
}

module horn_model() {
    difference() {
        union() {
            translate([0, 0, -horn_plate_t])
                linear_extrude(horn_plate_t) rounded_rect(horn_body_size, horn_body_size.y / 2);
            translate([0, 0, -horn_centre_h])
                cylinder(d = horn_centre_d, h = horn_centre_h);
        }
        for (p = disc_horn_pattern)
            translate([p.x, p.y, -horn_centre_h - eps])
                cylinder(d = horn_screw_d, h = horn_centre_h + 2 * eps);
        translate([0, 0, -horn_centre_h - eps])
            cylinder(d = servo_shaft_d + 2 * eps, h = horn_centre_h - horn_face_above_shaft + 2 * eps);
    }
}

// Mating fasteners are simple visual references. Shanks include the thread envelope.
module screw_model(major, head, head_height, length) {
    cylinder(d = major, h = length);
    translate([0, 0, -head_height]) cylinder(d = head, h = head_height + eps);
}
