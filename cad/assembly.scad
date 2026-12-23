include <parameters.scad>
use <geometry.scad>
use <base.scad>
use <lid.scad>
use <battery_mount.scad>
use <servo_mount.scad>
use <rotating_disc.scad>
use <mouse_supports.scad>
use <hardware_models.scad>

/* [Assembly preview] */
view = "assembly"; // [assembly,exploded,clearance]
show_hardware = true;
show_fasteners = false;
show_lid = true;
show_mouse_supports = false;
show_keepouts = false;

module place_lid() {
    translate([0, 0, lid_z]) children();
}

module place_disc() {
    translate([disc_xy.x, disc_xy.y, disc_top_z - disc_t + servo_z_adjust]) children();
}

module place_horn() {
    translate([disc_xy.x, disc_xy.y, disc_horn_z + servo_z_adjust]) children();
}

module place_bracket() {
    translate([servo_body_xy.x, servo_body_xy.y, servo_plate_z + servo_z_adjust]) children();
}

module place_servo() {
    place_bracket() translate([0, 0, servo_bracket_t - servo_ear_from_bottom]) children();
}

module place_battery_pcb() {
    translate([battery_xy.x, battery_xy.y, battery_pcb_z]) children();
}

module battery_standoffs() {
    for (p = battery_holes)
        translate([battery_xy.x + p.x, battery_xy.y + p.y, battery_mount_z])
            battery_standoff();
}

module place_perfboard() {
    translate([perf_xy.x, perf_xy.y, perf_pcb_z]) children();
}

module place_switch() {
    translate([box_size.x / 2, switch_yz.x, switch_yz.y]) children();
}

module servo_shoes() {
    place_bracket()
        for (p = servo_ear_xy)
            translate([p.x, p.y, -servo_shoe_size.z])
                rotate([0, 0, p.x > 0 ? 0 : 180]) servo_shoe();
}

module servo_shims() {
    stack = servo_z_travel + servo_z_adjust;
    if (stack > 0)
        for (p = servo_post_xy)
            translate([p.x, p.y, servo_post_z]) servo_shim(stack);
}

module usb_plug_keepout() {
    // Only the plug tip enters the wall. Use the receptacle face as its bounding size.
    if (usb_port_recess > 0)
        yz_plane(-box_size.x / 2 - eps, usb_axis)
            linear_extrude(usb_port_recess + eps) usb_connector_profile();
}

module switch_occupied() {
    place_switch() {
        // The flange seats on the outer face. Exclude that shared plane.
        rocker_model(flange_gap = eps);
        switch_lead_keepout();
    }
}

module servo_occupied() {
    place_servo() {
        servo_model();
        servo_wire_keepout();
    }
}

module rotating_occupied() {
    place_disc() {
        rotating_disc();
        translate([0, 0, disc_t]) cylinder(d = disc_d, h = disc_paper_t);
    }
    place_horn() horn_model();
}

module battery_occupied() {
    battery_standoffs();
    place_battery_pcb() {
        battery_pcb_model();
        battery_pack_model();
        usb_connector_model();
    }
}

module perfboard_occupied() {
    place_perfboard() {
        perfboard_model();
        perf_components_model();
        perf_solder_keepout();
    }
}

module servo_mount_occupied() {
    place_bracket() servo_bracket();
    servo_shims();
    servo_shoes();
}

module deck_supports() {
    for (i = [0 : len(mouse_strip_preview_xy) - 1]) {
        p = mouse_strip_preview_xy[i];
        translate([p.x, p.y, box_size.z])
            rotate([0, 0, mouse_strip_preview_angles[i]]) mouse_strip(mouse_strip_heights[1]);
    }
}

module assembled_fasteners() {
    for (p = lid_screw_xy)
        translate([p.x, p.y, tower_top_z - tower_grip])
            screw_model(screw3_d, screw3_head, screw3_head_h, screw3_length);
    for (p = servo_post_xy)
        translate([p.x, p.y, servo_plate_z + servo_z_adjust + servo_bracket_t])
            mirror([0, 0, 1]) screw_model(screw3_d, screw3_head, screw3_head_h, servo_post_screw);
    for (p = battery_holes)
        translate([battery_xy.x + p.x, battery_xy.y + p.y, battery_mount_head_recess])
            screw_model(screw2_d, screw2_head, screw2_head_h, battery_mount_screw);
    place_battery_pcb()
        for (p = battery_holes)
            translate([p.x, p.y, battery_pcb.z])
                mirror([0, 0, 1]) screw_model(screw2_d, screw2_head, screw2_head_h, battery_pcb_screw);
    place_perfboard()
        for (p = perf_holes)
            translate([p.x, p.y, perf_size.z])
                mirror([0, 0, 1]) screw_model(screw2_d, screw2_head, screw2_head_h, perf_screw);
    place_bracket()
        for (p = servo_ear_xy)
            translate([p.x, p.y, servo_bracket_t + servo_ear_t])
                mirror([0, 0, 1]) screw_model(screw2_d, screw2_head, screw2_head_h, servo_ear_screw);
    place_horn()
        for (p = disc_horn_pattern)
            translate([p.x, p.y, -horn_plate_t])
                screw_model(horn_screw_d, horn_screw_head, screw2_head_h, disc_horn_screw);
}

module preview_assembly(gap) {
    color("#334756") base();
    color("#ecad37") translate([0, 1.5 * gap, gap]) battery_standoffs();
    color("#6399bf") translate([0, 0, gap]) servo_mount_occupied();
    if (show_hardware) {
        translate([0, 1.5 * gap, 2 * gap]) place_battery_pcb() {
            color("#4f955e") battery_pcb_model();
            color("#b3ae95") battery_pack_model();
            color("silver") usb_connector_model();
        }
        translate([0, 0, 2 * gap]) {
            place_perfboard() {
                color("#b18652") perfboard_model();
                color("#788344") perf_components_model();
            }
            color("#175680") place_servo() servo_model();
        }
        translate([gap, 0, 0]) color("#26292c") place_switch() rocker_model();
        color("#dbe1e6") translate([0, 0, 3 * gap]) place_horn() horn_model();
    }
    color("#42515c") translate([0, 0, 3.5 * gap]) place_disc() rotating_disc();
    translate([-2.5 * gap, 0, 4.5 * gap]) {
        if (show_lid) color("#cfd8de") place_lid() lid();
        if (show_mouse_supports) color("#789ca3") deck_supports();
    }
    if (show_fasteners && gap == 0) color("silver") assembled_fasteners();
    if (show_keepouts && gap == 0) {
        color("yellow", 0.4) usb_plug_keepout();
        color("yellow", 0.4) place_switch() switch_lead_keepout();
        color("yellow", 0.4) place_servo() servo_wire_keepout();
        color("yellow", 0.4) place_perfboard() perf_solder_keepout();
    }
}

// Only positive-volume intersections are output. Mating surfaces may touch.
module clearance_collisions() {
    intersection() {
        union() { base(); place_lid() lid(); }
        union() {
            rotating_occupied();
            servo_occupied();
            servo_mount_occupied();
            battery_occupied();
            perfboard_occupied();
            switch_occupied();
            usb_plug_keepout();
        }
    }
    intersection() {
        servo_mount_occupied();
        union() { servo_occupied(); rotating_occupied(); }
    }
    intersection() { rotating_occupied(); servo_occupied(); }
    intersection() {
        battery_occupied();
        union() { perfboard_occupied(); servo_mount_occupied(); servo_occupied(); switch_occupied(); }
    }
    intersection() {
        place_battery_pcb() usb_connector_model();
        battery_standoffs();
    }
    intersection() {
        perfboard_occupied();
        union() { servo_mount_occupied(); servo_occupied(); switch_occupied(); }
    }
    intersection() {
        switch_occupied();
        union() { servo_mount_occupied(); servo_occupied(); rotating_occupied(); }
    }
}

module validate_parameters() {
    assert(abs(servo_z_adjust) <= servo_z_travel, "Servo adjustment is outside the shim range.");
    assert(disc_recess - servo_z_travel - disc_paper_t >= disc_min_recess,
        "Disc or paper is too high at maximum shim height.");
    assert(servo_post_z >= floor_t + servo_post_pilot,
        "Servo posts are too short for the pilot depth.");
    assert(battery_pcb_standoff >= battery_under_clear && perf_standoff_h >= perf_under_clear,
        "PCB underside clearance is too small.");
    assert(battery_pcb_z + battery_assembly_h < lid_z, "Battery height exceeds the lid clearance.");
    assert(switch_panel_t <= wall, "Set the enclosure wall at least as thick as the switch panel.");
    assert(usb_panel_t > 0 && usb_panel_t <= wall, "Set the USB panel thickness within the enclosure wall.");
    assert(usb_opening_corner_r > 0 && 2 * usb_opening_corner_r <= min(usb_opening),
        "Set the USB opening radius to at most half its smallest dimension.");
    assert(box_size.x <= printer_volume.x && box_size.y <= printer_volume.y
        && box_size.z <= printer_volume.z, "The enclosure exceeds the selected printer volume.");
    assert(tower_access_d > tower_seat_d && tower_seat_d > screw3_head,
        "The lid screw head does not fit the bottom access and seat.");
    assert(lid_boss_h + lid_t - lid_pilot_depth >= pilot_min_skin
        && disc_t + disc_hub_h - disc_horn_pilot_depth >= pilot_min_skin,
        "A blind pilot would leave too little material above an exterior surface.");
    assert(battery_mount_height - battery_mount_pilot - battery_pcb_pilot + eps >= pilot_min_skin,
        "Leave material between the opposed battery standoff pilots.");
    assert(battery_mount_head_d > screw2_head && battery_mount_head_recess >= screw2_head_h
        && battery_mount_grip >= pilot_min_skin, "The battery floor screw needs a recessed seat.");
    assert((lid_boss_d - screw3_pilot) / 2 >= pilot_min_wall
        && (perf_land_d - screw2_pilot) / 2 >= pilot_min_wall,
        "A screw boss has too little wall around its pilot.");
    for (p = disc_horn_pattern)
        assert(norm(p) + horn_screw_d / 2 + pilot_min_wall <= disc_hub_d / 2
            && norm(p) - horn_screw_d / 2 - pilot_min_wall >= horn_service_d / 2,
            "A horn pilot is too close to the rim of the hub or the centre access hole.");
    for (joint = [
        [screw3_length - tower_grip, lid_pilot_depth, screw3_d],
        [servo_post_screw - servo_bracket_t, servo_post_pilot, screw3_d],
        [servo_post_screw - servo_bracket_t - 2 * servo_z_travel, servo_post_pilot, screw3_d],
        [servo_ear_screw - servo_bracket_t - servo_ear_t, servo_shoe_pilot, screw2_d],
        [perf_screw - perf_size.z, perf_pilot_depth, screw2_d],
        [battery_mount_screw - battery_mount_grip, battery_mount_pilot, screw2_d],
        [battery_pcb_screw - battery_pcb.z, battery_pcb_pilot, screw2_d],
        [disc_horn_screw - horn_plate_t, disc_horn_pilot_depth, horn_screw_d]
    ]) {
        assert(joint[0] <= joint[1] + eps, str("A screw bottoms out in its pilot: ", joint));
        assert(joint[0] - screw_tip_allowance + eps >= joint[2] * pilot_min_engagement_ratio,
            str("A screw has too little engagement in its boss: ", joint));
    }
    children();
}

validate_parameters()
    if (view == "assembly") preview_assembly(0);
    else if (view == "exploded") preview_assembly(explode_gap);
    else if (view == "clearance") {
        if ($preview) %preview_assembly(0);
        color("red") clearance_collisions();
    }
    else assert(false, str("Unknown assembly view: ", view));
