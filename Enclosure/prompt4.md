Role: Act as an expert mechanical engineer and OpenSCAD developer specializing in 3D-printable electronic enclosures (FDM/SLA).
Task: Write a clean, modular, fully parametric OpenSCAD script for a two-piece (top and bottom clamshell) handheld instrument case.
1. Global Parameters (Place at the very top of the script):
• inner_x =em closed together; "cross_section" cuts the assembly in half to inspect internal clearances).
• Comment every transformation (translate, rotate) clearly explaining what feature it positions. Use BOSL2 library where appropriate.

 [140]; // Internal width (mm)
• inner_y = [85];  // Internal length (mm)
• inner_z = [32];  // Total internal height (mm)
• split_ratio = 0.65; // Ratio of bottom shell height to total height
• wall_thickness = 2.8; // Perimeter wall thickness (mm)
• top_bottom_thickness = 2.4; // Floor and roof thickness (mm)
• corner_radius = 8.0; // External XY fillet radius (mm)
• edge_chamfer = 1.2; // Top/bottom Z-edge bevel for ergonomics (mm)
• fit_tolerance = 0.25; // Clearance gap for mating lips and cutouts (mm)
• $fn = 64; // Curve resolution
2. Structural & Ergonomic Features:
• Clamshell Joint: Include an interlocking tongue-and-groove (stepped lip) perimeter joint around the split line so the top and bottom halves align seamlessly and resist dust ingress.
• Fastening: Place 4 internal corner screw bosses sized for [M3 heat-set brass inserts] (OD: 4.6mm, depth: 5mm) in the top shell, paired with recessed counterbored screw holes in the bottom shell. Ensure corner bosses do not collide with the internal PCB footprint.
• Ergonomics: Add subtle finger-grip ribs and a slight waist along the outer walls (X sides) for comfortable one-handed holding.
• Filaments:  Use sunlight resistant materials transparent to RF from 200 to 2000 mHz
3. Internal Mounting & Component Cutouts:
• Display Window: Cut a rectangular bezel opening in the top face centered at [X, Y] with an active viewing area of [110mm x 66mm]. Include an internal recessed shelf (step) on the underside of the top shell to cradle a [5.0-inch TFT display module] flush or slightly recessed from the exterior face.
//• PCB Standoffs: Add internal mounting standoffs on the bottom shell floor at coordinates [[x1,y1], [x2,y2], ...] with a height of [6mm] and pilot holes for [M2.5 self-tapping screws].
• Side Ports: Cut a clean, pill-shaped opening on the [top / bottom / side] wall for a [USB-C port (9.0mm x 3.2mm + tolerance)], centered at Z-height [12mm] from the internal floor.
4. Code Architecture & Output Requirements:
• Use hull() or minkowski() efficiently to achieve smooth rounded corners without slow rendering times.
• Separate the geometry into distinct module bottom_shell(), module top_shell(), and module assembly_preview().
• Include a render_mode variable at the top ("print" lays both halves flat side-by-side on the Z=0 build plate; "assembled" shows them closed together; "cross_section" cuts the assembly in half to inspect internal clearances).
• Comment every transformation (translate, rotate) clearly explaining what feature it positions. Use BOSL2 library where appropriate.

