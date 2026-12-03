// Parametric two-piece handheld instrument enclosure.
// Dimensions are millimeters. The XY origin is the enclosure center; Z=0 is the
// outside bottom face in the assembled orientation. No external libraries are required.

// Primary enclosure parameters.
inner_x = 140;                 // Internal width (X).
inner_y = 85;                  // Internal length (Y).
inner_z = 32;                  // Clear internal height between floor and roof.
split_ratio = 0.65;            // Bottom shell share of the overall exterior height.
wall_thickness = 2.8;          // Main perimeter wall thickness.
top_bottom_thickness = 2.4;    // Floor and roof thickness.
corner_radius = 8.0;           // External XY corner radius.
edge_chamfer = 1.2;            // Bevel at the outside top and bottom edges.
fit_tolerance = 0.25;          // Clearance for the mating perimeter lip.
$fn = 64;                      // Curve resolution.

// RF/environment material guidance (material is selected by the user in the slicer).
// Prefer unfilled, non-conductive, UV-stabilized ASA or outdoor-grade PC for sunlight exposure.
// Confirm dielectric constant and loss tangent across 200-2000 MHz for the chosen exact grade;
// avoid carbon/metal-filled filaments, conductive coatings, and metallic pigments near the antenna.
// RF transparency depends on wall thickness, geometry, moisture, and antenna placement—not only resin.
rf_frequency_range_mhz = [200, 2000];

// Output mode: "print", "assembled", or "cross_section".
render_mode = "print";

// Feature parameters intended for straightforward customization.
window_center = [0, 0];
window_x = 110;
window_y = 66;
window_corner_radius = 1.5;
display_shelf_x = 120;         // Approximate module envelope; adjust to the actual TFT.
display_shelf_y = 76;
display_shelf_depth = 1.6;

pcb_standoff_positions = [     // XY coordinates relative to the enclosure center.
    [-50, -27.5],
    [ 50, -27.5],
    [-50,  27.5],
    [ 50,  27.5]
];
standoff_height = 6;
standoff_outer_diameter = 7.5;
standoff_pilot_diameter = 2.1; // Starting pilot for M2.5 self-tapping screws; verify by material.
standoff_pilot_depth = 5.5;

boss_positions = [             // Corner locations, kept clear of the display shelf and PCB posts.
    [-inner_x / 2 + 5.75, -inner_y / 2 + 4.5],
    [ inner_x / 2 - 5.75, -inner_y / 2 + 4.5],
    [-inner_x / 2 + 5.75,  inner_y / 2 - 4.5],
    [ inner_x / 2 - 5.75,  inner_y / 2 - 4.5]
];
boss_outer_diameter = 8.5;
insert_hole_diameter = 4.2;    // Tune to the selected 4.6 mm OD heat-set insert and print process.
insert_depth = 5;

usb_center_y = 0;
usb_port_z_from_floor = 12;
usb_opening_width = 9.0 + fit_tolerance;
usb_opening_height = 3.2 + fit_tolerance;
waist_depth = 1.0;             // 1 mm per side gives an approximately 2 mm total waist.
waist_height_fraction = 0.5;
waist_transition_fraction = 0.14;

// Derived dimensions.
outer_x = inner_x + 2 * wall_thickness;
outer_y = inner_y + 2 * wall_thickness;
overall_z = inner_z + 2 * top_bottom_thickness;
split_z = overall_z * split_ratio;
floor_z = top_bottom_thickness;
roof_inner_z = overall_z - top_bottom_thickness;
lip_depth = 3.2;
lip_wall = 1.2;
lip_outer_x = inner_x + 0.8;
lip_outer_y = inner_y + 0.8;
lip_inner_x = lip_outer_x - 2 * lip_wall;
lip_inner_y = lip_outer_y - 2 * lip_wall;
groove_outer_x = lip_outer_x + 2 * fit_tolerance;
groove_outer_y = lip_outer_y + 2 * fit_tolerance;
groove_inner_x = lip_inner_x - 2 * fit_tolerance;
groove_inner_y = lip_inner_y - 2 * fit_tolerance;
boss_bottom_z = split_z + lip_depth + 1.0;
boss_height = roof_inner_z - boss_bottom_z;
waist_center_z = overall_z * waist_height_fraction;
waist_transition = overall_z * waist_transition_fraction;

// A centered rounded rectangle used for the shell profiles and perimeter rings.
module rounded_rect_2d(width, length, radius) {
    offset(r = radius)
        square([max(0.01, width - 2 * radius), max(0.01, length - 2 * radius)], center = true);
}

// Thin rounded profile for an outer-envelope station, including edge bevel and waist insets.
module outer_profile(z_position, inset) {
    // Translate this rounded profile to its specified Z station in the outer shell.
    translate([0, 0, z_position])
        linear_extrude(height = 0.02)
            rounded_rect_2d(
                outer_x - 2 * inset,
                outer_y - 2 * inset,
                max(0.1, corner_radius - inset)
            );
}

// Hull only adjacent profiles, so waist insets remain visible instead of being hulled away.
module outer_segment(z1, inset1, z2, inset2) {
    hull() {
        outer_profile(z1, inset1);
        outer_profile(z2, inset2);
    }
}

// Smooth exterior shell with planar edge chamfers and a subtle 2 mm total X-side waist.
module outer_envelope() {
    waist_start_z = waist_center_z - waist_transition;
    waist_end_z = waist_center_z + waist_transition;
    union() {
        outer_segment(0, edge_chamfer, edge_chamfer, 0);
        outer_segment(edge_chamfer, 0, waist_start_z, 0);
        outer_segment(waist_start_z, 0, waist_center_z, waist_depth);
        outer_segment(waist_center_z, waist_depth, waist_end_z, 0);
        outer_segment(waist_end_z, 0, overall_z - edge_chamfer, 0);
        outer_segment(overall_z - edge_chamfer, 0, overall_z, edge_chamfer);
    }
}

// Rounded cavity volume, positioned at the requested floor and extending beyond its opening.
module cavity_volume(z_start, z_end) {
    // Translate the interior cutout vertically so it leaves the specified floor/roof thickness.
    translate([0, 0, z_start])
        linear_extrude(height = z_end - z_start)
            rounded_rect_2d(inner_x, inner_y, max(0.1, corner_radius - wall_thickness));
}

// Annular rounded-rectangle ring for the bottom tongue and top groove cutter.
module perimeter_ring(z_start, height, outer_width, outer_length, inner_width, inner_length) {
    // Translate the mating ring to the split line's vertical region.
    translate([0, 0, z_start])
        linear_extrude(height = height)
            difference() {
                rounded_rect_2d(outer_width, outer_length, max(0.1, corner_radius - wall_thickness / 2));
                rounded_rect_2d(inner_width, inner_length, max(0.1, corner_radius - wall_thickness / 2 - lip_wall));
            }
}

// Clip the full outer envelope to one shell's Z range.
module shell_outer_section(z_start, z_end) {
    intersection() {
        outer_envelope();
        // Translate the clipping box to the shell's lower Z boundary.
        translate([-outer_x / 2 - 5, -outer_y / 2 - 5, z_start])
            cube([outer_x + 10, outer_y + 10, z_end - z_start]);
    }
}

// Three low-profile rounded grip bars on each X side of the lower shell.
module grip_ribs() {
    for (rib_z = [split_z * 0.34, split_z * 0.46, split_z * 0.58]) {
        for (side = [-1, 1]) {
            hull() {
                // Position the first rounded rib end near the front half of an outer X wall.
                translate([side * (outer_x / 2 - 0.2), -15, rib_z])
                    sphere(r = 0.75);
                // Position the second rounded rib end to create a comfortable horizontal grip bar.
                translate([side * (outer_x / 2 - 0.2), 15, rib_z])
                    sphere(r = 0.75);
            }
        }
    }
}

// Rounded USB-C pill cutter running through the left X wall.
module usb_port_cutter() {
    port_radius = usb_opening_height / 2;
    port_end_offset = (usb_opening_width - usb_opening_height) / 2;
    port_center_z = floor_z + usb_port_z_from_floor;
    hull() {
        // Position and orient one pill end so its cylinder axis passes through the left wall.
        translate([-outer_x / 2 - 1, usb_center_y - port_end_offset, port_center_z])
            rotate([0, 90, 0])
                cylinder(h = wall_thickness + 2, r = port_radius);
        // Position and orient the opposite pill end to complete the rounded USB-C opening.
        translate([-outer_x / 2 - 1, usb_center_y + port_end_offset, port_center_z])
            rotate([0, 90, 0])
                cylinder(h = wall_thickness + 2, r = port_radius);
    }
}

// Bottom-shell clearance hole with a recessed screw-head counterbore.
module bottom_screw_cutters() {
    for (position = boss_positions) {
        // Translate the clearance bore to the matching top-shell boss location.
        translate([position[0], position[1], -0.1])
            cylinder(h = floor_z + 0.2, d = 3.2);
        // Translate the wider counterbore to the exterior underside of the bottom shell.
        translate([position[0], position[1], -0.1])
            cylinder(h = 2.0 + 0.1, d = 6.2);
    }
}

// Separate standoff geometry keeps the pilot holes open after union with the shell floor.
module pcb_standoffs() {
    for (position = pcb_standoff_positions) {
        difference() {
            // Translate each mounting post to its editable PCB footprint coordinate.
            translate([position[0], position[1], floor_z])
                cylinder(h = standoff_height, d = standoff_outer_diameter);
            // Translate each blind pilot bore from the top of its post down to the requested depth.
            translate([position[0], position[1], floor_z + standoff_height - standoff_pilot_depth])
                cylinder(h = standoff_pilot_depth + 0.1, d = standoff_pilot_diameter);
        }
    }
}

// Top-shell boss with a blind heat-set insert bore opening toward the enclosure interior.
module insert_boss(position) {
    difference() {
        // Translate the boss to its corner coordinate and extend it down from the roof underside.
        translate([position[0], position[1], boss_bottom_z])
            cylinder(h = boss_height, d = boss_outer_diameter);
        // Translate the insert bore to the boss's lower end, leaving the roof intact above it.
        translate([position[0], position[1], boss_bottom_z - 0.01])
            cylinder(h = insert_depth + 0.01, d = insert_hole_diameter);
    }
}

// Bottom clamshell: floor, side walls, USB-C opening, screw counterbores, tongue, and PCB posts.
module bottom_shell() {
    union() {
        difference() {
            shell_outer_section(0, split_z);
            cavity_volume(floor_z, split_z + 0.2);
            usb_port_cutter();
            bottom_screw_cutters();
        }
        perimeter_ring(
            split_z - lip_depth,
            2 * lip_depth,
            lip_outer_x,
            lip_outer_y,
            lip_inner_x,
            lip_inner_y
        );
        pcb_standoffs();
        grip_ribs();
    }
}

// Top clamshell: roof, display aperture/shelf, insert bosses, and mating groove.
module top_shell() {
    union() {
        difference() {
            shell_outer_section(split_z, overall_z);
            cavity_volume(split_z - 0.1, roof_inner_z + 0.1);
            perimeter_ring(
                split_z - 0.05,
                lip_depth + 0.1,
                groove_outer_x,
                groove_outer_y,
                groove_inner_x,
                groove_inner_y
            );
            // Translate the active display opening to its editable center and cut through the roof.
            translate([window_center[0], window_center[1], roof_inner_z - 0.1])
                linear_extrude(height = top_bottom_thickness + 0.3)
                    rounded_rect_2d(window_x, window_y, window_corner_radius);
            // Translate the larger underside display shelf and recess it into the roof.
            translate([window_center[0], window_center[1], roof_inner_z - display_shelf_depth])
                linear_extrude(height = display_shelf_depth + 0.1)
                    rounded_rect_2d(display_shelf_x, display_shelf_y, 2.0);
        }
        for (position = boss_positions)
            insert_boss(position);
    }
}

// Place the two shells side-by-side for printing or together for fit inspection.
module assembly_preview() {
    if (render_mode == "print") {
        bottom_shell();
        // Translate and flip the top half so its outer roof rests on Z=0 beside the bottom half.
        translate([outer_x + 18, 0, overall_z])
            rotate([180, 0, 0])
                top_shell();
    } else if (render_mode == "assembled") {
        bottom_shell();
        top_shell();
    } else if (render_mode == "cross_section") {
        intersection() {
            union() {
                bottom_shell();
                top_shell();
            }
            // Translate the clipping box to keep the positive-Y half of the closed assembly.
            translate([-outer_x / 2 - 5, 0, -1])
                cube([outer_x + 10, outer_y / 2 + 10, overall_z + 2]);
        }
    } else {
        echo("render_mode must be print, assembled, or cross_section");
    }
}

assembly_preview();
