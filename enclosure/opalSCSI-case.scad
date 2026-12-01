// =====================================================================
//  opalSCSI - two-part printable enclosure
// =====================================================================
//  All dimensions in mm.
//
//  COORDINATE SYSTEM (board-local)
//    x = 0 .. 53.75   left .. right  (as seen from the DB25 side)
//    y = 0            PCB front edge  (DB25 / DSUB-25 connector)
//    y = 42.25        PCB rear edge   (USB micro-B + microSD + LED)
//    z = 0            PCB bottom face  (PCB top face = z = 1.6)
//
//  Every number below was measured from opalSCSI.kicad_pcb and from the
//  STEP export of the board (see enclosure/README.md for how).
//
//  Set `part` to choose what to render / export:
//      "bottom"   - lower tray (holds the PCB)
//      "top"      - upper lid
//      "both"     - both halves side by side, ready to slice
//      "assembly" - closed case + mock PCB/connectors, for checking fit
//      "section"  - assembly cut in half lengthwise, for checking fit
// =====================================================================

part = "both";          // [bottom, top, both, assembly, section]

$fa = 2;
$fs = 0.4;

// ---------------------------------------------------------------- PCB
board_w   = 53.75;      // x
board_d   = 42.25;      // y
board_t   = 1.60;
board_r   = 1.50;       // corner radius, rear corners only

// M2.5 mounting holes (2.7 mm drill), board-local
mount_holes = [[51.000, 15.000],    // H1
               [ 2.850, 29.250]];   // H2

// Extra (non-screwed) support posts under the PCB
support_posts = [[28.5, 22.0], [28.5, 40.0]];

// ------------------------------------------------- measured components
// DSUB-25, housed, right-angle (J1).  z values are board-local.
dsub_body   = [[-1.21, 0.11, 1.60], [53.39, 12.31, 16.60]]; // behind flange
dsub_flange = [[ 0.29,-0.39, 1.60], [53.39,  0.11, 14.10]]; // 53.1 x 12.5 plate
dsub_tails_z = -3.80;                                        // lowest point of J1
// Protruding D-shell cross-section, board-local (x, z); taken from the STEP.
dsub_shell = [[ 7.55,10.83], [ 8.61, 4.54], [ 9.59, 3.70], [44.09, 3.70],
              [45.07, 4.54], [46.13,10.83], [45.14,12.00], [ 8.54,12.00]];
dsub_shell_front_y = -6.09;   // tip of the shell, in front of the PCB edge
// Standard DB25 jackscrew centres (47.04 mm apart), board-local x
dsub_screw_x = [3.29, 50.39];

// USB micro-B (J4) envelope
usb_box  = [[14.40, 37.88, 0.95], [22.38, 43.30, 4.40]];
// microSD socket (J3) envelope; card enters at the rear edge
sd_box   = [[36.87, 26.90, 1.05], [52.87, 42.15, 3.65]];
// Tact switch (SW1) - actuator points up
sw_pos   = [3.42, 36.95];
sw_top_z = 5.80;
// Status LED (D1), 0603, points up
led_pos  = [11.70, 41.10];
// SWD header (J2), 1x05 2.54 mm vertical - normally not fitted
swd_box  = [[16.155, 28.27], [18.695, 38.43]];

// ------------------------------------------------------- shell options
wall        = 2.6;      // side walls
floor_t     = 2.4;
roof_t      = 2.4;
stand_h     = 5.0;      // PCB bottom above the inner floor (clears J1 at -3.8)
side_gap    = 0.8;      // cavity clearance around the PCB / J1 body
corner_r    = 3.0;      // outside vertical corner radius

stepped_lid = true;     // true: low roof behind the connector, tall "nose"
main_clear  = 7.5;      // inner roof height above PCB bottom, main area
nose_clear  = 17.2;     // inner roof height above PCB bottom, connector area
y_step      = 12.9;     // where the roof steps up (just behind the DSUB body)
swd_fitted  = false;    // true: raise main_clear to clear a fitted SWD header

// Split plane.  It has to sit far enough below the DSUB shell aperture
// (which starts at z = 3.1) that the lid's front wall keeps a solid ledge
// under it, and just above the PCB top face (1.6) so the PCB drops into
// the tray.
z_split     = 1.9;

// Lap joint between the halves
lap_h       = 5.0;      // how far the lid skirt reaches down
lap_t       = 1.1;      // thickness of skirt / tray rim
lap_gap     = 0.15;     // sliding clearance

// Joining features - use either, or both
use_snaps   = true;     // click ribs in the lap joint
use_screws  = true;     // M2.5 through lid + PCB into the tray bosses

// Click rib: a half-round bead on the lid skirt dropping into a groove in
// the tray rim.  Relief slots beside each bead let the skirt flex over it.
snap_y      = [16.0, 32.0];   // positions along y, mirrored on both walls
snap_len    = 12.0;           // length of each bead
snap_r      = 0.45;           // bead radius = engagement depth
snap_slot_w = 1.2;            // relief slot beside each bead

// Screw bosses
screw_d       = 2.5;    // M2.5
screw_free_d  = 2.8;    // clearance hole in the lid boss
screw_pilot_d = 2.1;    // self-tapping pilot in the tray boss
screw_head_d  = 5.0;    // counterbore for the head
screw_head_h  = 1.8;
boss_lid_d    = 4.6;
boss_tray_d   = 6.0;

// Openings
sw_hole_d     = 4.0;    // finger/pen access to SW1
led_hole_d    = 3.0;    // light pipe over D1
swd_hatch     = false;  // rectangular opening over the SWD header
vents         = true;   // vent slots in the roof
open_gap      = 0.6;    // clearance added around connector apertures

explode       = 0;      // assembly view: lift the lid by this much

// =====================================================================
//  derived geometry
// =====================================================================
main_in_top = swd_fitted ? max(main_clear, 10.8) : main_clear;
nose_in_top = stepped_lid ? nose_clear : max(nose_clear, main_in_top);
roof_in     = stepped_lid ? [nose_in_top, main_in_top]
                          : [nose_in_top, nose_in_top];

// cavity (inner) extents
cav_x0 = min(0, dsub_body[0][0]) - side_gap;        // -2.01
cav_x1 = max(board_w, dsub_body[1][0]) + side_gap;  // 54.55
cav_y0 = dsub_flange[0][1];                         // -0.39, flange seats here
cav_y1 = max(board_d, usb_box[1][1]) + 0.3;         // 43.60

out_x0 = cav_x0 - wall;  out_x1 = cav_x1 + wall;
out_y0 = cav_y0 - wall;  out_y1 = cav_y1 + wall;

floor_top = -stand_h;
floor_bot = floor_top - floor_t;

// =====================================================================
//  2D footprints
// =====================================================================
module rrect(x0, y0, x1, y1, r) {
    if (r > 0)
        offset(r = r) offset(delta = -r)
            square([x1 - x0, y1 - y0]);
    else
        square([x1 - x0, y1 - y0]);
}

module foot_outer(shrink = 0) {
    translate([out_x0, out_y0])
        offset(delta = -shrink)
            rrect(out_x0, out_y0, out_x1, out_y1, corner_r);
}

module foot_inner() { foot_outer(wall); }

// y-band helper: keep only the part of a 2D shape inside [ya, yb]
module band(ya, yb) {
    intersection() {
        children();
        translate([out_x0 - 10, ya]) square([out_x1 - out_x0 + 20, yb - ya]);
    }
}

// Extrude a 2D shape between two z heights
module zext(za, zb) { translate([0, 0, za]) linear_extrude(zb - za) children(); }

// Cut through a wall along y: 2D profile is (x, z)
module cut_y(y0, depth) {
    translate([0, y0 + depth, 0]) rotate([90, 0, 0]) linear_extrude(depth) children();
}

// =====================================================================
//  shell body (before splitting)
// =====================================================================
ystep = stepped_lid ? y_step : out_y1 + 1;

module shell_outer() {
    // connector end (tall nose)
    zext(floor_bot, nose_in_top + roof_t) band(out_y0 - 1, ystep) foot_outer();
    // rest of the box
    if (stepped_lid)
        zext(floor_bot, main_in_top + roof_t) band(ystep, out_y1 + 1) foot_outer();
}

module shell_cavity() {
    zext(floor_top, nose_in_top) band(out_y0 - 1, ystep) foot_inner();
    if (stepped_lid)
        zext(floor_top, main_in_top) band(ystep, out_y1 + 1) foot_inner();
}

// ---------------------------------------------------------- apertures
module ap_dsub() {
    // D-shell aperture in the front wall, from the measured STEP outline
    cut_y(out_y0 - 1, (cav_y0 - out_y0) + 2)
        offset(r = open_gap) polygon(dsub_shell);
}

module ap_dsub_screws() {
    for (x = dsub_screw_x)
        translate([x, out_y0 - 1, (dsub_shell[2][1] + dsub_shell[7][1]) / 2])
            rotate([-90, 0, 0]) cylinder(d = 3.4, h = (cav_y0 - out_y0) + 2);
}

// Rectangular aperture in the rear wall, given x and z extents.
module ap_rear(x0, x1, z0, z1, flare_x = 1.0, flare_z = 1.0, r = 0.8) {
    cx = (x0 + x1) / 2;  cz = (z0 + z1) / 2;
    w  = x1 - x0;        h  = z1 - z0;
    cut_y(cav_y1 - 0.5, (out_y1 - cav_y1) + 1.5)
        translate([cx, cz]) offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
    // outward flare, so a plug overmould / a fingertip can reach the part
    cut_y(out_y1 - 1.2, 2.2)
        translate([cx, cz]) offset(r = r)
            square([w + 2 * flare_x - 2 * r, h + 2 * flare_z - 2 * r], center = true);
}

module ap_usb() {
    // micro-B shell is 14.40..22.38 in x, up to z = 4.40
    ap_rear(usb_box[0][0] - open_gap - 0.5, usb_box[1][0] + open_gap + 0.5,
            board_t - 0.4, usb_box[1][2] + open_gap, 1.2, 1.0);
}

module ap_sd() {
    // the card itself is 11 x 1 mm; leave room for the socket lips
    cx = (sd_box[0][0] + sd_box[1][0]) / 2;
    ap_rear(cx - 6.75, cx + 6.75, board_t - 0.3, sd_box[1][2] + open_gap,
            2.5, 1.2, 0.6);
}

module ap_roof() {
    rt = main_in_top + roof_t;
    // SW1 access
    translate([sw_pos[0], sw_pos[1], sw_top_z - 1])
        cylinder(d = sw_hole_d, h = rt);
    // D1 light pipe
    translate([led_pos[0], led_pos[1], board_t])
        cylinder(d = led_hole_d, h = rt);
    // SWD header hatch
    if (swd_hatch)
        translate([(swd_box[0][0] + swd_box[1][0]) / 2,
                   (swd_box[0][1] + swd_box[1][1]) / 2, main_in_top - 1])
            linear_extrude(roof_t + 2)
                offset(r = 1) square([swd_box[1][0] - swd_box[0][0] + 3.0,
                                      swd_box[1][1] - swd_box[0][1] + 3.0], center = true);
    // vent slots
    if (vents)
        for (yv = [16, 19, 22, 25])
            translate([14, yv, main_in_top - 1])
                linear_extrude(roof_t + 2)
                    offset(r = 1.1) square([22.0, 0.1]);
}

module apertures() {
    ap_dsub();
    ap_dsub_screws();
    ap_usb();
    ap_sd();
    ap_roof();
}

module shell() {
    difference() {
        shell_outer();
        shell_cavity();
        apertures();
    }
}

// =====================================================================
//  joining features
// =====================================================================
z_bead = z_split - lap_h / 2;          // height of the click bead
x_skirt_in = [out_x0 + lap_t, out_x1 - lap_t];              // skirt inner faces
x_rim_out  = [out_x0 + lap_t + lap_gap, out_x1 - lap_t - lap_gap]; // tray rim

// Bead on the lid skirt (grow = 0) / groove in the tray rim (grow = 0.1).
module snap_beads(grow = 0) {
    for (ys = snap_y, s = [0, 1]) {
        xf = (grow > 0 ? x_rim_out[s] : x_skirt_in[s]);
        dir = (s == 1) ? -1 : 1;        // into the cavity
        translate([xf, ys - snap_len / 2, z_bead])
            rotate([-90, 0, 0])
                cylinder(r = snap_r + grow, h = snap_len);
    }
}

// Vertical relief slots either side of each bead, so the skirt can flex.
module snap_slots() {
    for (ys = snap_y, s = [0, 1], d = [-1, 1]) {
        xw = (s == 1) ? out_x1 - lap_t - 0.5 : out_x0 - 0.5;
        translate([xw, ys + d * (snap_len / 2 + snap_slot_w / 2) - snap_slot_w / 2,
                   z_split - lap_h - 0.5])
            cube([lap_t + 1.0, snap_slot_w, lap_h + 0.5]);
    }
}

// The lid skirt: a thin downward extension of the outer wall.
module skirt() {
    difference() {
        zext(z_split - lap_h, z_split) foot_outer();
        zext(z_split - lap_h - 1, z_split + 1) foot_outer(lap_t);
    }
}

// =====================================================================
//  bosses
// =====================================================================
module tray_bosses() {
    for (p = mount_holes)
        translate([p[0], p[1], floor_top])
            difference() {
                cylinder(d = boss_tray_d, h = stand_h);
                translate([0, 0, -0.1]) cylinder(d = screw_pilot_d, h = stand_h + 0.2);
            }
    for (p = support_posts)
        translate([p[0], p[1], floor_top]) cylinder(d = 5.0, h = stand_h);
}

module lid_bosses() {
    for (p = mount_holes) {
        top = (p[1] < ystep) ? nose_in_top : main_in_top;
        translate([p[0], p[1], board_t]) cylinder(d = boss_lid_d, h = top - board_t);
    }
}

module lid_boss_holes() {
    for (p = mount_holes) {
        top = (p[1] < ystep) ? nose_in_top : main_in_top;
        translate([p[0], p[1], board_t - 0.1])
            cylinder(d = screw_free_d, h = top - board_t + roof_t + 0.2);
        translate([p[0], p[1], top + roof_t - screw_head_h])
            cylinder(d1 = screw_free_d, d2 = screw_head_d, h = screw_head_h + 0.01);
    }
}

// =====================================================================
//  the two parts
// =====================================================================
module bottom() {
    difference() {
        union() {
            intersection() {
                shell();
                zext(floor_bot - 1, z_split) foot_outer(-1);
            }
            tray_bosses();
        }
        // make room for the lid skirt
        difference() {
            zext(z_split - lap_h, z_split + 1) foot_outer();
            zext(z_split - lap_h - 1, z_split + 1) foot_outer(lap_t + lap_gap);
        }
        if (use_snaps) snap_beads(0.1);     // groove for the lid's click bead
        if (!use_screws)
            for (p = mount_holes)
                translate([p[0], p[1], floor_top - 1])
                    cylinder(d = screw_pilot_d, h = stand_h + 2);
    }
}

module top() {
    difference() {
        union() {
            intersection() {
                shell();
                zext(z_split, nose_in_top + roof_t + 1) foot_outer(-1);
            }
            intersection() {
                union() { skirt(); if (use_snaps) snap_beads(0); }
                difference() { shell_outer(); apertures(); }
            }
            if (use_screws) intersection() {
                lid_bosses();
                zext(z_split, nose_in_top + roof_t + 1) foot_outer(-1);
            }
        }
        if (use_screws) lid_boss_holes();
        if (use_snaps)  snap_slots();
    }
}

// =====================================================================
//  mock PCB + connectors, for the fit check only
// =====================================================================
module mock_board() {
    color("green") zext(0, board_t)
        translate([board_r, 0])
            offset(r = board_r) offset(delta = -board_r)
                translate([-board_r, 0]) square([board_w, board_d]);
}

module mock_parts() {
    color("silver") {
        // DSUB body + flange
        translate(dsub_body[0])
            cube([dsub_body[1][0] - dsub_body[0][0],
                  dsub_body[1][1] - dsub_body[0][1],
                  dsub_body[1][2] - dsub_body[0][2]]);
        translate(dsub_flange[0])
            cube([dsub_flange[1][0] - dsub_flange[0][0], 0.6,
                  dsub_flange[1][2] - dsub_flange[0][2]]);
        // protruding D-shell
        cut_y(dsub_shell_front_y, dsub_flange[0][1] - dsub_shell_front_y)
            polygon(dsub_shell);
    }
    color("dimgray") {
        translate(usb_box[0]) cube([usb_box[1][0] - usb_box[0][0],
                                    usb_box[1][1] - usb_box[0][1],
                                    usb_box[1][2] - usb_box[0][2]]);
        translate(sd_box[0])  cube([sd_box[1][0] - sd_box[0][0],
                                    sd_box[1][1] - sd_box[0][1],
                                    sd_box[1][2] - sd_box[0][2]]);
    }
    color("black") translate([sw_pos[0] - 2.25, sw_pos[1] - 3.75, board_t])
        cube([4.5, 7.5, sw_top_z - board_t]);
    color("red") translate([led_pos[0], led_pos[1], board_t]) cylinder(d = 1.6, h = 1.1);
}

// =====================================================================
//  render
// =====================================================================
if (part == "bottom") bottom();
else if (part == "top") top();
else if (part == "both") {
    bottom();
    translate([0, out_y1 - out_y0 + 6, 0]) top();
}
else if (part == "assembly") {
    color("gainsboro", 0.55) bottom();
    color("lightsteelblue", 0.55) translate([0, 0, explode]) top();
    mock_board();
    mock_parts();
}
else if (part == "clash") {
    // Build check: must render as nothing. Any solid here is the case
    // fouling a component. Export to STL and look at the facet count.
    // The parts are nudged 0.1 mm off the front wall, because the DSUB
    // flange seats flat against it and would otherwise show up as a
    // zero-thickness coplanar "clash".
    intersection() {
        union() { bottom(); top(); }
        translate([0, 0.1, 0]) mock_parts();
    }
}
else if (part == "fit") {
    // Build check: must render as nothing. Any solid here means the two
    // halves overlap and will not close.
    intersection() { bottom(); top(); }
}
else if (part == "section") {
    intersection() {
        union() {
            color("gainsboro") bottom();
            color("lightsteelblue") top();
            mock_board();
            mock_parts();
        }
        translate([out_x0 - 1, out_y0 - 1, floor_bot - 1])
            cube([board_w / 2 + 2, out_y1 - out_y0 + 2, 60]);
    }
}
