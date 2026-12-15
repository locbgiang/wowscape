"""Build Sunwake's working residents. Run in Blender with --background --python."""
import bpy
import math
from pathlib import Path
from mathutils import Vector

out = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
materials = {}


def pigment(hex_code):
    if hex_code not in materials:
        m = bpy.data.materials.new(hex_code)
        rgb = [int(hex_code[i:i+2], 16)/255 for i in (0, 2, 4)]
        m.diffuse_color = [pow(c, 2.2) for c in rgb] + [1]
        m.roughness = 0.85
        m.use_nodes = True
        shader = m.node_tree.nodes.get("Principled BSDF")
        shader.inputs["Base Color"].default_value = m.diffuse_color
        shader.inputs["Roughness"].default_value = 0.85
        materials[hex_code] = m
    return materials[hex_code]


def group(name, parent=None, origin=(0, 0, 0)):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    node.location = origin
    return node


def build(parent, title, origin=(0, 0, 0)):
    # Batch the shapes of each moving part, retaining the actual joint pivot.
    global verts, faces, paints, pivot, owner, part
    verts, faces, paints = [], [], []
    pivot, owner, part = Vector(origin), parent, title


def finish():
    mesh = bpy.data.meshes.new(part)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(part, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = owner
    obj.location = pivot
    colors = list(dict.fromkeys(paints))
    for col in colors:
        mesh.materials.append(pigment(col))
    for poly, paint in zip(mesh.polygons, paints):
        poly.material_index = colors.index(paint)
    return obj


def loft(color, rows, sides=14):
    first = len(verts)
    for z, w, d, x, y in rows:
        for i in range(sides):
            a = 2*math.pi*i/sides
            verts.append(Vector((x+w*math.cos(a), y+d*math.sin(a), z))-pivot)
    faces.append(tuple(reversed(range(first, first+sides))))
    for j in range(len(rows)-1):
        for i in range(sides):
            a = first + sides*j
            b, c = a+i, a+(i+1)%sides
            faces.append((b, c, c+sides, b+sides))
    faces.append(tuple(range(len(verts)-sides, len(verts))))
    paints.extend([color]*((len(rows)-1)*sides+2))


def oval(color, x, y, z, w, d, h):
    rows = []
    for i in range(9):
        angle = (i/8-.5)*3.12
        rows.append((z+h*math.sin(angle), w*math.cos(angle), d*math.cos(angle), x, y))
    loft(color, rows)


def band(color, z, w, d, h, x=0, y=0):
    loft(color, [(z,w,d,x,y), (z+h,w,d,x,y)])


ink, gold, ivory, boots = '222135', 'ffbc51', 'ffe2ae', '512e32'
people = [
    # Name, costume, accent, complexion, hair
    ('Aster', '12475b','1e9c93','ac6140','2c192b'),
    ('Pip', '3f6667','dd5236','e69a69','833924'),
    ('Vesper','493071','8f5bba','915345','ddd1fd'),
    ('Bram','52312b','ba4c2c','bd6942','35232b'),
    ('Maris','733051','388575','d1855b','673438'),
]
for name, coat, trim, skin, hair in people:
    root = group(name)
    build(root, name+'Body')
    for s in (-1,1):
        band(ink, .12,.125,.13,.66, s*.143)
        oval(boots,s*.143,-.046,.106,.142,.204,.111)
        band(boots,.12,.14,.141,.25,s*.143)
        band(gold,.33,.144,.146,.024,s*.143)
    bottom = .23 if name in ('Vesper','Maris') else .566
    loft(coat, [(bottom,.37,.227,0,0),(.84,.257,.179,0,0),
                (1.22,.328,.194,0,0),(1.338,.308,.155,0,0),(1.414,.096,.095,0,0)])
    band(gold,bottom+.022,.371,.228,.029)
    band(boots,.81,.286,.2,.119)
    oval(gold,0,-.205,.87,.084,.021,.064)
    band(skin,1.34,.105,.095,.2)
    if name in ('Maris','Bram'):
        loft('9e532c' if name=='Bram' else ivory, [(.54,.298,.068,0,-.171),(.9,.215,.047,0,-.177),
                                                    (1.26,.165,.042,0,-.176)])
        for s in (-1,1):
            band(boots,1.21,.034,.023,.166,s*.143,-.164)
    else:
        for j in range(4):
            oval(gold,0,-.195,1.02+.064*j,.018,.017,.018)
    oval(trim,0,0,1.326,.371,.21,.105)
    oval(gold,0,-.214,1.311,.06,.027,.062)
    oval('29c7ba',0,-.236,1.31,.032,.02,.034)
    finish()

    build(root,name+'Head',(0,0,1.426))
    oval(skin,0,0,1.655,.235,.2,.274)
    oval(hair,0,.046,1.75,.256,.223,.243)
    oval(skin,0,-.194,1.61,.035,.036,.042)
    for s in (-1,1):
        oval(skin,s*.226,0,1.639,.052,.049,.078)
        oval(gold,s*.24,-.033,1.575,.021,.022,.031)
        oval(ivory,s*.086,-.184,1.67,.046,.017,.033)
        oval(ink,s*.085,-.2,1.672,.022,.012,.031)
        oval('ffffff',s*.083,-.211,1.685,.007,.007,.008)
        oval(hair,s*.092,-.182,1.733,.06,.018,.013)
        oval('8a3937',s*.021,-.177,1.537,.026,.011,.006)
        oval(hair,s*.204,-.057,1.739,.05,.075,.11)
        if name=='Aster':
            # Gold rims around the banker's spectacles
            for j in range(20):
                a=j*math.pi/10
                oval(gold,s*.087+.063*math.cos(a),-.217,1.664+.052*math.sin(a),.011,.007,.01)
    for j in range(5):
        oval(hair,.083*(j-2),-.131,1.825+.018*j,.084,.073,.089)
    if name=='Vesper':
        loft(coat,[(1.861,.486,.425,0,0),(1.907,.49,.432,0,0),(1.962,.254,.24,0,0),
                   (2.256,.155,.14,-.033,0),(2.411,.083,.072,.068,0),(2.38,.008,.008,.279,0)])
        band(gold,1.963,.26,.245,.052)
        oval('6dffe3',.268,0,2.34,.045,.045,.061)
    elif name=='Bram':
        loft(hair,[(1.33,.052,.06,0,-.119),(1.469,.184,.13,0,-.091),(1.581,.224,.114,0,-.092)])
        band(trim,1.79,.262,.229,.084)
        for s in (-1,1):
            oval(hair,.067*s,-.198,1.563,.087,.045,.048)
    elif name=='Pip':
        oval(trim,0,0,1.929,.301,.271,.135)
        band(gold,1.838,.269,.236,.035)
        oval(gold,0,0,2.06,.05,.045,.037)
    else:
        oval(hair,0,.112,1.973,.153,.139,.156)
        band(gold,1.944,.161,.151,.033,0,.105)
        if name=='Maris':
            for i in range(5):
                oval('fff1ca',-.205+.04*math.cos(i*1.257),-.157,1.841+.04*math.sin(i*1.257),.032,.029,.034)
            oval(gold,-.205,-.18,1.841,.024,.019,.029)
    finish()

    for s, label in [(-1,'Left'),(1,'Right')]:
        x = .343*s
        build(root,name+label,(x,0,1.281))
        oval(trim,x,0,1.198,.138,.145,.184)
        band(gold,1.089,.121,.132,.033,x)
        oval(skin,x,-.037,1.029,.091,.104,.133)
        loft(skin if name!='Bram' else boots,[(.936,.076,.085,x,-.375),(1.003,.083,.209,x,-.218),(1.113,.079,.072,x,-.062)])
        oval(skin,x,-.415,.979,.084,.113,.078)
        if s==1 and name=='Aster':
            loft(ivory,[(.84,.008,.007,x,-.52),(1.234,.059,.023,x+.028,-.404),(1.339,.002,.002,x+.06,-.375)],8)
        if s==1 and name=='Bram':
            band(boots,.894,.027,.027,.393,x,-.44)
            loft('33384a',[(1.198,.125,.081,x,-.44),(1.339,.122,.082,x,-.44)],8)
        if s==-1 and name=='Maris':
            band('b86432',.93,.088,.088,.171,x,-.48)
            band(ivory,1.099,.092,.093,.034,x,-.48)
        if s==1 and name=='Pip':
            oval('e54f25',x,-.47,1.046,.083,.082,.083)
        finish()

(out/'source').mkdir(exist_ok=True)
for idx, person in enumerate(people):
    bpy.data.objects[person[0]].location.x = (idx - 2) * 1.6
bpy.ops.wm.save_as_mainfile(filepath=str(out/'source'/'harbor_workers.blend'))
for person in people:
    bpy.data.objects[person[0]].location.x = 0
bpy.ops.export_scene.gltf(filepath=str(out/'harbor_workers.glb'), export_format='GLB', export_animations=False)
