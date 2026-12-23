include <parameters.scad>
use <base.scad>
use <lid.scad>
use <battery_mount.scad>
use <servo_mount.scad>
use <rotating_disc.scad>
use <mouse_supports.scad>
use <test_fittings.scad>

part = "base"; // [base,lid,rotating_disc,servo_bracket,servo_shoe,servo_shim_1,servo_shim_2,battery_mount,mouse_support_1,mouse_support_2,mouse_support_3,switch_fit,usb_fit,perfboard_fit,battery_fit,servo_fit,screw_pilots]

if (part == "base") base();
else if (part == "lid") printable_lid();
else if (part == "rotating_disc") printable_disc();
else if (part == "servo_bracket") servo_bracket();
else if (part == "servo_shoe") servo_shoe();
else if (part == "servo_shim_1") servo_shim(servo_shim_sizes[0]);
else if (part == "servo_shim_2") servo_shim(servo_shim_sizes[1]);
else if (part == "battery_mount") battery_standoff();
else if (part == "mouse_support_1") mouse_strip(mouse_strip_heights[0]);
else if (part == "mouse_support_2") mouse_strip(mouse_strip_heights[1]);
else if (part == "mouse_support_3") mouse_strip(mouse_strip_heights[2]);
else if (part == "switch_fit") switch_coupon();
else if (part == "usb_fit") usb_coupon();
else if (part == "perfboard_fit") perfboard_coupon();
else if (part == "battery_fit") battery_coupon();
else if (part == "servo_fit") servo_coupon();
else if (part == "screw_pilots") screw_pilot_coupon();
else assert(false, str("Unknown printable part: ", part));
