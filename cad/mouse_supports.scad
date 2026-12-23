include <parameters.scad>
use <geometry.scad>

module mouse_strip(height) {
    linear_extrude(height) rounded_rect(mouse_strip_size, mouse_strip_r);
}

mouse_strip(mouse_strip_heights[1]);
