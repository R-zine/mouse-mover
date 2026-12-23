// Millimetres. XY is centred on the enclosure. Z=0 is the outside of its floor.

/* [Enclosure and printing] */
box_size = [190, 125, 48];
wall = 2.4;
floor_t = 2.4;
lid_t = 3;
corner_r = 5;
fit = 0.4;                // General sliding clearance per side
nozzle = 0.4;
layer = 0.2;
printer_volume = [400, 400, 450];
facets = 64;

/* [Thread-forming screws for plastic] */
screw3_d = 3;
screw3_pilot = 2.6;       // Selected on the printed Ø3 screw coupon
screw3_clear = 3.4;
screw3_head = 5.6;
screw3_head_h = 2.2;
screw3_length = 10;       // Lid, measured under the pan head
screw2_d = 2;
screw2_pilot = 1.6;
screw2_clear = 2.4;
screw2_head = 4;
screw2_head_h = 1.5;
horn_screw_d = 1.6;
horn_screw_pilot = 1.25;
horn_screw_head = 3;
pilot_lead_depth = 0.4;
pilot_lead_extra = 0.2;
screw_tip_allowance = 0.4;
pilot_min_skin = 0.8;
pilot_min_wall = 2 * nozzle;
pilot_min_engagement_ratio = 1.2;
pilot3_coupon_sizes = [2.2, 2.4, 2.6];
pilot2_coupon_sizes = [1.4, 1.6, 1.8];
pilot_horn_coupon_sizes = [1.15, 1.25, 1.35];

/* [Lid fastening] */
lid_screw_inset = [9, 7];
lid_boss_d = 9;
lid_boss_h = 8;
lid_pilot_depth = 8.3;
tower_d = 11;
tower_grip = 2.8;
tower_access_d = 7.2;
tower_seat_d = 6;
lid_tab_x = [-48, 47];
lid_tab_size = [14, 2.4, 2.6];
lid_tab_tip = 0.6;

/* [JL-1P and USB opening] */
battery_pcb = [89, 21.5, 1];
battery_assembly_h = 28.5;
battery_hole_d = 2;
battery_hole_pitch = [83, 15.5];
battery_hole_edge = [3, 3];    // From the USB end and the negative Y edge
battery_y = 38;
battery_pcb_wall_gap = 0.4;        // Clearance to the locally thinned USB panel
battery_under_clear = 5;
battery_pcb_standoff = 9.6;        // Base floor to the PCB underside
battery_mount_d = 4.8;
battery_mount_land_d = 4;          // Narrow end seats against the PCB
battery_mount_pad_d = 5.8;
battery_mount_pad_h = 1.2;
battery_mount_head_d = 4.6;
battery_mount_head_recess = 1.6;
battery_mount_travel = [-2, 2];
battery_usb_mount_travel = [-0.5, 2]; // Reduced travel toward the enclosure wall
battery_mount_pilot = 3.4;
battery_mount_screw = 5;           // From the underside of the enclosure
battery_pcb_pilot = 4.2;
battery_pcb_screw = 5;
battery_pack_size = [66, 19.5];    // Approximate upper-envelope footprint
battery_pack_offset = [4, 0];     // Relative to PCB centre
usb_protrusion = 1;
usb_connector_size = [7, 9, 3];    // Assumed depth, measured receptacle width and height
usb_connector_corner_r = 1.5;    // Nominal receptacle end radius
usb_axis_from_pcb_bottom = -1.6;  // Nominal centre below the PCB, opposite the battery
usb_opening_shift = [0, 0];        // Y, Z from connector axis
usb_opening = [10, 4];             // Clearance around the 9 x 3 receptacle
usb_opening_corner_r = 2;
usb_panel_t = 1.2;                 // Inner relief keeps the connector close to the outside face
led_holes = false;
led_d = 2;
led_offsets = [[-15, 0], [15, 0]];

/* [Perfboard] */
perf_xy = [-39, -13];
perf_size = [90, 70, 2.5];
perf_assembly_h = 25;
perf_component_h = 19;
perf_component_inset = 6;         // Approximate keep-out from board edges
perf_hole_d = 2;
perf_hole_pitch = [84, 64];
perf_hole_edge = [3, 3];          // From negative X and negative Y
perf_under_clear = 4;
perf_standoff_h = 6;
perf_standoff_d = 5.8;
perf_land_d = 4.8;
perf_land_h = 1;
perf_pilot_depth = 4.2;
perf_screw = 6;

/* [Rocker switch] */
switch_yz = [34, 22.5];
switch_flange_d = 22;
switch_flange_h = 1.6;
switch_body_d = 20;
switch_body_depth = 16;
switch_total_depth = 29;
switch_wire_depth = 40;
switch_tail_box = [12, 14];        // Width and height of wiring keep-out
switch_key = [8, 1, 1];            // Axial length, width, radial height
switch_key_angle = 90;             // Degrees in the cutout plane from +Y
switch_cutout_d = 20.2;
switch_panel_t = 2;
switch_relief_size = 27;
switch_coupon_sizes = [20.0, 20.2, 20.4, 20.6];

/* [Servo and replaceable bracket] */
servo_size = [23, 12.2, 29];
servo_shaft_xy = [5.5, 0];        // Shaft relative to body centre
servo_shaft_d = 5.8;
servo_shaft_above_case = 4;
servo_ear_from_bottom = 16.5;
servo_ear_t = 2.2;
servo_ear_pitch = 28;
servo_ear_hole_d = 2.2;
servo_ear_w = 7;
servo_body_cutout = [24, 13];
servo_slot_travel = 1.2;
servo_bracket_size = [64, 22];
servo_bracket_t = 2.8;
servo_bracket_corner = 2;
servo_post_dx = 26;
servo_post_d = 10;
servo_post_pilot = 10.2;
servo_post_screw = 12;
servo_shoe_size = [5.4, 7, 5];
servo_shoe_offset = 0.9;
servo_shoe_pilot = 3.8;
servo_ear_screw = 8;
servo_shim_sizes = [1, 2];
servo_z_travel = 2;                // Plus and minus from nominal
servo_z_adjust = 0;                // Installed offset from nominal
servo_lead_keepout = [3, 6, 5];   // Exit on negative X by default
servo_lead_bottom = 1;

/* [Disc and original horn] */
disc_xy = [50, -21];
disc_d = 60;
disc_t = 2.5;
disc_radial_clearance = 0.6;
disc_recess = 2.8;                // Bare disc below deck at nominal height
disc_paper_t = 0.2;
disc_min_recess = 0.5;            // At highest position, with paper
disc_hub_d = 29;
disc_hub_h = 3;
disc_horn_pattern = [[-9, 0], [9, 0]];
disc_horn_pilot_depth = 4.3;
disc_horn_screw = 5;
horn_plate_t = 1.6;
horn_face_above_shaft = 1.5;
horn_body_size = [25, 7];
horn_centre_d = 9;
horn_centre_h = 3;
horn_service_d = 5;

/* [Mouse supports, feet and cable ties] */
mouse_strip_size = [80, 10];
mouse_strip_r = 2;
mouse_strip_heights = [0.8, 1.6, 2.4];
mouse_strip_preview_xy = [[49, 16], [6, -21]];
mouse_strip_preview_angles = [0, 90];
foot_recesses = false;
foot_inset = [16, 15];
foot_d = 10;
foot_depth = 0.8;
tie_positions = [[15, -5], [25, 22], [45, 37]];
tie_size = [11, 4, 7];
tie_slot = [4.5, 2, 2.2];          // Width, straight height, height from floor
front_vents = [-63, -51, -39, -27, -15, -3];
rear_vents = [-54, -44, -34, -24, 22, 32, 42];
vent_size = [3, 11];
vent_bottom = 17;

/* [Test fittings and preview] */
coupon_wall_margin = 5;
coupon_foot = 8;
coupon_gap = 3;
coupon_label_size = 3;
coupon_label_h = 0.4;
coupon_perf_corner_t = 2.4;
coupon_rail_width = 5;
coupon_servo_extra = 7;
coupon_pilot_boss_pitch = 14;
coupon_pilot_row_pitch = 17;
coupon_horn_boss_d = 5.8;
explode_gap = 26;

/* [Hidden] */
eps = 0.02;
$fn = facets;
lid_z = box_size.z - lid_t;
box_xy = [box_size.x, box_size.y];
inner_xy = box_xy - [2 * wall, 2 * wall];
lid_screw_xy = [for (sx = [-1, 1], sy = [-1, 1])
    [sx * (box_size.x / 2 - lid_screw_inset.x), sy * (box_size.y / 2 - lid_screw_inset.y)]];
tower_top_z = lid_z - lid_boss_h;
battery_mount_z = floor_t + battery_mount_pad_h;
battery_mount_height = battery_pcb_standoff - battery_mount_pad_h;
battery_mount_grip = battery_mount_z - battery_mount_head_recess;
battery_pcb_z = floor_t + battery_pcb_standoff;
battery_xy = [-box_size.x / 2 + usb_panel_t + battery_pcb_wall_gap + battery_pcb.x / 2, battery_y];
usb_axis = [battery_y, battery_pcb_z + usb_axis_from_pcb_bottom];
usb_opening_yz = usb_axis + usb_opening_shift;
usb_port_recess = usb_panel_t + battery_pcb_wall_gap - usb_protrusion;
perf_pcb_z = floor_t + perf_standoff_h;
disc_top_z = box_size.z - disc_recess;
disc_horn_z = disc_top_z - disc_t - disc_hub_h;
servo_body_xy = disc_xy - servo_shaft_xy;
servo_plate_z = disc_horn_z - (servo_size.z - servo_ear_from_bottom)
    - horn_face_above_shaft - servo_bracket_t;
servo_post_z = servo_plate_z - servo_z_travel;
servo_post_xy = [for (side = [-1, 1]) servo_body_xy + [side * servo_post_dx, 0]];
servo_ear_xy = [for (side = [-1, 1]) [side * servo_ear_pitch / 2, 0]];

function hole_grid(size, edge, pitch) = [
    for (ix = [0, 1], iy = [0, 1])
        [-size.x / 2 + edge.x + ix * pitch.x, -size.y / 2 + edge.y + iy * pitch.y]
];
battery_holes = hole_grid(battery_pcb, battery_hole_edge, battery_hole_pitch);
perf_holes = hole_grid(perf_size, perf_hole_edge, perf_hole_pitch);
