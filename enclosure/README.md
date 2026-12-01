# opalSCSI enclosure

A two-part 3D-printable housing for the opalSCSI board, modelled parametrically
in OpenSCAD.

| file | what it is |
| --- | --- |
| `opalSCSI-case.scad` | the parametric model — edit this |
| `opalSCSI-case-bottom.stl` | lower tray, ready to slice |
| `opalSCSI-case-top.stl` | upper lid, ready to slice |

Outside dimensions: **61.4 × 48.8 mm**, 17.3 mm high over most of the box and
27.0 mm over the DB25 "nose".

## Where the numbers come from

Every dimension in the `.scad` was measured out of `opalSCSI.kicad_pcb` and out
of `../opalSCSI.step`, not estimated. The model works in board-local
coordinates:

* `x` = 0 … 53.75 — left to right, looking at the DB25 face
* `y` = 0 — PCB front edge (DSUB-25); `y` = 42.25 — PCB rear edge (USB, microSD)
* `z` = 0 — PCB **bottom** face; the PCB top face is at `z` = 1.6

Measured values the design depends on:

| feature | value |
| --- | --- |
| board outline | 53.75 × 42.25 × 1.6, R1.5 on the two rear corners |
| mounting holes | M2.5 (2.7 mm drill) at (51.00, 15.00) and (2.85, 29.25) |
| J1 DSUB-25 body | x −1.21 … 53.39, y 0.11 … 12.31, z 1.60 … 16.60 |
| J1 flange plate | 53.1 × 12.5, sitting at y −0.39 … 0.11 — flush with the PCB edge |
| J1 D-shell | protrudes to y = −6.09, 38.6 × 8.3 cross-section |
| J1 lowest point | z = −3.80 (below the PCB) |
| J4 USB micro-B | x 14.40 … 22.38, mouth 1.05 mm past the rear edge, z up to 4.40 |
| J3 microSD | x 36.87 … 52.87, card slot at the rear edge, z up to 3.65 |
| SW1 tact switch | centre (3.42, 36.95), 4.5 × 4.5, top at z = 5.80 |
| D1 status LED | centre (11.70, 41.10), 0603, facing up |
| J2 SWD header | x 16.16 … 18.70, y 28.27 … 38.43 — not fitted by default |

Two things drove the shape of the box:

1. **The DSUB-25 flange is 54.6 mm wide — wider than the 53.75 mm PCB**, and it
   overhangs the left edge by 1.21 mm. The cavity therefore has to be wider
   than the board (it runs x −2.0 … 54.55), and the board is located by its two
   screws rather than by the side walls.
2. **The connector straddles the board plane**, from z −3.80 to +16.60. That
   sets both the 5 mm standoff height under the PCB and the 17.2 mm internal
   ceiling at the connector end. Behind the connector the roof steps down to
   7.5 mm, which is where most of the box's height is saved.

## Openings

* **DB25** — the aperture in the lid's front wall is the real D-shell outline
  taken from the STEP, grown by 0.6 mm. The connector's flange seats flat
  against the inside of that wall, which is also what stops the board sliding
  forward. Two 3.4 mm holes at the standard 47.04 mm jackscrew spacing let a
  cable's thumbscrews through.
* **USB micro-B** and **microSD** — in the rear wall, both with an outward
  flare so a plug overmould (and a fingertip, for the card) can reach in. Both
  cross the parting line, so each is half in the lid and half in the tray.
* **SW1** — a 4 mm hole in the roof, for a fingertip or a pen.
* **D1** — a 3 mm hole in the roof acting as a light pipe.
* Four vent slots in the roof.

## Hardware

* 2 × M2.5 × 16 self-tapping (plastite / PT) screws — they go in from the top,
  through the lid bosses, through the PCB, into the tray bosses, clamping lid,
  board and tray together in one go. Countersunk into the lid.
* Nothing else. The lap joint also has click beads (see below).

## Joining the halves

Both methods are on by default and work together:

* **Click beads** (`use_snaps`) — a half-round bead on the inside of the lid
  skirt drops into a groove in the tray rim, two per long side. Relief slots
  either side of each bead let the skirt flex over it. Effective engagement
  0.30 mm.
* **Screws** (`use_screws`) — the two M2.5 described above.

Set either to `false` if you only want one.

## Printing

Both parts print **open side up, flat on the plate, no supports**:

* `bottom` — tray opening upward, as exported.
* `top` — as exported the lid is the right way up; rotate it 180° about X in
  the slicer so the roof is on the plate. All overhangs are then self-supporting
  (the click beads are half-round and the D-shell aperture is a vertical cut).

Suggested: 0.2 mm layers, 3 perimeters, 20 % infill. PETG or ABS if the box
will sit near anything warm; PLA is fine otherwise. The click beads want a
material with some give — PETG is the better choice if you intend to open and
close it often.

## Tweaking

Everything is a parameter at the top of the `.scad`. The ones you are most
likely to touch:

| parameter | default | note |
| --- | --- | --- |
| `swd_fitted` | `false` | set `true` if J2 is populated; raises the roof to 10.8 mm |
| `swd_hatch` | `false` | cuts an opening in the roof over the SWD header |
| `stepped_lid` | `true` | `false` gives a plain box at the full nose height |
| `vents` | `true` | roof vent slots |
| `use_snaps` / `use_screws` | `true` | joining method |
| `lap_gap` | 0.15 | loosen if the lid is tight on your printer |
| `snap_r` | 0.45 | click bead depth — reduce for an easier open |

Re-export after changing anything:

```
openscad -o opalSCSI-case-bottom.stl -D 'part="bottom"' opalSCSI-case.scad
openscad -o opalSCSI-case-top.stl    -D 'part="top"'    opalSCSI-case.scad
```

## Built-in checks

The model carries two self-checks. Both must render as **nothing** — if either
produces geometry, something is wrong:

```
openscad -o clash.stl -D 'part="clash"' opalSCSI-case.scad   # case vs. components
openscad -o fit.stl   -D 'part="fit"'   opalSCSI-case.scad   # lid vs. tray
```

`fit` will report a few hundred zero-thickness facets at `z = z_split` — that is
just the two halves meeting at the parting plane, not an overlap. Check the
`z` range of what comes out: if it is a single plane, you are fine.

Useful views while editing: `part="assembly"` (with `explode=18`),
`part="section"`, `part="both"`.
