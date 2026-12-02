STUD-BRICK STALL GUIDE (Blender 5.2, Python, this project's tools)

SOURCES AND LABELS
[bpy] [curves] [house] = lihfolk_bpy.py / lihfolk_curves.py / lihfolk_house.py in C:/Users/Bruh/.claude/plugins/cache/lihfolk/lihfolk/2.5.0/skills/roblox-blender-modeling/scripts
[SKILL] = SKILL.md there. [QR] = references/quality-research.md; its own labels are kept: Docs (Roblox docs), Measured (its Blender 5.2.0 tests), Rule of thumb, Proposed, Derived, Unverified.
[kit] [build] [d1] [d2] = shovel_kit.py / build_shovels.py / shovel_designs.py / shovel_designs2.py in D:/roblox obs/dig-for-animals/tools/blender
[vault] = D:/roblox obs/roblox/Memory/Reference/LihFolk library lessons.md (facts its author verified by running, dated 2026-11-25 to 11-30).
[me] = Measured in this run: headless Blender 5.2.2 LTS, Python 3.13.13, `-b --factory-startup`; scripts and outputs listed in section 6.
D:/roblox obs/dig-for-animals/art/art-lab/LEARNINGS.md holds no lessons yet ("No exercises yet: the training gauntlet starts in Phase 5").
Nothing here was checked in Roblox Studio by me.

0. SETUP FACTS
- Load: `sys.path[:0] = [r"D:\roblox obs\dig-for-animals\tools\blender", r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"]`, then `import lihfolk_bpy as lf, lihfolk_curves as lc, lihfolk_house as lh, shovel_kit as K` [build, SKILL].
- Headless: `blender -b --factory-startup --python script.py -- args` [SKILL]. Output paths must be absolute: a relative one wrote to C:\out [vault].
- Factory scene: engine BLENDER_EEVEE, view transform AgX, units METRIC until `lf.setup_scene()`; Cycles device CPU, 4096 samples; bake margin 16 px, margin type ADJACENT_FACES [me]. QR says the bake margin type default is EXTEND; my factory scene disagrees.
- Axes: 1 unit = 1 stud, +Z up, front = -Y [house, kit].
- Never run a script that calls `bpy.ops.wm.read_factory_settings(use_empty=True)` through the Blender MCP in the open scene [vault]. `build_shovels.main()` calls it.

1. API CHEAT SHEET (signatures copied from the files; cross-checked with inspect.signature [me])

1A. lihfolk_bpy (lf)
`BUDGETS` = tiny (150, 300), small (600, 1500), medium (2000, 4000), rock (400, 1000), tree (2000, 5000), weapon (2500, 4000), module (800, 2000), building (6000, 10000), creature (5000, 10742), hero (10000, 20000) as (target, ceiling). `HARD_TRIS = 20000`.

`def setup_scene():` returns the scene. Sets unit system "NONE", scale_length 1.0. Nothing else.

`def cleanup(ob, merge_dist=1e-4):` returns None. Merges doubles over all vertices, dissolves degenerate geometry, deletes loose vertices and wire edges, recalculates normals. Trap: it welds separate shells that share vertex positions (see gate trap 1).

`def apply_transforms(ob):` applies rotation and scale, not location.

`def finish(ob, style="soft", bevel_width=0.08, segments=1, smooth_angle=30):` returns ob.
- Runs apply_transforms and cleanup first.
- "soft": adds modifier LF_Bevel (width, segments, limit ANGLE = smooth_angle, harden_normals, clamp overlap) and LF_WeightedNormal (keep_sharp, weight 50), then shade_smooth. Modifiers stay unapplied.
- "faceted": shade_flat, no modifiers. Any other string: `shade_auto_smooth` (adds a "Smooth by Angle" modifier).
- Traps: smooth_angle is the bevel's angle limit, so the bevel is all-or-nothing per object. Calling it twice stacks modifiers.

`def set_origin(ob, where="bottom", at=None):` returns ob. where = bottom | back (max-Y face centre) | corner (min corner) | center | point (world point `at`). Trap: it then sets `ob.location = (0, 0, 0)` unless "corner", so the object moves to the world origin [bpy; vault: a model exported after set_origin("bottom") no longer sits at its spec coordinates]. `set_origin(m, "point", at=(0, 0, 0))` leaves it in place.

`def qa_mesh(ob, tri_budget=HARD_TRIS, tex_px=1024):` returns a dict from the evaluated mesh: name, scale_applied, rotation_applied, tris, ngons, non_manifold_edges, boundary_edges, inconsistent_normal_edges, loose_verts, loose_edges, degenerate_faces, signed_volume, uv_layers, (uv_out_of_0_1, uv_coverage, texel_px_per_stud only when a UV map exists), materials, dimensions, within_budget. Trap: texel density assumes tex_px; gate() cannot pass it, so its figure assumes 1024.

`def symmetry_error(ob, axis="X", centre=None):` returns worst mirror distance / largest bbox size.
`def alignment_report(parts, parent, axes="X", mode="bbox", target=None):` returns [{"name", "offset", "max"}]; parts are separate objects, so use it before joining.
`def seated(feature, surface, name=None):` returns {"name", "gap", "penetration", "gap_frac", "seated"}; penetration never fails.
`def self_intersections(ob, max_examples=5):` returns {"self", "cross_shell", "examples"}.
`def planar_cap_check(ob, angle_deg=1.0):` returns {"regions", "overlap_pairs", "examples"}; skips regions over 3000 faces.
`def shading_artifacts(ob):` returns {"degenerate", "flipped"}.

`def gate(ob, cls="small", foliage_card=False, symmetric=None, align=None, seats=None, surface_checks=True, sym_tol=0.01, align_tol=0.02, seat_tol=0.01):` returns `(not fails), fails, r` where r is the qa_mesh dict plus self_intersections, cross_shell_overlaps, cap_overlaps, flipped_faces, budget_note (and symmetry_error, alignment, seats when asked).

What A1 to A18 mean (A1-A14 from QR section 5.1, A15-A18 from SKILL and bpy):
- A1 triangles: fails above 20,000 (Docs) or above the class ceiling (Proposed). Above target only sets budget_note.
- A2 watertight: boundary or non-manifold edges (skipped with foliage_card=True).
- A3 normals: inconsistent-normal edges, or signed volume < 0.
- A4 n-gons: any face with more than 4 vertices after modifiers.
- A5 loose or degenerate: loose vertices, wire edges, faces under 1e-8 area.
- A6 transforms: scale not 1 or rotation not 0.
- A7 size: largest dimension over 2048 studs (Rule of thumb in QR). The class-size part is not coded.
- A8 UV: more than one UV map, or any UV outside 0-1. Overlaps are not checked.
- A9 texel density (51.2 px/stud +-25%, Derived/Proposed): not in gate().
- A10 materials: more than one.
- A11 texture sizes, A12 pivot, A13 export settings, A14 naming (unique, no ".001", no accidental `_Att`/`_OuterCage`/`_InnerCage`): not in gate().
- A15 symmetry: only with symmetric="X"...; error above 1% of size.
- A16 centring and seating: only with align= / seats=; off-centre above 2% or gap above 1% of size.
- A17 face pairs crossing inside one connected shell. Overlaps between shells only count as cross_shell_overlaps.
- A18 overlapping coplanar cap triangles or flipped faces.

Gate traps:
1. Boxes that share vertex positions (stacked on the same footprint, side by side, zero-gap running bond) are welded by finish() and fail "A2 not watertight (non-manifold 8)" soft, 4 faceted [me]. A 0.04-0.06 gap or a 0.02 overlap passes [me].
2. An unknown class name is silently treated as 20,000/20,000: `lf.gate(ob, "stall")` passed with budget_note "ok" [me].
3. The module docstring says `lf.gate(ob, cls) -> (passed, report)`; it returns three values [bpy, me].
4. An inside-out outline shell fails "A3 flipped/inconsistent normals" [me]; build_shovels skips the gate for it [build].
5. The per-object gate cannot see floating parts [house]. symmetric="X" fails any module with one-sided props.

`def end_raster(ob, axis, value, res=0.05, tol=1e-3):` returns a set of grid cells.
`def tile_check(ob, axis, period, other=None, other_axis=None, mode="equal", res=0.05, tol=1e-3, min_match=0.97):` returns {"axis", "period", "with", "other_axis", "mode", "a_cells", "b_cells", "iou", "cover", "inside", "ok"}.
`def grid_check(ob, footprint, step=2.0, tol=1e-3):` returns {"footprint", "step", "on_grid", "inside", "touches_floor", "bbox", "ok"}. All three assume the origin is the grid corner at world 0, which conflicts with a bottom-centre origin.

`def render_review(ob, out_dir, size=512, features=None, color=None):` returns {"front", "three_quarter", "top", "silhouette": path} plus "close_<name>_studio" / "close_<name>_flat" per feature.
- Files: `<ob.name>_front.png`, `_three_quarter.png`, `_top.png`, `_silhouette.png`, `<ob.name>_close_<name>_studio.png` / `_flat.png`. Same names are overwritten [vault].
- Workbench, square `size`, lens 50 at 3.2 x bbox radius. View directions: front (0, -1, 0.15), three-quarter (0.8, -1, 0.6), top (0.001, -0.001, 1). Studio light, cavity, object outline. Silhouette = flat black on a white world.
- Traps: one object only (other MESH/CURVE objects are hidden for the shot). color=None picks "VERTEX" if the mesh has any colour attribute, else "MATERIAL" (viewport colour, not textures); `color="TEXTURE"` ran and showed the baked map [me]. It does not set the view transform (factory is AgX). Afterwards it forces shading to STUDIO / MATERIAL whatever it was.

`def export_glb(ob, path):` returns path. One object. Flags: `export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_normals=True, export_vertex_color="ACTIVE", export_draco_mesh_compression_enable=False`. Trap: with a colour attribute on the mesh it writes COLOR_0, and COLOR_1 as well when no attribute is active [me].
`def export_fbx(ob, path):` returns path. Flags: `use_selection=True, apply_scale_options="FBX_SCALE_UNITS", axis_forward="Z", axis_up="Y", add_leaf_bones=False, bake_anim=False, path_mode="COPY", embed_textures=True, use_mesh_modifiers=True`. Does not create the folder. FBX forward axis is an open question [QR section 7]; GLB is preferred [QR, SKILL].

1B. lihfolk_curves (lc)
Builders (each returns a new object linked to the scene collection, with one "UVMap" in 0-1, no n-gons):
- `def sweep(name, path, profile=None, radius=1.0, twist=0.0, closed=False, up=(0, 0, 1), stations=None, segments=None, max_turn_deg=10.0, max_len=None, features=(), caps=True, cls="small", auto_fit=True, color=None, report=None, radius_tol=0.08, twist_tol=12.0):` ropes, poles, bunting lines. radius 0 at an end = pointed tip. report gets tris_estimate, stations, profile, length.
- `def lathe(name, profile_rz, steps=16, cls="small", auto_fit=True, color=None, report=None, max_turn_deg=None):` barrels, pots, bottles; profile is (radius, height) bottom to top.
- `def extrude_outline(name, outline, depth, bevel=0.1, bevel_segs=1, cls="small", color=None, report=None):` signs, brackets, scalloped valances. Outline in XY, slab centred on Z. Raises ValueError if the outline crosses itself; the bevel is clamped (report["bevel_used"]).
- Traps: all raise `BudgetError` when the estimate passes the class ceiling, and the default cls="small" is 1,500. Their UVs overlap (caps over sides, front over back), so re-unwrap before a unique bake.
Outline helpers:
- `def mirror_outline(half, axis_x=0.0):` right half listed top point to bottom point on the mirror line; returns the closed outline.
- `def round_corners(points, radius, mode="arc", segs=None, max_step_deg=15, closed=False):`, `def rounded_rect(w, h, r, segs=2):`, `def circle(n=8, r=1.0, phase=0.0):`, `def ellipse(n, rx, ry):`, `def lens(width, thickness, n_side=2):`
- `def is_simple_polygon(pts):`, `def max_inset(pts):`, `def ear_clip(pts):` (index triples, concave safe).
Curves: `def catmull_rom(points, alpha=0.5, samples=16, closed=False):`, `def bspline(points, samples=16, closed=False):`, `def resample(pts, count=None, spacing=None, closed=False):`, `def bezier_path(segments, samples=24):`, `def bezier_eval(ctrl, t):`, `def bezier_deriv(ctrl, t, order=1):`, `def bezier_split(ctrl, t=0.5):`, `def bezier_bbox(ctrl):`, `def arc_handle(radius, angle_rad):`, `def helix(radius, pitch, turns, samples_per_turn=48, radius_end=None):`, `def cumulative_lengths(pts, closed=False):`, `def point_at(pts, L, d, closed=False):`, `def fairness(points, closed=False, samples=400, kink_deg=20.0, jump_frac=0.25, step_ratio=0.75):`, `def fairness_score(report, expected_inflections=0):`, `def rmf_frames(points, tangents, up=(0, 0, 1), closed=False):`
Budget: `def estimate_sweep_tris(n_stations, n_profile, closed=False, cap_start=True, cap_end=True, pole_start=False, pole_end=False):`, `def adaptive_stations(path, closed=False, max_turn_deg=10.0, max_len=None, radius=None, twist=None, radius_tol=0.08, twist_tol=12.0, features=(), dense=600, profile=None, profile_tol=0.08):`, `def step_features(s_list, eps=0.004):`
Objects and colour:
- `def join(name, objs):` returns one object. It deletes its inputs, keeps only the first material, and reads base meshes (unapplied modifiers are lost).
- `def deform(ob, fn):` returns ob.
- `def paint(ob, fn, per="face", name="Col"):` returns the attribute (BYTE_COLOR, CORNER, set active). fn(info) returns rgb 0-1 or "#RRGGBB".
- `def vertex_color_material(ob, name="LF_VertexColor", attr="Col"):` returns the material (backface culling on). Trap: an existing material of that name is reused as is, so `attr` only counts the first time.
- `def set_color(ob, rgb, name=None):` sets only the viewport colour. `def hex_rgb(h):` returns sRGB floats.
- `def curve_object(name, path, bevel_depth=0.1, bevel_resolution=1, resolution_u=6, poly=True):`, `def measure_curve_tris(ob):`

1C. lihfolk_house (lh)
Colours are (r, g, b) tuples 0-1 or functions f(face_centre, face_normal, vertex_co); no hex strings (use `lh.hx_rgb`).
`def mix(a, b, t):`, `def jitter(rng, c, a=0.04):`, `def by_normal(up, side, down=None, up_min=0.25, down_max=-0.3):` (returns a colour function).

class MeshBuilder: one closed shell per primitive, corner colours in "Col".
- `def __init__(self, name, rng=None):` rng defaults to random.Random(0). `self.parts` maps tag to a list of (lo, hi) bboxes.
- `def add(self, verts, faces, colfn, tag=None, fix=True):`, `def add_bm(self, tbm, M, colfn, tag=None):` (frees tbm).
- `def box(self, lo, hi, col, tag=None):` 12 tris.
- `def obox(self, centre, size, M3, col, tag=None):` M3 is a 3x3 rotation.
- `def cyl(self, p0, p1, r, n, side, cap_in=None, cap_out=None, phase=None, tag=None, r1=None):` closed, fan caps, 4n tris. Trap: phase=None draws a random phase, so studs come out randomly turned; pass phase=0.0.
- `def cone(self, base, tip, r, n, col, tag=None):` always random phase.
- `def prism(self, a0, a1, b0, b1, apex0, apex1, col, tag=None):`
- `def ico(self, centre, scale, col, subdiv=1, tag=None):` 20 tris at subdiv 1, 80 at 2 [me].
- `def outline_xz(self, outline, y0, y1, bevel, col, tag=None):` (x, z) outline extruded along Y through lc.extrude_outline.
- `def to_object(self, collection=None):` returns the object (no UVs, no material) and frees the builder.
`def collection(name):` returns a new collection linked to the scene.

Frame: `class Gable:` `def __init__(self, hx, eave_z, pitch_deg):`, `def under(self, x):`, property `ridge_z`, `def half_width_at(self, z_top, tuck=0.15):`
`class Face:` `def __init__(self, key, plane):` key "-Y" front, "+Y" back, "+X", "-X"; `def p(self, u, z, d=0.0):`, `def box(self, b, lo, hi, col, tag=None):` with (u, z, d) corners, `def facing(self, n, thresh=0.5):`
`def house_faces(hx, hy, half_t):` returns the four Faces.

Walls:
- `def log_walls(b, hx, hy, *, radius=0.62, spacing=1.12, courses=11, overhang=1.05, pitch_deg=50.0, colours, end_in, end_out, sides=10, sill_radius=None, openings=None, min_gable=1.0, faces=None):` returns (gable, faces).
- `def snap_openings(openings, z0, course_h):`
- `def coursed_walls(b, hx, hy, *, thickness=1.2, z0=0.0, eave_z=10.0, course_h=1.25, block_len=(2.2, 3.6), gap=0.08, colours, mortar, quoin=None, quoin_len=(1.9, 1.3), proud=0.06, gable=None, openings=None, lintel_ext=0.55, min_gable=0.8, core_inset=0.12):` returns (faces, openings_snapped, course_h_used). Always four walls; openings {face_key: [(u0, u1, z0, z1)]}.
  As a stud-brick counter [me]: hx 4.5, hy 2.5, thickness 1.0, eave_z 3.6, course_h 1.2, block_len (2.0, 2.0), gap 0.06, quoin_len (2.0, 1.0), proud 0.0, a full-height opening in "+Y", studs added on every block in `b.parts["block"]` whose top is eave_z - gap/2: 41 blocks, 22 studs, 1,376 raw / 3,872 finished tris, gate "building" passed, 0 of 78 shells floating. Traps seen: block lengths came out 1.06, 1.5 and 2.0, and the dark core top stands 0.03 above the top course and shows as a black band on an open wall.
Roof and the rest:
- `def gable_roof(b, gable, half_length, *, thickness=0.9, overhang_x=1.9, overhang_y=1.65, colour, underside=None, style="slab", rows=None, ridge=None, snow=None, bevel=0.1):` returns {"under", "top", "xe", "ye"} (+ snow keys). style "rows" takes `rows=dict(width=1.3, thick=0.22, tilt=4, colours=[...])`. Trap: rows run along the ridge and take a random colour each, so it cannot make stripes that alternate down the slope; there is no single-slope roof.
- `def icicle_row(b, p0, p1, count, *, colour, lengths=(0.7, 1.0, 1.3, 1.7, 2.1), scale=(0.8, 1.15), radius=(0.2, 0.28), embed=0.45, sides=5, skip=None, z_at=None):`
- `def chimney(b, x, y, z0, z1, *, size=2.4, course_h=0.62, colours, crown=None, flue=None, cap_snow=None):` returns the top z. As a brick post (size 1.0, course_h 1.2, 0 to 6, plus one stud): 104 raw / 328 finished tris, gate passed; the crown is 1.7 wide [me].
- `def foundation(b, hx, hy, half_t, *, height=0.6, margin=0.3, colour):` returns height.
- `def plank_deck(b, x0, x1, y0, y1, z_top, *, planks=6, along="Y", colours, z_bottom=0.0, snow_edge=None):` boards with 0.06 gaps and small jitter; set z_bottom for a counter top. Not run by me.
- `def window(trim, glow, face, u, zc, w, h, *, recess=0.0, frame=0.34, proud=0.36, colours, shutters=None, cap=None, sill=True, sill_top=None, mullions=True):`
- `def door(b, face, u, z0, w, h, *, recess=0.2, planks=4, colours, batten, frame, knob, frame_w=0.45, proud=0.32):`
- `def steps(b, face, u, width, z_top, *, n=2, run=1.0, z_ground=0.0, colours):`
- `def opening_footprint(w, frame=0.34, shutters=False, shutter_gap=0.08):`, `def check_wall_layout(face_len, items, end_clear=1.0, min_pier=0.6):` returns a list of problem strings.
Pipeline:
- `def recentre(modules):` returns the shift; moves mesh data so the whole build's bottom centre is (0, 0, 0). Run before finish.
- `def glow_material(ob, rgb=(1.0, 0.5, 0.14), strength=9.0, name="LF_Glow"):` new material each call, no backface culling; it exported as doubleSided true [me].
- `def finish_modules(modules, finish, glow=()):` finish = {name: dict(style=, bevel_width=, smooth_angle=)}; a missing name gets soft / 0.05 / 60. After "soft" it adds a Triangulate modifier (min_vertices 5, keep custom normals) after the bevel, assigns the shared vertex-colour material (or glow), and sets every origin to (0, 0, 0). Traps: it replaces materials; the Triangulate is added only when the dict itself contains style="soft".
- `def floating_shells(modules, base_names=(), tol=0.02, ground_z=None):` returns {"shells", "floating", "examples"}. Shells link by surface overlap or a vertex within tol; seeds are base_names modules and shells within tol of the ground (default: the lowest vertex).
- `def gate_modules(modules, classes, **gate_kw):` returns {name: (passed, fails, report)}; a missing name is gated as "medium".
- `def export_modules(modules, out_dir, combined=None):` returns {name: path}; one GLB per module through lf.export_glb plus one combined GLB.
- `def render_preview(modules, path, size=(1280, 900), direction=(1.0, -1.25, 0.65), lens=50, margin=1.25):` returns path. Workbench, studio light, colour type VERTEX (fixed), Standard view transform, world (0.62, 0.7, 0.8). It restores engine, camera, size and view transform, but leaves the world colour and the VERTEX shading [me]. It cannot show textures.

1D. shovel_kit (K)
Constants: `GRID = 16`, `MARK = 0.04`, `MARK_FRONT = 0.5`, `RIM = ((1.0, 0.0), (0.3, 0.3), (0.0, 1.0))`, `OUTLINE = 0.03`, `BAND_OUTLINE` (dark colour per band), `PALETTE = []` (module-level, grows by first use, at most 256).
Functions: `def hex_rgb(h):`, `def cell(h):`, `def cell_uv(i):`, `def rot(axis, deg):`, `def move(x, y, z):`, `def mirror(half):`, `def area(pts):`, `def inset(pts, d):`, `def dedupe(pts, eps=0.012, closed=True):`, `def decollinear(pts, eps=1e-3):`, `def simple(pts):`, `def safe_inset(outline, d):` (None when an edge would collapse or cross), `def scaled(pts, s, about=None, sz=None):`, `def smooth(pts, k=4):`, `def curve2(pts, k=4):`, `def along(poly, f):`, `def dish(k):`, `def kind_of(cls):` (body | glow | clear | gem | mark | outline; a "Float" prefix is ignored).
class Shovel:
- `def __init__(self, tier, key, name, band):` sets id `Shovel{tier:02d}`, grip_z 3.0, symmetric True, outline colour from BAND_OUTLINE (None = no outline).
- Colours are hex strings or lists cycled per face. Class names are free text; one mesh per class.
- `def tube(self, pts, radii, col, cls="Body", n=12, closed=False, squash=(1, 1), caps=True, mat=None):`
- `def ring(self, c, R, r, col, cls="Body", axis="Y", n=8, m=18, arc=None, squash=(1, 1), mat=None, sx=1.0):`
- `def plate(self, outline, t, col, cls="Body", bevel=0.03, y=0.0, fn=None, mat=None):` (x, z) outline, t thick along Y, rounded rim, ear-clipped caps; asserts the outline is simple.
- `def box(self, c, size, col, cls="Body", bevel=0.025, mat=None):` c is the centre; the bevel is cut into the mesh (bmesh.ops.bevel, 1 segment, at most 30% of the thinnest side).
- `def ball(self, c, r, col, cls="Body", u=10, v=6, mat=None):`
- `def crystal(self, base, tip, r, cols, cls="Gem", sides=6, shoulder=0.7, base_r=0.55, flat=1.0, back=0.0):`
- `def objects(self, collection, material_for, smooth_deg=50):` returns the list of objects named `<id>_<class>`; always adds three marker cubes (class Mark) and, if self.outline, `<id>_Outline`.
- `def _outline_object(self, collection, material_for):`
Run as it is for a stall [me]: `s.id = "StallSell"`, `K.OUTLINE = 0.12`, a 4x2x1.2 `box` (bevel 0.05) plus 8 plain `tube` studs (n=8) = 300 tris; three unbevelled boxes sharing vertex positions passed the gate (this path never welds); the outline was 336 tris = the two body classes, with GlowA and Mark left out.

1E. build_shovels.py (a script, not importable: it reads sys.argv after "--" and calls main() at import)
`def lin(c):`, `def node(tree, kind, new):`, `def make_material(name, img, kind):`, `def flat_material(name, colour):`, `def make_bake_material():`, `def bake_body(sc, ob, bake_mat):`, `def fill_palette(img):`, `def setup_render():` (returns sc, cam), `def render(sc, cam, objs, everything, path, pose, w=460, h=384, margin=1.08):`, `def load_px(path):`, `def resize(a, w, h):`, `def save_px(a, path):`, `def compare_sheet(band, tiers, shots, w=460, h=384):`, `def main():`
Command: `blender -b --factory-startup --python build_shovels.py -- <out_dir> <refs_dir> [tier ...]`. With tier numbers given it renders but skips the GLB and JSON.

2. THE SHOVEL CARTOON RECIPE, STEP BY STEP [kit, build; vault confirms the method]

Geometry and UVs
1. Each part is a closed shell added to a per-class bmesh. Bevels are cut per part before any UVs (box bevel, plate rim); tubes get none. Every face stores a palette cell index.
2. `Shovel.objects()` per class: triangulate n-gons, recalculate normals, new UV map "UVMap" with every corner of a face on its palette cell centre (`cell_uv`), all faces smooth.
3. Colour attribute `me.color_attributes.new("paint", "BYTE_COLOR", "CORNER")`, filled with each face's palette hex converted to linear.
4. `me.set_sharp_from_angle(angle=math.radians(50))`, then a WEIGHTED_NORMAL modifier (keep_sharp, weight 50), left unapplied.

Outline shell (`_outline_object`)
5. For every class except Float* and kinds glow and mark: copy the bmesh, `normal_update()`, move each vertex `v.co += v.normal * OUTLINE` (0.03 studs), `bmesh.ops.reverse_faces`, merge all copies into one mesh `<id>_Outline`, faces smooth.
6. `ob.visible_shadow = False` (otherwise its shadow blacks out the model in EEVEE [vault]).
7. Material `flat_material(name, colour)`: Principled, base colour and emission colour = the band's dark colour, emission strength 0.6, roughness 1.0, `use_backface_culling = True`. One material per outline colour.
8. It is not gated; its triangles are counted by hand. Measured in art/out_shovels/shovels.json: the outline always equals Body + Clear + Gem triangles (Shovel12: 644 = 564 + 80), so it doubles the solid count; whole shovels are 984 to 4,864 tris.

Materials
9. Palette image: `bpy.data.images.new("ShovelPalette", K.GRID * PX, K.GRID * PX, alpha=False)` = 256 x 256 with 16 px cells, saved as ShovelPalette.png.
10. `make_material(name, img, kind)` for body, glow, clear, gem: image node with interpolation "Closest" into base colour, roughness 0.75, Specular IOR Level 0.25, backface culling on. Glow and gem also feed emission (0.85 / 0.55); gem roughness 0.2; clear has emission 0.7, alpha 0.9, roughness 0.15, blended.

Painted bake (every object whose kind is body)
11. `make_bake_material()` builds one Emission material:
- paint = Attribute node "paint".
- half = dot(Normal, light) mapped -1..1 to 0..1, light = normalised (-0.5, -0.62, 0.6) ("from the top, left and front").
- lift = dot(Position - centre, light) mapped -2..2 studs to -0.1..+0.1, centre (0, 0, 1.7). The +-2 is written in the function, not in BAKE.
- crease = Ambient Occlusion node (samples 16, only_local True, distance 0.4) mapped by smoothstep 0.3..1.0 to 0.62..1.0. Blender's text for only_local: "Only consider the object itself when computing AO" [me, RNA].
- lit = (half + lift) x crease.
- shade = Gamma(paint, 1.5) x (0.8, 0.74, 0.86).
- base = mix from shade to paint as lit goes 0.3 to 0.62 (smoothstep).
- final = mix from base toward (1.0, 0.97, 0.9), up to 0.4, as lit goes 0.84 to 1.0.
- Emission(final) to the output, plus an image node named "BakeTarget".
So no lamps are involved: light is a fixed direction, ambient occlusion is the AO node, shadows are a deeper shade of the same colour.
12. `bake_body(sc, ob, bake_mat)`:
- Edit mode, select all, `bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)` (replaces the palette UVs in the one UV map).
- `img = bpy.data.images.new(ob.name, BAKE["size"], BAKE["size"], alpha=False)` with size 512. Measured: 8-bit, colour space sRGB [me].
- Point "BakeTarget" at it and make it the active node; the object's only material becomes the bake material.
- `sc.render.engine = "CYCLES"`, `sc.cycles.samples = 24`, `sc.render.bake.margin = 8`, `bpy.ops.object.bake(type="EMIT")`.
- Save: `img.filepath_raw = <out>/tex/<ob.name>.png`, `img.file_format = "PNG"`, `img.save()`. No view transform touches the file.
- New material named after the object: the image into base colour and into emission colour, emission strength PREVIEW_GLOW = 0.5 ("set to 0 before export"), roughness 0.8, Specular IOR Level 0.25, backface culling on. Engine back to "BLENDER_EEVEE".
13. Shovels are baked while standing at the world origin; they are moved into the import row afterwards.

Gate, strip, export
14. Gate after the bake: Mark as "tiny"; Body as "hero", other classes as "weapon", with symmetric="X" when the design is symmetric and the class is not Float; Outline skipped.
15. Before export (main): for every material whose name does not start with "ShovelGlow", remove the links into Emission Color and set Emission Strength 0 (the importer may read it as a glow map [vault]). Remove every colour attribute from every mesh, markers included.
16. Export, one GLB for all shovels: `bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, PACK + ".glb"), export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_normals=True, export_draco_mesh_compression_enable=False, export_vertex_color="NONE")`. Also written: shovels.json (per mesh: name, class, kind, float, color, alpha, tris; plus sizes and marker data).
17. Why both strip and NONE: the first import came out dark and red because Roblox multiplies vertex colours into texture, Neon and Glass colours [vault]. My check on a baked module: ACTIVE and the default setting both wrote COLOR_0 and COLOR_1; "NONE" alone wrote none; stripping then lf.export_glb wrote none [me]. QR's "the default drops unused colours" did not hold here.
18. In Roblox the inside-out shell works while MeshPart.DoubleSided is false; it imported false with backface culling on [vault].

3. RENDERS AND COMPARISON SHEETS [build]
- `setup_render()`: engine "BLENDER_EEVEE", `taa_render_samples = 24`, view transform "Standard", look "None", opaque film, PNG. World: flat #2B303B, strength 1.
- Camera: orthographic, clip_end 200, at (0, -40, 0) looking along +Y.
- Lights: three suns, energy and rotation in degrees: Key 1.6 (50, 0, -40) with shadows, Fill 0.5 (74, 0, 50), Rim 0.4 (118, 0, 150), both without shadows. No ground.
- `render(...)`: turns the objects by `pose`, centres their bounding box, hides everything else with hide_render, sets `ortho_scale = max(width, height * w / h) * margin`, renders, puts the matrices back. Lights stay fixed, so light on the model changes with the pose.
- Shovel pose: `K.rot("Y", 32) @ K.rot("X", -12) @ K.rot("Z", 20)`, matched to the reference sheets. Size 460 x 384 per shovel; line-up 2400 x 420, identity pose, margin 1.04. Marker meshes are hidden; the outline is in the shot.
- `compare_sheet`: canvas 1380 x 768, three columns. Top row = the reference image `REFS/band<N>.*`, top half only, cut in thirds and resized by nearest pixel; bottom row = the three renders. Saved as compare_band<N>.png. Pixels go through bpy images and numpy; this machine has no PIL [vault].
- For stalls [me]: the same functions rendered a 12.5-stud mock at 920 x 768 with `pose = K.rot("X", 22) @ K.rot("Z", yaw)`, yaw 32 front, 212 back, 122 side; and three copies turned 0/120/240 degrees in one 1800 x 640 frame.
- Other tools: `lf.render_review` and `lh.render_preview` (section 1). lineup.py and contact_sheet.py use lihfolk_creature helpers, e.g. `def compose(paths, cols, out, bg=(1, 1, 1, 1)):` which tiles same-size PNGs.
- Review lessons [vault]: show concept and model side by side in the same pose (yaw and tilt alone made right proportions look wrong); a blind reviewer given reference-over-model sheets found shape errors the author had stopped seeing.

4. BUDGETS, LIMITS, TRAPS

Limits and budgets [QR unless marked]
- 20,000 triangles per mesh (Docs). Class budgets in section 1A (Proposed). Whole scene about 500k triangles and 500 draw calls (Rule of thumb).
- Watertight, no zero-thickness geometry, avoid n-gons (Docs). One material per mesh; single UV set inside 0-1, overlaps allowed (Docs).
- Textures: 4096 cap documented, but the same page still says 1024; treat 1024 as the practical default (Unverified conflict). "Keep images to 512x512 at most; most minor images under 256x256"; memory scales with pixel count (Docs). Size guide: about 5x5 studs 256, 10x10 512, 20x20 1024, i.e. 51.2 px/stud (Docs, Derived).
- MeshPart size cap 2048 studs (Rule of thumb, not found in docs).
- The importer does not de-duplicate meshes: upload each unique mesh once and copy it in Studio. Same mesh plus same texture or material shares a draw call (Docs).
- Each Blender object becomes a child MeshPart; set origins on purpose; names ending `_Att`, `_OuterCage`, `_InnerCage` are converted (Docs).
- Do not author LODs; RenderFidelity is being removed (Roblox announcement). DoubleSided doubles render work (Docs). Collision Box or Hull; CanCollide/CanTouch/CanQuery off for decoration (Docs).
- Vertex colours are multiplied by MeshPart.Color, default grey, so set white (Roblox staff post).
- Bevel cost (Measured, QR): cube 12 tris, 1 segment 44, 2 segments 108. More than 2 segments on small props is a mistake [SKILL].
- Shovels as shipped: palette 256 x 256, one 512 x 512 map per body mesh [build].

Triangle cost of bricks and studs [me]
- Box: 12 raw, 44 soft (same at 30 and 60 degrees), 108 with 2 segments.
- Stud from `MeshBuilder.cyl`: 4n raw (n=6 24, n=8 32, n=10 40, n=12 48). Soft at 60 degrees: 8n. Soft at 30 degrees: 72 / 96 / 120 / 96.
- 4x2 brick with 8 studs (n=8): 268 raw, 556 soft. With n=6: 204 / 492. 2x1 brick with 2 studs: 76 / 172.
- Shovel-kit brick (bevelled box, plain studs): 300.
- Mock stall (32 bricks, 18 studs, 4 posts, 2 beams, 2 rafters, 9 awning strips, crate, barrel, 2 sacks, sign, 3 fruit, lantern): Counter 1,008 raw / 2,736 soft, Frame 96 / 352, Roof 120 / 440, Props 388 / 636, Glow 12 / 44. Outline 4,164. Total 8,372.
- Speed: build and finish 0.06 s, gates 0.03 s, floating scan 0.01 s, each 512 bake under 1 s, a 1024 bake 2.1 s.

Texture density of the mock after the recipe's unwrap (512 map each) [me]
- Counter: 324 islands, 23% of the map used, 10.8 px/stud (21.7 at 1024). Frame 25.1, Roof 18.0, Props 47.4 px/stud.
- Counter with island_margin 0.005: 61% used, 17.8 px/stud; 0.001: 83%, 20.7; 0.0: 92%, 21.8.
- All body surfaces together are 1,223 square studs: one shared map could give at most 14.6 px/stud at 512, 29.3 at 1024, 58.6 at 2048.

Traps for a stall with many small parts
Geometry
- Coincident vertices weld and fail A2 (gate trap 1) [me]. The house code avoids this everywhere: joints with a gap over a core, courses overlapping 0.03, alternating sizes [house].
- Keep bevel width at most a third of the thinnest part; 0.12-thick battens with a 0.06 bevel collapsed into 16 degenerate faces (A5) [house].
- Thin plates at different angles next to each other gave flipped faces or non-manifold edges (A2/A18); fewer, thicker plates passed [vault].
- `bmesh.ops.triangulate` on a concave n-gon cap covered the gaps and the gate did not flag it; use `lc.ear_clip` and look at the render [vault]. Three collinear outline points give a zero-area cap triangle (A5) [vault].
- For one palette colour per face, bevel before assigning UVs; a bevel modifier afterwards smears two cells [vault]. For a unique unwrap I measured no stretched or empty faces either way (48 islands with the bevel as a modifier or applied) [me].
Floating and seating
- Seat parts from the geometry, never by eye [house]. A 0.04 gap between courses with no core passes the gate but floats [me].
- Flat contact can read as floating: an unbevelled plank resting exactly on a wider brick was reported floating because no vertex of either lies within 0.02 of the other [me]. Sink contacts by 0.02 to 0.05.
- The ground is the lowest vertex: with the ground 0.03 below the rest, 85 of 85 shells were "floating" [me]. One prop poking below the base does this; give base_names or keep every ground contact level.
- Keep the outline shell out of the scan: with a 0.12 shell included, 2 planted floating parts became 163 of 173 [me].
- Run checks on the whole build, not group by group, and give every check a planted failure it must catch [vault].
Outline
- The 0.03 push is along the averaged vertex normal, so flat faces move less: 0.58 x on an unbevelled box, 0.88 x on a soft-bevelled box, 0.78 x on an 8-sided stud's side [me].
- On the mock at 920 px (about 73 px per stud) a 0.03 shell was barely visible; 0.12 read clearly [me]. Size it for the game camera.
- One distance for everything rings small parts heavily: at 0.12 the studs get thick black rings [me, by eye]. The shovel code already leaves out Float*, glow and mark classes [kit].
- Flush bricks get no line between them from the shell; the brick lines in my renders come from the dark core in the 0.06 joints [me, by eye].
- The shell doubles the triangles.
Bake
- The shovel light is one-sided: faces toward +X, +Y and down fall to full shadow shade, so the back of the mock is permanently dark [me, by eye]. Stalls are cloned at several rotations.
- The highlight washes large faces that face the light: the red awning baked pale pink with the shovel values [me, by eye].
- The +-2 stud gradient span and the 0.4 stud AO distance are shovel-sized.
- AO is per object (only_local), so creases between modules are not darkened.
- AO bakes go black when other objects occlude; hide them (Measured, QR). That is about bake type AO, not this EMIT recipe.
Export and Studio [vault unless marked]
- Strip colour attributes and export with "NONE"; reopen the GLB and count colour attributes.
- The importer named one import after the file and the next "Scene": find imports by mesh name.
- glTF splits vertices along UV seams: count shells on welded positions.
- Neon shows brighter and yellower than its colour; scale the part colour to about 0.5-0.65.
- Painted textures looked washed out under a bright sun: multiply with MeshPart.Color (0.74 there) instead of re-baking.
- At a distance Studio's automatic detail level dropped small Neon and Glass parts from captures; judge them up close.
- `lh.glow_material` exports doubleSided true [me]; whether the importer honours that flag is an open question [QR section 7].

5. RECOMMENDATION FOR THE STALLS

Build the geometry with the LihFolk house builders and finish it with the shovel recipe. I ran this exact chain on the mock: build, recentre, finish_modules, gate_modules (all passed), floating_shells (0 of 85), apply modifiers, bake_body, outline shell, EEVEE renders, strip, export, re-import (six meshes, no colour attributes, textured materials single-sided) [me].

Reuse as they are
- `lf.setup_scene`, `lh.MeshBuilder` (box, obox, cyl with phase=0.0, ico, prism, outline_xz), `lh.Face` / `lh.house_faces`, `lh.chimney` for brick posts, `lh.recentre`, `lh.finish_modules`, `lh.gate_modules`, `lh.floating_shells`, `lf.render_review` for silhouettes, `lh.render_preview` before the bake.
- lc builders for round or cut-out props, added to a builder the way `outline_xz` does it (bmesh from the object, remove its UV maps, `add_bm`).
- From build_shovels, by copying into an importable module: `make_bake_material`, `bake_body`, `flat_material`, `setup_render`, `render`, `load_px` / `resize` / `save_px`, and the strip-and-export block.
- `K.Shovel` is the alternative builder when per-part bevels matter (300 against 556 tris for a 4x2 brick); it takes centres and front-facing outlines and has none of the house helpers.

Needs a new function
1. Brick with studs, brick row, studded plate. Tested core:
   `b.box(lo, hi, col, tag="brick")` then per stud `b.cyl((cx, cy, top - 0.02), (cx, cy, top + 0.2), 0.3, 8, col, phase=0.0, tag="stud")`, with a 0.06 joint over a dark core box set 0.1 inside the brick faces.
   `coursed_walls` is not a substitute: no studs, odd block lengths, core top showing.
2. Standalone outline shell: the `_outline_object` steps on evaluated or applied meshes, taking a distance per module, leaving out glow and (probably) studs. A version that solves each vertex so every face moves exactly the distance gave 1.00 x on boxes [me].
3. A parametrised bake: light, centre, gradient span, shadow and highlight windows, AO distance, map size and island margin as arguments, reading "Col" (MeshBuilder's attribute) or renaming it to "paint".
4. A single-slope awning with stripes that alternate down the slope (nine `obox` strips over a dark under-slab worked in the mock).
5. A comparison sheet with free column count, and a manifest like shovels.json for the Studio script.

Module layout that passes the gate (one MeshBuilder each, one material each)
- `<Stall>_Base` bricks, core, studded top: class "building". `<Stall>_Frame` and `<Stall>_Roof`: "module". `<Stall>_Props`: "medium". `<Stall>_Glow`, one colour per mesh: "tiny". Use real class keys.
- `<Stall>_Outline`: built last from the body modules, never gated or scanned; check it stays under 20,000.
- Studs cost 64 tris each inside a soft module. A separate `<Stall>_Studs` module finished without a bevel halves that and lets the outline skip them, at the price of one more MeshPart. Not tested as a separate module.
- Order: build, `recentre`, `finish_modules` (always give style), `gate_modules`, `floating_shells`, then apply modifiers (custom normals survived [me]), bake, outline, renders, strip, export with "NONE". Do not use `lh.export_modules` on textured meshes unless the attributes are stripped first.
- Rules inside a module: no shared vertex positions, contacts sunk 0.02-0.05, bevel at most a third of the thinnest part, everything touching the ground at the same height.
- Bake values that looked the same from every side on the mock [me, by eye]: light (0, 0, 1), shadow (0.18, 0.48), shine (0.93, 1.0, 0.15), gradient 0.06 over +-7 studs about the stall's mid height, AO distance 1.0, ao_dark 0.6, outline 0.12. The awning tops still bake a little light.
- Texture size: 512 per module is thin for the brick base (10.8 px/stud); use island_margin about 0.005 and 1024 for that module, or accept the blur. QR's rule of thumb is 2-4 px between islands.
- Cheaper option, not used by the project so far: bake the same material to vertex colours (`sc.render.bake.target = "VERTEX_COLORS"`, type EMIT, into a second corner attribute). It ran in 0.11 s for four modules and looked almost the same as the texture on this boxy mock, posts slightly darker [me]. Roblox import of that is untested; it needs MeshPart.Color white and no texture on the same mesh.
- If the result must sit in the user's open Blender scene, build headless and import the GLB, or run the builders through the MCP into `lh.collection(name)`; never the factory reset.

Check by eye
1. `_silhouette.png` at thumbnail size: each stall type told apart by roof shape. WORLD_DESIGN.md (one grep hit, not read in full) lists five groups by colour and roof.
2. Outline weight at game camera distance; black slabs where a shell pokes through a thin neighbour; rings round studs and small props.
3. Brick joints even; no dark core band on open wall tops or square at corners.
4. Same shading from front, back and side; awning colour not washed; no visible seam where two modules meet.
5. Texture blur and colour bleed between islands, worst on striped parts.
6. Flicker where two shells share a plane with different colours.
7. Studs all turned the same way and none buried under a plate.
8. Props seated, not floating or sunk.
9. Reference over model in the same pose, judged by a blind reviewer.
10. Re-opened GLB: mesh names, zero colour attributes, sizes; then in Studio the outline part single-sided, Neon colours, texture brightness under the sun.

6. NOT VERIFIED, AND SCRATCH FILES
Not verified by me: anything in Roblox Studio; baking with modifiers left unapplied; the FBX path; `gable_roof`, `plank_deck`, `tile_check`, `grid_check` (read, not run); `lihfolk_creature.py` beyond the six helper signatures.
Scratch scripts and logs (may be cleared):
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t0_env.py
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t1_bricks.py (triangle costs, weld cases, outline offsets)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t2_stall.py (mock stall end to end, export checks)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t3_more.py (coursed_walls counter, scan with outline, margins, tuned and vertex bakes)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t4_kit.py (shovel-kit bricks, chimney post)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\t5_vertical.py (vertical-light bake)
Renders worth opening:
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out\stall_tex_hull003.png (shovel values, 0.03 outline)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out\stall_tex_hull012.png and C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out\stall_tex_hull012_back.png (0.12 outline, dark back)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out5\vertical_trio.png (vertical light, three rotations)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out3\tuned_vertex_front.png (vertex-colour version)
- C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4fc11c65-551f-49b3-845b-1a37a3c0db23\scratchpad\out3\coursed_counter.png (coursed_walls counter with the core band)
No file under D:/roblox obs or C:/Users/Bruh/.claude was written; imports ran with sys.dont_write_bytecode = True.