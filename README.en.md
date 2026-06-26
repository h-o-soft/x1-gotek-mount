# Gotek Mount for SHARP X1 (5.25" FDD Bay)

![Assembly preview](img/preview.png)

A 3D-printable, **parametric** adapter to fit a 3.5"-sized **Gotek floppy emulator**
into the 5.25" (5-inch) FDD bay of the **SHARP X1**.

The Gotek is too small for the 5-inch bay and rattles around. This bracket fills the
gap and holds it in the correct position, **reusing the original drive's side
mounting-screw locations** so it bolts straight into the bay. A two-tier front bezel
covers the gap and exposes the Gotek's front (OLED / buttons / USB) through a
rectangular opening.

Designed in **OpenSCAD** — edit [`src/params.scad`](src/params.scad) to match your
own Gotek / X1 measurements (every dimension lives there).

## Parts

| Part | What it is |
|---|---|
| `mount` | Main body. Slide the Gotek in from the back, fix with M3 screws. |
| `bezel` | Front panel. Snaps onto the body with pins; print it flat so the opening needs no supports. |
| `calibration` | Small coupon to test M3 screw-hole fit before printing the body. |
| `half` | Left-side cut-out, to check screw-hole positions without printing the whole thing. |

Pre-built STLs are in [`dist/`](dist/) (`mount.stl`, `bezel.stl`).

## Build from source

Requires [OpenSCAD](https://openscad.org/). If it isn't on your `PATH`, override it:
`make OPENSCAD=/path/to/openscad`.

```sh
make             # mount (body)        -> build/mount.stl
make bezel       # front panel         -> build/bezel.stl
make calibration # screw-fit coupon
make half        # left-side check piece
```

## Hardware & printing

- **M3 screws** for both bay-mounting and holding the Gotek.
- Print the **body** flat on its base. Print the **bezel** laid flat (opening facing
  up) so the opening prints without supports.

## Notes

Dimensions were measured from a single X1 / Gotek unit. Gotek board revisions and X1
model variants differ, so **check the hole positions against your own hardware** and
adjust `src/params.scad` if needed.

## License

[CC BY 4.0](LICENSE) — free to use, modify and share (including commercially) with
attribution.
