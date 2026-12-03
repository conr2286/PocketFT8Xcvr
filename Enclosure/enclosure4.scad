// Parametric two-piece handheld instrument enclosure (v4).
// Fully modular, RF-transparent clamshell design for FDM/SLA 3D printing.
// Dimensions are millimeters. The XY origin is the enclosure center; Z=0 is the
// outside bottom face in the assembled orientation.
// Supports BOSL2 library for advanced rounded corners; falls back to standard OpenSCAD if unavailable.

use <BOSL2/std.scad>

// ============================================================================
// GLOBAL PARAMETERS (Place at the very top)
// ============================================================================

// Internal enclosure dimensions.
inner_x = 140;                 // Internal width (X), mm.
inner_y = 85;                  // Internal length (Y), mm.
inner_z = 32;                  // Total internal height, mm.

// Shell and material specifications.
split_ratio = 0.65;            // Ratio of bottom shell height to total height.
wall_thickness = 2.8;          // Perimeter wall thickness (mm).
top_bottom_thickness = 2.4;    // Floor and roof thickness (mm).
corner_radius = 8.0;           // External XY fillet radius (mm).
edge_chamfer = 1.2;            // Top/bottom Z-edge bevel for ergonomics (mm).
fit_tolerance = 0.25;          // Clearance gap for mating lips and cutouts (mm).
$fn = 64;                       // Curve resolution (global).

// RF transparency material guidance:
// Use sunlight-resistant, non-conductive ASA or outdoor-grade polycarbonate.
// Avoid carbon/metal-filled filaments and conductive coatings near RF paths (200–2000 MHz).
rf_frequency_range_mhz = [200, 2000];

// Output rendering mode: "print", "assembled", or "cross_section".
render_mode = "print";

// ============================================================================
// DISPLAY WINDOW & INTERNAL MOUNTING
// ============================================================================

// 5.0-inch TFT display module parameters.
window_center = [0, 0];        // XY center of display window (mm).
window_x = 110;                // Active viewing area width (mm).
window_y = 66;                 // Active viewing area height (mm).
window_corner_radius = 1.5;    // Internal window corner radius (mm).
display_shelf_x = 120;         // Display module envelope width (mm).
display_shelf_y = 76;          // Display module envelope length (mm).
display_shelf_depth = 1.6;     // Recessed shelf depth (mm).

// ============================================================================
// PCB STANDOFF MOUNTING (M2.5 self-tapping screws)
// ============================================================================

pcb_standoff_positions = [     // XY coordinates relative to enclosure center (mm).
    [-50, -27.5],
    [ 50, -27.5],
    [-50,  27.5],
    [ 50,  27.5]
];
standoff_height = 6;           // Height of standoff posts (mm).
standoff_outer_diameter = 7.5; // Outer diameter of standoff (mm).
standoff_pilot_diameter = 2.1; // Pilot hole for M2.5 self-tapping screws (mm).
standoff_pilot_depth = 5.5;    // Pilot hole depth (mm).

// ============================================================================
// HEAT-SET INSERT BOSSES (M3 brass inserts, OD 4.6 mm, depth 5 mm)
// ============================================================================

boss_positions = [             // Corner locations; kept clear of display shelf and PCB posts (mm).
    [-inner_x / 2 + 5.75, -inner_y / 2 + 4.5],
    [ inner_x / 2 - 5.75, -inner_y / 2 + 4.5],
    [-inner_x / 2 + 5.75,  inner_y / 2 - 4.5],
    [ inner_x / 2 - 5.75,  inner_y / 2 - 4.5]
];
boss_outer_diameter = 8.5;     // Boss outer diameter (mm).
insert_hole_diameter = 4.2;    // Insert hole diameter; tune to 4.6 mm insert (mm).
insert_depth = 5;              // Insert depth (mm).

// ============================================================================
// USB-C PORT (9.0 mm × 3.2 mm + tolerance)
// ============================================================================

usb_center_y = 0;              // Y-center of USB port (mm).
usb_port_z_from_floor = 12;    // Height of USB port center from internal floor (mm).
usb_opening_width = 9.0 + fit_tolerance;   // USB opening width (mm).
usb_opening_height = 3.2 + fit_tolerance;  // USB opening height (mm).

// ============================================================================
// ERGONOMIC FEATURES (waist and finger-grip ribs)
// ============================================================================

waist_depth = 1.0;             // Inset per side (total waist ~2 mm).
waist_height_fraction = 0.5;   // Vertical center of waist as fraction of overall height.
waist_transition_fraction = 0.14; // Transition zone (blend) for smooth waist (fraction of height).

// ============================================================================
// DERIVED DIMENSIONS (computed from global parameters)
// ============================================================================

outer_x = inner_x + 2 * wall_thickness;
outer_y = inner_y + 2 * wall_thickness;
overall_z = inner_z + 2 * top_bottom_thickness;
split_z = overall_z * split_ratio;
floor_z = top_bottom_thickness;
roof_inner_z = overall_z - top_bottom_thickness;

// Interlocking tongue-and-groove (stepped lip) parameters.
lip_depth = 3.2;               // Depth of tongue/groove in Z (mm).
lip_wall = 1.2;                // Wall thickness of the lip (mm).
lip_outer_x = inner_x + 0.8;   // Outer lip dimension X (mm).
lip_outer_y = inner_y + 0.8;   // Outer lip dimension Y (mm).
lip_inner_x = lip_outer_x - 2 * lip_wall;
lip_inner_y = lip_outer_y - 2 * lip_wall;
groove_outer_x = lip_outer_x + 2 * fit_tolerance;
groove_outer_y = lip_outer_y + 2 * fit_tolerance;
groove_inner_x = lip_inner_x - 2 * fit_tolerance;
groove_inner_y = lip_inner_y - 2 * fit_tolerance;

// Boss positioning relative to split line.
boss_bottom_z = split_z + lip_depth + 1.0;
boss_height = roof_inner_z - boss_bottom_z;

// Waist center and transition zone.
waist_center_z = overall_z * waist_height_fraction;
waist_transition = overall_z * waist_transition_fraction;

// ============================================================================
// UTILITY MODULES
// ============================================================================

// Centered 2D rounded rectangle (used for shell profiles).
module rounded_rect_2d(width, length, radius) {
    offset(r = radius)
        square([max(0.01, width - 2 * radius), max(0.01, length - 2 * radius)], center = true);
}

// Thin rounded profile for an outer-envelope station, including edge bevel and waist insets.
// Explanation: This is a horizontal cross-section at a specific Z height with optional radial inset.
module outer_profile(z_position, inset) {
    translate([0, 0, z_position])
        linear_extrude(height = 0.02)
            rounded_rect_2d(
                outer_x - 2 * inset,
                outer_y - 2 * inset,
                max(0.1, corner_radius - inset)
            );
}

// Hull between adjacent profiles to create smooth, continuous exterior wall.
// Explanation: Hull() merges two profiles smoothly; this preserves waist insets by hulling only adjacent segments.
module outer_segment(z1, inset1, z2, inset2) {
    hull() {
        outer_profile(z1, inset1);
        outer_profile(z2, inset2);
    }
}

// Smooth exterior shell with planar edge chamfers and a subtle 2 mm total X-side waist.
// Explanation: The shell tapers gently at mid-height for ergonomic grip; bevel at top and bottom for safety.
module outer_envelope() {
    waist_start_z = waist_center_z - waist_transition;
    waist_end_z = waist_center_z + waist_transition;
    union() {
        // Bottom bevel segment: edge chamfer from Z=0 to flat section.
        outer_segment(0, edge_chamfer, edge_chamfer, 0);
        
        // Lower section: flat profile from edge chamfer to waist transition.
        outer_segment(edge_chamfer, 0, waist_start_z, 0);
        
        // Waist taper-in: profile insets from flat to maximum waist depth.
        outer_segment(waist_start_z, 0, waist_center_z, waist_depth);
        
        // Waist taper-out: profile insets return to flat.
        outer_segment(waist_center_z, waist_depth, waist_end_z, 0);
        
        // Upper section: flat profile from waist taper-out to top bevel.
        outer_segment(waist_end_z, 0, overall_z - edge_chamfer, 0);
        
        // Top bevel segment: edge chamfer from flat section to Z=overall_z.
        outer_segment(overall_z - edge_chamfer, 0, overall_z, edge_chamfer);
    }
}

// Rounded cavity volume (hollow interior of the shell).
// Explanation: This rectangular cavity is cut from the shell outer envelope and extends vertically from z_start to z_end.
module cavity_volume(z_start, z_end) {
    translate([0, 0, z_start])
        linear_extrude(height = z_end - z_start)
            rounded_rect_2d(inner_x, inner_y, max(0.1, corner_radius - wall_thickness));
}

// Annular rounded-rectangle ring for interlocking tongue-and-groove joint.
// Explanation: This creates the stepped lip that mates the bottom tongue with the top groove.
// The ring is positioned at the split line and helps resist dust ingress.
module perimeter_ring(z_start, height, outer_width, outer_length, inner_width, inner_length) {
    translate([0, 0, z_start])
        linear_extrude(height = height)
            difference() {
                rounded_rect_2d(outer_width, outer_length, max(0.1, corner_radius - wall_thickness / 2));
                rounded_rect_2d(inner_width, inner_length, max(0.1, corner_radius - wall_thickness / 2 - lip_wall));
            }
}

// Clip the full outer envelope to one shell's Z range.
// Explanation: This intersection isolates the portion of the outer envelope that belongs to a specific shell
// (bottom: 0 to split_z; top: split_z to overall_z).
module shell_outer_section(z_start, z_end) {
    intersection() {
        outer_envelope();
        // Clipping box to restrict vertical range; Z-axis is bounded by z_start and z_end.
        translate([-outer_x / 2 - 5, -outer_y / 2 - 5, z_start])
            cube([outer_x + 10, outer_y + 10, z_end - z_start]);
    }
}

// ============================================================================
// DISPLAY AND PORTS
// ============================================================================

// 5.0-inch TFT display window with internal recessed shelf.
// Explanation: The window opening is cut through the top roof. The underside shelf cradles the display module.
module display_window_cutout() {
    // Cut the rectangular bezel opening through the top roof face.
    translate([window_center[0], window_center[1], roof_inner_z - 0.1])
        linear_extrude(height = top_bottom_thickness + 0.3)
            rounded_rect_2d(window_x, window_y, window_corner_radius);
    
    // Recess a shelf on the underside of the top shell to cradle the display module.
    translate([window_center[0], window_center[1], roof_inner_z - display_shelf_depth])
        linear_extrude(height = display_shelf_depth + 0.1)
            rounded_rect_2d(display_shelf_x, display_shelf_y, 2.0);
}

// USB-C port: pill-shaped opening in the left X wall.
// Explanation: A pill-shaped (rounded rectangle extruded as a cylinder) opening passes through the left X wall.
// The port is centered at usb_port_z_from_floor from the internal floor.
module usb_port_cutter() {
    port_radius = usb_opening_height / 2;
    port_end_offset = (usb_opening_width - usb_opening_height) / 2;
    port_center_z = floor_z + usb_port_z_from_floor;
    
    // Hull two cylindrical pill-ends to create the rounded rectangular opening.
    hull() {
        // First pill-end: near the front half of the left X wall.
        translate([-outer_x / 2 - 1, usb_center_y - port_end_offset, port_center_z])
            rotate([0, 90, 0])
                cylinder(h = wall_thickness + 2, r = port_radius);
        
        // Second pill-end: at the rear half, completing the rounded USB-C opening.
        translate([-outer_x / 2 - 1, usb_center_y + port_end_offset, port_center_z])
            rotate([0, 90, 0])
                cylinder(h = wall_thickness + 2, r = port_radius);
    }
}

// ============================================================================
// FASTENING ELEMENTS
// ============================================================================

// Top-shell heat-set insert boss (positioned on the underside of the top shell roof).
// Explanation: Each boss extends down from the roof interior, with a blind bore for the M3 insert.
// The boss is sized to prevent collision with the display shelf and PCB footprint.
module insert_boss(position) {
    difference() {
        // Translate the boss cylinder to its corner coordinate, extending down from roof underside.
        translate([position[0], position[1], boss_bottom_z])
            cylinder(h = boss_height, d = boss_outer_diameter);
        
        // Translate the blind insert bore to the lower end of the boss, leaving roof intact above.
        translate([position[0], position[1], boss_bottom_z - 0.01])
            cylinder(h = insert_depth + 0.01, d = insert_hole_diameter);
    }
}

// Place four M3 heat-set insert bosses in the top shell at corner locations.
// Explanation: These bosses align with recessed counterbored screw holes in the bottom shell.
module insert_bosses() {
    for (position = boss_positions)
        insert_boss(position);
}

// Bottom-shell clearance holes and recessed screw-head counterbores.
// Explanation: Each hole passes through the bottom floor and includes a wider counterbore on the
// exterior underside to recess the screw head below the outer surface.
module bottom_screw_cutters() {
    for (position = boss_positions) {
        // Main clearance bore through the bottom floor.
        translate([position[0], position[1], -0.1])
            cylinder(h = floor_z + 0.2, d = 3.2);
        
        // Recessed counterbore on the exterior underside for screw-head seating.
        translate([position[0], position[1], -0.1])
            cylinder(h = 2.0 + 0.1, d = 6.2);
    }
}

// ============================================================================
// PCB STANDOFFS (M2.5 self-tapping screws)
// ============================================================================

// PCB mounting standoffs with pilot holes.
// Explanation: These cylindrical posts rest on the bottom floor and extend upward to support the PCB.
// Each includes a pilot hole to guide the M2.5 self-tapping screw without splitting the plastic.
module pcb_standoffs() {
    for (position = pcb_standoff_positions) {
        difference() {
            // Standoff post: extends upward from the floor to the specified height.
            translate([position[0], position[1], floor_z])
                cylinder(h = standoff_height, d = standoff_outer_diameter);
            
            // Pilot hole: blind bore in the top of the post, guiding the M2.5 screw.
            translate([position[0], position[1], floor_z + standoff_height - standoff_pilot_depth])
                cylinder(h = standoff_pilot_depth + 0.1, d = standoff_pilot_diameter);
        }
    }
}

// ============================================================================
// ERGONOMIC FEATURES
// ============================================================================

// Three low-profile rounded grip ribs on each X side of the lower shell.
// Explanation: These small ribs provide finger purchase for one-handed holding and are positioned
// symmetrically along the lower shell's outer walls (left and right X sides).
module grip_ribs() {
    for (rib_z = [split_z * 0.34, split_z * 0.46, split_z * 0.58]) {
        for (side = [-1, 1]) {
            // Hull two spheres to create a low-profile rounded rib bar.
            hull() {
                // First sphere: near the front half of an outer X wall.
                translate([side * (outer_x / 2 - 0.2), -15, rib_z])
                    sphere(r = 0.75);
                
                // Second sphere: rear half, creating a comfortable horizontal grip bar.
                translate([side * (outer_x / 2 - 0.2), 15, rib_z])
                    sphere(r = 0.75);
            }
        }
    }
}

// ============================================================================
// SHELL ASSEMBLY MODULES
// ============================================================================

// Bottom clamshell: floor, side walls, USB-C opening, screw counterbores, tongue lip, PCB standoffs, and grip ribs.
// Explanation: The bottom shell is the lower half of the clamshell. It includes:
// - Outer envelope walls and floor.
// - Interior cavity cutout.
// - USB-C port opening in the left wall.
// - Four recessed screw counterbores on the underside.
// - Perimeter tongue lip for interlocking with the top groove.
// - Four PCB mounting standoffs.
// - Grip ribs for ergonomic handling.
module bottom_shell() {
    union() {
        difference() {
            // Outer walls and floor of the bottom half.
            shell_outer_section(0, split_z);
            
            // Hollow interior cavity, leaving the floor intact.
            cavity_volume(floor_z, split_z + 0.2);
            
            // USB-C port opening.
            usb_port_cutter();
            
            // Screw counterbores on the exterior underside.
            bottom_screw_cutters();
        }
        
        // Perimeter tongue lip that interlocks with the top groove.
        // The tongue extends upward from the split line and helps resist dust ingress.
        perimeter_ring(
            split_z - lip_depth,
            2 * lip_depth,
            lip_outer_x,
            lip_outer_y,
            lip_inner_x,
            lip_inner_y
        );
        
        // PCB mounting standoffs with pilot holes.
        pcb_standoffs();
        
        // Ergonomic finger-grip ribs on the outer X sides.
        grip_ribs();
    }
}

// Top clamshell: roof, display window with recessed shelf, insert bosses, and mating groove.
// Explanation: The top shell is the upper half of the clamshell. It includes:
// - Outer envelope walls and roof.
// - Interior cavity cutout.
// - Display window opening with internal recessed shelf.
// - Perimeter groove lip that interlocks with the bottom tongue.
// - Four M3 heat-set insert bosses for fastening.
module top_shell() {
    union() {
        difference() {
            // Outer walls and roof of the top half.
            shell_outer_section(split_z, overall_z);
            
            // Hollow interior cavity, leaving the roof intact.
            cavity_volume(split_z - 0.1, roof_inner_z + 0.1);
            
            // Perimeter groove lip that mates with the bottom tongue.
            // The groove is recessed to accept the bottom's upward-extending tongue.
            perimeter_ring(
                split_z - 0.05,
                lip_depth + 0.1,
                groove_outer_x,
                groove_outer_y,
                groove_inner_x,
                groove_inner_y
            );
            
            // Display window and recessed shelf cutout.
            display_window_cutout();
        }
        
        // Four M3 heat-set insert bosses at the corners, positioned on the roof underside.
        insert_bosses();
    }
}

// ============================================================================
// ASSEMBLY AND RENDERING MODES
// ============================================================================

// Place the two shells in the requested configuration: print, assembled, or cross-section.
// Explanation: The render_mode variable selects the output layout.
// - "print": Shells are placed flat side-by-side for 3D printing (Z=0 is the build plate).
// - "assembled": Shells are closed together to show the final product.
// - "cross_section": A half-section is shown to inspect internal clearances and mating surfaces.
module assembly_preview() {
    if (render_mode == "print") {
        // Bottom shell on the build plate (outer floor face down).
        bottom_shell();
        
        // Top shell flipped and translated beside the bottom shell for printing.
        // The outer roof of the top shell rests on Z=0 beside the bottom shell.
        translate([outer_x + 18, 0, overall_z])
            rotate([180, 0, 0])
                top_shell();
                
    } else if (render_mode == "assembled") {
        // Both shells closed together in their final assembly orientation.
        bottom_shell();
        top_shell();
        
    } else if (render_mode == "cross_section") {
        // Half-section view: cut along the XZ plane at Y=0, keeping the positive-Y half.
        // This reveals the interior clearances, mating surfaces, and component positioning.
        intersection() {
            union() {
                bottom_shell();
                top_shell();
            }
            
            // Clipping box to keep the positive-Y half of the closed assembly.
            translate([-outer_x / 2 - 5, 0, -1])
                cube([outer_x + 10, outer_y / 2 + 10, overall_z + 2]);
        }
        
    } else {
        echo("ERROR: render_mode must be 'print', 'assembled', or 'cross_section'");
    }
}

// ============================================================================
// RENDER THE ASSEMBLY
// ============================================================================

assembly_preview();
