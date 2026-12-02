"""Dig for Animals: dresses a stand with its props (see stand_layouts.py for what goes where)."""
import importlib

from mathutils import Vector

import brickkit as BK
import kit_config as C
import stand_layouts as L

U = C.BRICK
MODULES = ("props_common", "props_workshop", "props_yard", "props_animals", "props_dig", "props_signs")
POSTS = {"front_left": 0, "front_right": 1, "back_left": 2, "back_right": 3}


def registry():
    """Every prop function by name, from the props files that exist."""
    found, missing = {}, []
    for name in MODULES:
        try:
            mod = importlib.import_module(name)
        except ModuleNotFoundError:
            missing.append(name)
            continue
        for key, (fn, kwargs) in getattr(mod, "PROPS", {}).items():
            found.setdefault(key, fn)
        for key in dir(mod):  # a prop may be a function that PROPS does not list
            if not key.startswith("_") and callable(getattr(mod, key)) and getattr(getattr(mod, key), "__module__", "") == name:
                found.setdefault(key, getattr(mod, key))
    return found, missing


def _frame(anchor, x, y, info):
    """Anchor and the two numbers of a layout line -> position and yaw in the stand's frame (Roblox studs)."""
    if anchor == "ground":
        return (x, y, 0.0), 0.0
    if anchor == "counter":
        return (x, y, info["counter_z"]), 0.0
    if anchor in ("shelf_low", "shelf_high"):
        mid = (info["shelf_y"][0] + info["shelf_y"][1]) / 2
        return (x, mid + y, info["shelf_z"][0 if anchor == "shelf_low" else 1]), 0.0
    if anchor in ("wall_top_left", "wall_top_right"):
        side = -1 if anchor.endswith("left") else 1
        mid_x = side * (info["wall_x"] - 4 * U / 2)
        mid_y = (info["side_wall_y"][0] + info["side_wall_y"][1]) / 2
        return (mid_x + x, mid_y + y, info["side_wall_z"]), 0.0
    if anchor == "pit_counter":  # on the pit-side counter, facing the pit (+Y)
        mid = (info["pit_counter_y"][0] + info["pit_counter_y"][1]) / 2
        return (x, mid + y, info["pit_counter_z"]), 180.0
    if anchor == "wall_right":
        mid_y = (info["side_wall_y"][0] + info["side_wall_y"][1]) / 2
        return (info["wall_face_x"], mid_y + x, y), 90.0
    raise KeyError(anchor)


def _extent(p, before):
    """The box round the vertices the last prop added (outline shells left out), or None. `before` holds the
    vertices each class had before the prop (by identity: a prop may merge or reorder vertices)."""
    lo, hi, n = [1e9] * 3, [-1e9] * 3, 0
    for c, b in p.bms.items():
        if c == BK.HULL:
            continue
        old = before.get(c, set())
        for v in b.verts:
            if v in old:
                continue
            for i in range(3):
                lo[i], hi[i] = min(lo[i], v.co[i]), max(hi[i], v.co[i])
            n += 1
    return (lo, hi) if n else None


def dress(p, name, info, light=False):
    """Builds every prop of the stand's layout into the piece (light: without the props marked extra).
    Returns the names it could not find."""
    props, missing_modules = registry()
    skipped, lights = set(), {}
    for line in L.LAYOUT[name]:
        prop, anchor, x, y = line[:4]
        opt = line[4] if len(line) > 4 else {}
        if light and opt.get("extra"):
            continue
        if opt.get("pit") and "pit_counter_y" not in info:  # dressing for the pit-side counter, on stands that have one
            continue
        fn = props.get(prop)
        if fn is None:
            skipped.add(prop)
            continue
        (px, py, pz), base_yaw = _frame(anchor, x, y, info)
        m = BK.placement(px, py, pz + opt.get("z", 0.0), base_yaw + opt.get("yaw", 0.0), size=U * opt.get("size", 1.0), tilt=opt.get("tilt", 0.0), roll=opt.get("roll", 0.0))
        outline = opt.get("outline", prop not in L.NO_OUTLINE)
        before = {c: set(b.verts) for c, b in p.bms.items() if c != BK.HULL}
        args = dict(opt.get("args", {}))
        if light:  # "light_args": what only the game builds (the lighter dressing) change
            args.update(opt.get("light_args", {}))
        with p.at(m):
            if outline:
                fn(p, opt.get("cls", "Props"), **args)
            else:
                with p.no_outline():
                    fn(p, opt.get("cls", "Props"), **args)
        ext = _extent(p, before)
        if ext:  # where the prop ended up, so the slot check can name what crosses the slot's edge
            p.meta.setdefault("prop_extents", []).append({"prop": prop, "at": (x, y), "lo": ext[0], "hi": ext[1]})
        if prop in L.LIGHTS:
            lights[prop] = lights.get(prop, 0) + 1
            p.sockets[f"Light_{prop}_{lights[prop]}"] = tuple(m @ Vector(L.LIGHTS[prop]))
    vine = props.get("vine")
    for post, turns, leaves, seed, f0, f1, start in L.VINES.get(name, ()):
        cx, cy, z0, top = info["posts"][POSTS[post]]
        if vine:
            with p.at(BK.scale(U)):
                vine(p, "Props", cx=cx / U, cy=cy / U, w=info["post_w"] / U, z0=(z0 + (top - z0) * f0) / U, z1=(z0 + (top - z0) * f1) / U, turns=turns, leaves=leaves, seed=seed, start=start)
    if skipped or missing_modules:
        print(f"[stand] {name}: props not found yet: {sorted(skipped)}; files not found: {missing_modules}")
    return sorted(skipped)
