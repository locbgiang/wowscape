import math
import os

import bpy


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT_BLEND = os.path.join(ROOT, "art", "goblin.blend")
OUTPUT_GLB = os.path.join(ROOT, "art", "goblin.glb")


def material(name, color, roughness=0.85):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    return mat


def sphere(name, location, scale, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    obj.data.materials.append(mat)
    return obj


def box(name, location, size, mat, bevel=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        modifier = obj.modifiers.new("Soft edges", "BEVEL")
        modifier.width = bevel
        modifier.segments = 2
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    obj.data.materials.append(mat)
    return obj


def ear(side, sign):
    vertices = [
        (sign * 0.19, 0.015, 1.18),
        (sign * 0.20, -0.02, 1.42),
        (sign * 0.53, 0.015, 1.48),
        (sign * 0.37, 0.05, 1.19),
        (sign * 0.28, 0.065, 1.31),
    ]
    faces = [(0, 1, 2, 3), (0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0)]
    if sign < 0:
        faces = [tuple(reversed(face)) for face in faces]
    mesh = bpy.data.meshes.new("EarMesh." + side)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new("Ear." + side, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(skin)
    bevel = obj.modifiers.new("Rounded ear", "BEVEL")
    bevel.width = 0.025
    bevel.segments = 2
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=bevel.name)


bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

skin = material("Moss green skin", (0.28, 0.39, 0.12))
skin_light = material("Nose and eyelids", (0.39, 0.48, 0.17))
tunic = material("Worn ochre tunic", (0.30, 0.19, 0.085))
leather = material("Dark leather", (0.12, 0.065, 0.025))
linen = material("Linen bindings", (0.52, 0.47, 0.30))
eye = material("Amber eyes", (0.82, 0.56, 0.12), 0.45)
pupil = material("Pupils", (0.025, 0.018, 0.008), 0.4)
tooth = material("Ivory teeth", (0.85, 0.78, 0.57))
metal = material("Dull brass", (0.48, 0.30, 0.08), 0.5)

sphere("Tunic", (0, 0, 0.68), (0.29, 0.20, 0.36), tunic)
sphere("Head", (0, -0.025, 1.19), (0.285, 0.22, 0.255), skin)
sphere("Muzzle", (0, -0.21, 1.12), (0.19, 0.105, 0.095), skin)
sphere("Nose", (0, -0.26, 1.23), (0.07, 0.07, 0.095), skin_light)
box("Belt", (0, 0, 0.57), (0.56, 0.39, 0.075), leather, 0.025)
box("Buckle", (0, -0.207, 0.57), (0.1, 0.025, 0.07), metal, 0.008)
box("Pouch", (0.28, -0.05, 0.50), (0.16, 0.15, 0.19), leather, 0.035)
for sign, side in ((-1, "L"), (1, "R")):
    ear(side, sign)
    sphere("Eye." + side, (sign * 0.13, -0.208, 1.275), (0.076, 0.034, 0.052), eye)
    sphere("Pupil." + side, (sign * 0.13, -0.238, 1.275), (0.017, 0.012, 0.038), pupil)
    brow = sphere("Brow." + side, (sign * 0.13, -0.205, 1.335), (0.085, 0.035, 0.026), skin)
    brow.rotation_euler[1] = sign * math.radians(12)
    sphere("Tusk." + side, (sign * 0.12, -0.273, 1.10), (0.023, 0.025, 0.05), tooth)
    sphere("UpperArm." + side, (sign * 0.32, 0, 0.78), (0.105, 0.105, 0.23), tunic)
    sphere("Forearm." + side, (sign * 0.38, -0.02, 0.53), (0.085, 0.085, 0.18), skin)
    sphere("Hand." + side, (sign * 0.39, -0.03, 0.36), (0.095, 0.075, 0.10), skin)
    sphere("Leg." + side, (sign * 0.14, 0, 0.30), (0.105, 0.11, 0.22), leather)
    sphere("Foot." + side, (sign * 0.15, -0.07, 0.08), (0.12, 0.19, 0.08), skin)
    box("Wrap." + side, (sign * 0.38, -0.025, 0.56), (0.17, 0.17, 0.055), linen, 0.015)

bpy.ops.object.select_all(action="SELECT")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=OUTPUT_BLEND)
bpy.ops.export_scene.gltf(filepath=OUTPUT_GLB, export_format="GLB", use_selection=True)
print(f"Created {OUTPUT_BLEND}")
print(f"Created {OUTPUT_GLB}")
