"""
anim_debug.py (roblox-animation skill) - runs INSIDE Blender (MCP or background), numpy only.

    g = {}; exec(open(r"<skill>/scripts/anim_debug.py", encoding="utf-8").read(), g)
    g["skin"](g["PARTS_R6"])                 # colour every body-part face by its direction (read limb rotation at a glance)
    g["render_views"](out_dir, "pose", frame=12, views=("front", "back", "side", "quarter"), target=(0, 0, 3))
    g["unskin"]()                            # restore the original materials

Debug skin = the same idea as the owner's reference clips: every face of every block part has a fixed colour by
its direction in the REST pose (object rotation applied: Roblox imports are often Y-up meshes in a
rotated object), so a reference frame and our render can be compared part by part (which face of the arm shows
-> how it is rotated). Colours (rest-pose world axes, Blender front = -Y):
  front (-Y) red, back (+Y) maroon, up (+Z) blue, down (-Z) orange, character right (-X) green, character left (+X) purple.
"""
import bpy
import math
import os
from mathutils import Vector

PARTS_R6 = ["Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"]
PARTS_R15 = ["Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
             "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"]
DIRS = [("front", Vector((0, -1, 0)), (0.85, 0.12, 0.12)), ("back", Vector((0, 1, 0)), (0.35, 0.05, 0.08)),
        ("up", Vector((0, 0, 1)), (0.15, 0.55, 0.95)), ("down", Vector((0, 0, -1)), (0.95, 0.55, 0.1)),
        ("right", Vector((-1, 0, 0)), (0.15, 0.7, 0.25)), ("left", Vector((1, 0, 0)), (0.55, 0.3, 0.85))]
_SAVED = {}


def _mat(name, rgb):
    m = bpy.data.materials.get("DBG_" + name) or bpy.data.materials.new("DBG_" + name)
    lin = tuple(((c + 0.055) / 1.055) ** 2.4 if c > 0.04045 else c / 12.92 for c in rgb) + (1,)
    m.diffuse_color = lin
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    if b:
        b.inputs["Base Color"].default_value = lin
        b.inputs["Roughness"].default_value = 0.8
    return m


def skin(parts):
    mats = [_mat(n, c) for n, _, c in DIRS]
    for name in parts:
        o = bpy.data.objects.get(name)
        if not o or o.type != "MESH":
            continue
        me = o.data
        _SAVED[o.name] = ([s.material for s in o.material_slots], [p.material_index for p in me.polygons])
        me.materials.clear()
        for m in mats:
            me.materials.append(m)
        mw = o.matrix_world.to_3x3()
        for p in me.polygons:
            n = (mw @ p.normal).normalized()
            p.material_index = max(range(len(DIRS)), key=lambda i: n.dot(DIRS[i][1]))
    return list(_SAVED)


def unskin():
    for name, (mats, idx) in _SAVED.items():
        o = bpy.data.objects.get(name)
        if not o:
            continue
        me = o.data
        me.materials.clear()
        for m in mats:
            me.materials.append(m)
        for p, i in zip(me.polygons, idx):
            p.material_index = i
    _SAVED.clear()


VIEWS = {"front": (-90, 5), "back": (90, 5), "side": (0, 5), "side_l": (180, 5), "quarter": (-55, 20), "top": (-90, 85)}


def render_views(out_dir, name, frame=None, views=("front", "back", "side", "quarter"), target=(0, 0, 3), dist=14,
                 size=(720, 720), lens=50, ortho=None, bg=(0.2, 0.2, 0.22)):
    """Workbench render (studio light, material colours) from fixed cameras; <out>/<name>_<view>.png. Use the same
    camera as the reference: azimuth/elevation of VIEWS (deg, camera on -Y = front) or pass ortho=scale."""
    sc = bpy.context.scene
    if frame is not None:
        sc.frame_set(frame)
    cd = bpy.data.cameras.new("_dbg_cam")
    cd.lens = lens
    if ortho:
        cd.type, cd.ortho_scale = "ORTHO", ortho
    cam = bpy.data.objects.new("_dbg_cam", cd)
    sc.collection.objects.link(cam)
    old = (sc.camera, sc.render.engine, sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath,
           sc.display.shading.light, sc.display.shading.color_type)
    sc.camera = cam
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.display.shading.light, sc.display.shading.color_type = "STUDIO", "MATERIAL"
    if sc.world:
        sc.world.color = bg
    os.makedirs(out_dir, exist_ok=True)
    out = {}
    try:
        t = Vector(target)
        for v in views:
            az, el = VIEWS[v]
            a, e = math.radians(az), math.radians(el)
            cam.location = t + Vector((dist * math.cos(e) * math.cos(a), dist * math.cos(e) * math.sin(a), dist * math.sin(e)))
            cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
            p = os.path.join(out_dir, f"{name}_{v}.png")
            sc.render.filepath = p
            bpy.ops.render.render(write_still=True)
            out[v] = p
    finally:
        (sc.camera, sc.render.engine, sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath,
         sc.display.shading.light, sc.display.shading.color_type) = old
        bpy.data.objects.remove(cam, do_unlink=True)
        bpy.data.cameras.remove(cd)
    return out


def pose_table(arm_name, bones, frame=None):
    """Local rotations (deg, XYZ euler) of the given pose bones at a frame - the numbers part of a pose sheet."""
    sc = bpy.context.scene
    if frame is not None:
        sc.frame_set(frame)
    arm = bpy.data.objects[arm_name]
    out = {}
    for b in bones:
        pb = arm.pose.bones.get(b)
        if pb:
            e = pb.matrix_basis.to_euler()
            out[b] = {"rot": [round(math.degrees(x), 1) for x in e], "loc": [round(x, 3) for x in pb.matrix_basis.to_translation()]}
    return out
