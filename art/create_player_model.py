import math
import os

import bpy
from mathutils import Vector


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT_BLEND = os.path.join(ROOT, "art", "player_character.blend")
OUTPUT_GLB = os.path.join(ROOT, "art", "player_character.glb")
OUTPUT_PREVIEW = os.path.join(ROOT, "art", "player_character_preview.png")


def material(name, color, roughness=0.85):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    return mat


def finish_mesh(obj, mat, bone):
    obj.data.materials.append(mat)
    obj.parent = armature
    modifier = obj.modifiers.new("Armature", "ARMATURE")
    modifier.object = armature
    group = obj.vertex_groups.new(name=bone)
    group.add(range(len(obj.data.vertices)), 1.0, "REPLACE")
    return obj


def box(name, location, size, mat, bone, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        modifier = obj.modifiers.new("Edge bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    return finish_mesh(obj, mat, bone)


def smooth_sphere(name, location, scale, mat, bone):
    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=32, ring_count=20, radius=1.0, location=location
    )
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    return finish_mesh(obj, mat, bone)


def shaped_mesh(name, rings, mat, bone):
    segments = 32
    vertices = []
    for x, y, z, width, depth in rings:
        for index in range(segments):
            angle = 2.0 * math.pi * index / segments
            vertices.append((x + width * math.cos(angle), y + depth * math.sin(angle), z))
    faces = [tuple(reversed(range(segments)))]
    for ring in range(len(rings) - 1):
        for index in range(segments):
            nxt = (index + 1) % segments
            faces.append((ring * segments + index, ring * segments + nxt,
                          (ring + 1) * segments + nxt, (ring + 1) * segments + index))
    faces.append(tuple((len(rings) - 1) * segments + index for index in range(segments)))
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    for polygon in mesh.polygons:
        polygon.use_smooth = len(polygon.vertices) == 4
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return finish_mesh(obj, mat, bone)


def create_cloak():
    vertices = []
    rows = [(0.64, 0.24, 0.18), (0.84, 0.23, 0.19), (1.08, 0.22, 0.19),
            (1.28, 0.24, 0.17), (1.35, 0.17, 0.13)]
    for z, width, depth in rows:
        for column in range(5):
            x = (column - 2) * width / 2.0
            vertices.append((x, depth + 0.035 * (1.0 - abs(x) / width), z))
    faces = []
    for row in range(len(rows) - 1):
        for column in range(4):
            first = row * 5 + column
            faces.append((first, first + 5, first + 6, first + 1))
    mesh = bpy.data.meshes.new("CloakMesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    obj = bpy.data.objects.new("Cloak", mesh)
    bpy.context.collection.objects.link(obj)
    return finish_mesh(obj, cloak, "spine")


def add_bone(arm, name, head, tail, parent=None):
    bone = arm.edit_bones.new(name)
    bone.head = head
    bone.tail = tail
    if parent:
        bone.parent = arm.edit_bones[parent]
        bone.use_connect = False
    return bone


def create_armature():
    global armature
    bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
    armature = bpy.context.object
    armature.name = "CharacterRig"
    armature.data.name = "CharacterRigData"
    arm = armature.data
    arm.edit_bones.remove(arm.edit_bones[0])
    add_bone(arm, "root", (0, 0, 0.05), (0, 0, 0.45))
    add_bone(arm, "hips", (0, 0, 0.58), (0, 0, 0.82), "root")
    add_bone(arm, "spine", (0, 0, 0.72), (0, 0, 1.36), "hips")
    add_bone(arm, "head", (0, 0, 1.38), (0, 0, 1.84), "spine")
    add_bone(arm, "upper_arm.L", (-0.32, 0, 1.3), (-0.39, 0, 0.94), "spine")
    add_bone(arm, "forearm.L", (-0.39, 0, 0.94), (-0.42, 0, 0.61), "upper_arm.L")
    add_bone(arm, "upper_arm.R", (0.32, 0, 1.3), (0.39, 0, 0.94), "spine")
    add_bone(arm, "forearm.R", (0.39, 0, 0.94), (0.42, 0, 0.61), "upper_arm.R")
    add_bone(arm, "thigh.L", (-0.16, 0, 0.68), (-0.16, 0, 0.37), "hips")
    add_bone(arm, "shin.L", (-0.16, 0, 0.37), (-0.16, 0, 0.11), "thigh.L")
    add_bone(arm, "thigh.R", (0.16, 0, 0.68), (0.16, 0, 0.37), "hips")
    add_bone(arm, "shin.R", (0.16, 0, 0.37), (0.16, 0, 0.11), "thigh.R")
    bpy.ops.object.mode_set(mode="OBJECT")
    armature.show_in_front = True
    return armature


def create_character():
    shaped_mesh("Tunic", [
        (0, 0, 0.64, 0.24, 0.14), (0, 0, 0.75, 0.23, 0.15),
        (0, 0, 0.90, 0.21, 0.14), (0, 0, 1.10, 0.26, 0.16),
        (0, 0, 1.28, 0.28, 0.15), (0, 0, 1.36, 0.19, 0.12),
    ], tunic, "spine")
    smooth_sphere("Neck", (0, 0, 1.41), (0.09, 0.085, 0.14), skin, "head")
    shaped_mesh("Head", [
        (0, 0.005, 1.43, 0.055, 0.065), (0, -0.005, 1.47, 0.095, 0.10),
        (0, -0.005, 1.54, 0.125, 0.13), (0, -0.005, 1.63, 0.165, 0.145),
        (0, 0, 1.72, 0.16, 0.14), (0, 0.01, 1.79, 0.12, 0.11),
        (0, 0.02, 1.82, 0.055, 0.05),
    ], skin, "head")
    smooth_sphere("Hair", (0, 0.027, 1.73), (0.181, 0.16, 0.13), hair, "head")
    smooth_sphere("HairBack", (0, 0.095, 1.65), (0.155, 0.09, 0.16), hair, "head")
    smooth_sphere("Fringe", (-0.055, -0.10, 1.75), (0.105, 0.04, 0.028), hair, "head")
    for index in range(3):
        tuft = smooth_sphere(
            f"HairSweep.{index}", (-0.09 + index * 0.065, -0.103, 1.758 + index * 0.014),
            (0.07, 0.035, 0.024), hair, "head"
        )
        tuft.rotation_euler[1] = math.radians(-18)
    smooth_sphere("Nose", (0, -0.143, 1.61), (0.022, 0.025, 0.04), skin, "head")
    smooth_sphere("Mouth", (0, -0.143, 1.55), (0.032, 0.006, 0.006), lips, "head")
    for sign, side in ((-1, "L"), (1, "R")):
        smooth_sphere(f"Ear.{side}", (sign * 0.165, 0, 1.63), (0.025, 0.035, 0.052), skin, "head")
        smooth_sphere(f"Eye.{side}", (sign * 0.065, -0.132, 1.65), (0.027, 0.01, 0.012), eye_white, "head")
        smooth_sphere(f"Iris.{side}", (sign * 0.065, -0.142, 1.65), (0.008, 0.004, 0.01), eyes, "head")
        brow = smooth_sphere(f"Brow.{side}", (sign * 0.065, -0.132, 1.685), (0.043, 0.012, 0.008), hair, "head")
        brow.rotation_euler[1] = sign * math.radians(7)
        smooth_sphere(f"Shoulder.{side}", (sign * 0.29, 0, 1.27), (0.09, 0.11, 0.105), tunic, f"upper_arm.{side}")
        shaped_mesh(f"UpperArm.{side}", [
            (sign * 0.38, 0, 0.95, 0.075, 0.085),
            (sign * 0.37, 0, 1.08, 0.09, 0.10),
            (sign * 0.32, 0, 1.28, 0.105, 0.12),
        ], tunic, f"upper_arm.{side}")
        smooth_sphere(f"Elbow.{side}", (sign * 0.39, 0, 0.95), (0.078, 0.082, 0.085), linen, f"forearm.{side}")
        shaped_mesh(f"Bracer.{side}", [
            (sign * 0.42, 0, 0.68, 0.07, 0.075),
            (sign * 0.41, 0, 0.80, 0.078, 0.08),
            (sign * 0.39, 0, 0.94, 0.08, 0.085),
        ], leather, f"forearm.{side}")
        smooth_sphere(f"Hand.{side}", (sign * 0.425, -0.006, 0.61), (0.072, 0.06, 0.105), skin, f"forearm.{side}")
        smooth_sphere(f"Thumb.{side}", (sign * 0.36, -0.026, 0.62), (0.028, 0.03, 0.065), skin, f"forearm.{side}")
        shaped_mesh(f"Thigh.{side}", [
            (sign * 0.16, 0, 0.35, 0.085, 0.095),
            (sign * 0.16, 0, 0.48, 0.11, 0.12),
            (sign * 0.14, 0, 0.68, 0.125, 0.135),
        ], trousers, f"thigh.{side}")
        smooth_sphere(f"Knee.{side}", (sign * 0.16, -0.005, 0.36), (0.087, 0.09, 0.09), trousers, f"shin.{side}")
        shaped_mesh(f"BootShaft.{side}", [
            (sign * 0.16, 0, 0.10, 0.075, 0.08),
            (sign * 0.16, 0, 0.19, 0.085, 0.09),
            (sign * 0.16, 0, 0.32, 0.095, 0.095),
            (sign * 0.16, 0, 0.36, 0.10, 0.10),
        ], leather, f"shin.{side}")
        smooth_sphere(f"Boot.{side}", (sign * 0.16, -0.045, 0.08), (0.095, 0.15, 0.08), leather, f"shin.{side}")
        smooth_sphere(f"BootSole.{side}", (sign * 0.16, -0.045, 0.03), (0.098, 0.15, 0.03), dark_leather, f"shin.{side}")
        box(f"BracerStrap.{side}", (sign * 0.41, -0.08, 0.80), (0.15, 0.025, 0.04), dark_leather, f"forearm.{side}", 0.008)
        box(f"BracerRivet.{side}", (sign * 0.41, -0.097, 0.80), (0.025, 0.012, 0.025), brass, f"forearm.{side}", 0.006)
        box(f"BootStrap.{side}", (sign * 0.16, -0.092, 0.25), (0.18, 0.025, 0.035), dark_leather, f"shin.{side}", 0.008)
        box(f"BootBuckle.{side}", (sign * 0.16, -0.11, 0.25), (0.035, 0.012, 0.035), brass, f"shin.{side}", 0.006)

    shaped_mesh("Belt", [(0, 0, 0.73, 0.235, 0.155), (0, 0, 0.80, 0.23, 0.155)], leather, "hips")
    shaped_mesh("TunicHem", [(0, 0, 0.61, 0.255, 0.15), (0, 0, 0.64, 0.25, 0.15),
                            (0, 0, 0.73, 0.235, 0.15)], tunic, "hips")
    box("Buckle", (0, -0.16, 0.765), (0.11, 0.025, 0.07), brass, "hips", 0.012)
    strap = box("SatchelStrap", (-0.025, -0.153, 1.07), (0.065, 0.025, 0.57), leather, "spine", 0.015)
    strap.rotation_euler[1] = math.radians(-32)
    box("Neckline", (0, -0.125, 1.30), (0.13, 0.025, 0.08), linen, "spine", 0.012)
    for index in range(3):
        box(f"TunicLacing.{index}", (0, -0.163, 1.21 - index * 0.035),
            (0.07, 0.012, 0.01), linen, "spine", 0.004)
    box("TravelPouch", (0.25, -0.04, 0.68), (0.18, 0.16, 0.22), leather, "hips", 0.05)
    box("PouchFlap", (0.25, -0.135, 0.73), (0.16, 0.025, 0.08), dark_leather, "hips", 0.02)
    box("PouchClasp", (0.25, -0.153, 0.71), (0.035, 0.015, 0.035), brass, "hips", 0.008)
    create_cloak()
    smooth_sphere("Mantle", (0, 0.06, 1.32), (0.28, 0.15, 0.065), cloak, "spine")
    box("CollarClasp", (0, -0.14, 1.32), (0.06, 0.025, 0.06), brass, "spine", 0.015)


def key_action(name, keyframes, frame_end):
    action = bpy.data.actions.new(name)
    armature.animation_data_create()
    armature.animation_data.action = action
    for frame, poses in keyframes.items():
        for bone_name in armature.pose.bones.keys():
            armature.pose.bones[bone_name].rotation_mode = "XYZ"
            armature.pose.bones[bone_name].rotation_euler = (0, 0, 0)
        for bone_name, rotations in poses.items():
            armature.pose.bones[bone_name].rotation_euler = rotations
        for bone_name in armature.pose.bones.keys():
            bone = armature.pose.bones[bone_name]
            bone.keyframe_insert("rotation_euler", frame=frame, group=bone_name)
    action.use_fake_user = True
    return action


def create_animations():
    key_action(
        "Idle",
        {
            1: {"spine": (0.015, 0, 0), "head": (-0.025, 0, 0)},
            24: {"spine": (-0.015, 0, 0), "head": (0.015, 0, 0)},
            48: {"spine": (0.015, 0, 0), "head": (-0.025, 0, 0)},
        },
        48,
    )
    key_action(
        "Walk",
        {
            1: {
                "hips": (0.0, math.radians(3), math.radians(-2)),
                "spine": (math.radians(3), math.radians(-3), math.radians(2)),
                "thigh.L": (math.radians(28), 0, 0),
                "thigh.R": (math.radians(-28), 0, 0),
                "shin.L": (math.radians(-12), 0, 0),
                "shin.R": (math.radians(8), 0, 0),
                "upper_arm.L": (math.radians(-24), 0, 0),
                "upper_arm.R": (math.radians(24), 0, 0),
            },
            13: {
                "hips": (0.0, math.radians(-3), math.radians(2)),
                "spine": (math.radians(3), math.radians(3), math.radians(-2)),
                "thigh.L": (math.radians(-28), 0, 0),
                "thigh.R": (math.radians(28), 0, 0),
                "shin.L": (math.radians(8), 0, 0),
                "shin.R": (math.radians(-12), 0, 0),
                "upper_arm.L": (math.radians(24), 0, 0),
                "upper_arm.R": (math.radians(-24), 0, 0),
            },
            25: {
                "hips": (0.0, math.radians(3), math.radians(-2)),
                "spine": (math.radians(3), math.radians(-3), math.radians(2)),
                "thigh.L": (math.radians(28), 0, 0),
                "thigh.R": (math.radians(-28), 0, 0),
                "shin.L": (math.radians(-12), 0, 0),
                "shin.R": (math.radians(8), 0, 0),
                "upper_arm.L": (math.radians(-24), 0, 0),
                "upper_arm.R": (math.radians(24), 0, 0),
            },
        },
        25,
    )
    key_action(
        "Chop",
        {
            1: {"upper_arm.R": (math.radians(-72), 0, math.radians(-20)), "forearm.R": (math.radians(-22), 0, 0)},
            10: {"upper_arm.R": (math.radians(18), 0, math.radians(8)), "forearm.R": (math.radians(20), 0, 0)},
            20: {"upper_arm.R": (math.radians(-72), 0, math.radians(-20)), "forearm.R": (math.radians(-22), 0, 0)},
        },
        20,
    )
    key_action(
        "Attack",
        {
            1: {"spine": (0, 0, math.radians(-5)), "upper_arm.R": (math.radians(-18), 0, math.radians(-25))},
            8: {"spine": (0, 0, math.radians(12)), "upper_arm.R": (math.radians(-72), 0, math.radians(16))},
            16: {"spine": (0, 0, math.radians(-5)), "upper_arm.R": (math.radians(-18), 0, math.radians(-25))},
        },
        16,
    )
    for action in bpy.data.actions:
        if action.users == 0:
            action.use_fake_user = True


def create_preview():
    bpy.ops.mesh.primitive_plane_add(size=4.0, location=(0, 0, -0.015))
    floor = bpy.context.object
    floor.name = "PreviewFloor"
    floor.data.materials.append(preview_ground)

    bpy.ops.object.camera_add(location=(2.9, -4.8, 2.5))
    camera = bpy.context.object
    direction = Vector((0, 0, 1.0)) - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = 58
    bpy.context.scene.camera = camera

    for name, location, energy, size in (
        ("Key", (-3, -4, 6), 850, 5.0),
        ("Fill", (4, -2, 3.5), 500, 4.0),
        ("Rim", (1, 3, 4), 700, 3.0),
    ):
        bpy.ops.object.light_add(type="AREA", location=location)
        light = bpy.context.object
        light.name = name
        light.data.energy = energy
        light.data.size = size
        light.rotation_euler = (Vector((0, 0, 1.0)) - light.location).to_track_quat("-Z", "Y").to_euler()

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 720
    scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = OUTPUT_PREVIEW
    scene.render.film_transparent = True
    scene.world.color = (0.025, 0.035, 0.05)
    bpy.ops.render.render(write_still=True)

    bpy.data.objects.remove(camera, do_unlink=True)
    bpy.data.objects.remove(floor, do_unlink=True)
    for name in ("Key", "Fill", "Rim"):
        bpy.data.objects.remove(bpy.data.objects[name], do_unlink=True)


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for collection in (bpy.data.meshes, bpy.data.curves, bpy.data.armatures, bpy.data.materials, bpy.data.actions):
    for data in list(collection):
        if data.users == 0:
            collection.remove(data)

tunic = material("Tunic - Weathered blue", (0.085, 0.19, 0.20))
trousers = material("Trousers - Olive", (0.105, 0.125, 0.09))
leather = material("Leather", (0.16, 0.075, 0.035))
dark_leather = material("Dark leather", (0.055, 0.025, 0.012))
linen = material("Linen collar", (0.62, 0.52, 0.36))
skin = material("Skin", (0.66, 0.39, 0.23))
hair = material("Hair", (0.075, 0.025, 0.01))
eyes = material("Eyes", (0.012, 0.018, 0.02), 0.45)
lips = material("Lips", (0.35, 0.16, 0.12))
eye_white = material("Eye whites", (0.72, 0.69, 0.59))
brass = material("Brass", (0.52, 0.31, 0.08), 0.4)
cloak = material("Cloak - Forest", (0.06, 0.11, 0.075))
preview_ground = material("Preview ground", (0.12, 0.14, 0.16))

create_armature()
create_character()
create_animations()
armature.animation_data.action = bpy.data.actions.get("Idle")
create_preview()

bpy.ops.object.select_all(action="DESELECT")
armature.select_set(True)
for obj in bpy.context.scene.objects:
    if obj.type == "MESH" and obj.parent == armature:
        obj.select_set(True)
bpy.context.view_layer.objects.active = armature

bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=OUTPUT_BLEND)
bpy.ops.export_scene.gltf(
    filepath=OUTPUT_GLB,
    export_format="GLB",
    use_selection=True,
    export_animations=True,
    export_nla_strips=True,
    export_nla_strips_merged_animation_name="CharacterAnimations",
    export_skins=True,
    export_apply=True,
)
print(f"Created {OUTPUT_BLEND}")
print(f"Created {OUTPUT_GLB}")
print(f"Created {OUTPUT_PREVIEW}")
