"""Render the V1 story backdrops with Blender: blender -b -t 8 -P assets/render_v1_story_sets.py."""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector

OUTPUT = Path(__file__).resolve().parents[1] / "godot/assets/story-sets"
rng = random.Random(233)


def material(name, color, roughness=0.65, grain=False, emission=0):
    result = bpy.data.materials.new(name)
    result.diffuse_color = (*color, 1)
    result.use_nodes = True
    nodes = result.node_tree.nodes
    shader = nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Roughness"].default_value = roughness
    if emission:
        shader.inputs["Emission Color"].default_value = (*color, 1)
        shader.inputs["Emission Strength"].default_value = emission
    if grain:
        noise = nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = 35
        coords = nodes.new("ShaderNodeTexCoord")
        result.node_tree.links.new(coords.outputs["Generated"], noise.inputs["Vector"])
        ramp = nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].color = (*(v * 0.56 for v in color), 1)
        ramp.color_ramp.elements[1].color = (*(min(1, v * 1.22) for v in color), 1)
        result.node_tree.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
        result.node_tree.links.new(ramp.outputs["Color"], shader.inputs["Base Color"])
    return result


def attach(name, finish):
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(finish)
    return obj


def box(name, position, dimensions, finish, bevel=0.018, rotation=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=position)
    obj = attach(name, finish)
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler.z = rotation
    if bevel:
        modifier = obj.modifiers.new("Rounded edges", "BEVEL")
        modifier.width = bevel
        modifier.segments = 2
        obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
    return obj


def cylinder(name, position, radius, depth, finish, top=None):
    bpy.ops.mesh.primitive_cone_add(
        vertices=32, radius1=radius, radius2=radius if top is None else top,
        depth=depth, location=position,
    )
    obj = attach(name, finish)
    for polygon in obj.data.polygons:
        polygon.use_smooth = len(polygon.vertices) == 4
    return obj


def globe(name, position, size, finish):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, location=position)
    obj = attach(name, finish)
    obj.scale = size
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    return obj


def light(name, position, power, color, size=3.0, target=(0, 0, 0.9)):
    data = bpy.data.lights.new(name, "AREA")
    data.energy, data.color, data.size = power, color, size
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.location = position
    obj.rotation_euler = (Vector(target)-obj.location).to_track_quat("-Z", "Y").to_euler()


def start(dusk=False):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    scene = bpy.context.scene
    scene.world.color = (0.12, 0.13, 0.18)
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 12
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = 512, 240
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    light("Window fill", (-3.5,-0.4,3.7), 380 if dusk else 670, (0.58,0.73,1.0), 4.2)
    light("Warm interior", (3.0,-1.1,3.4), 320 if dusk else 590, (1.0,0.72,0.48), 3.2)


def camera(position, focus, lens):
    bpy.ops.object.camera_add(location=position)
    obj = bpy.context.object
    obj.rotation_euler = (Vector(focus)-obj.location).to_track_quat("-Z", "Y").to_euler()
    obj.data.lens = lens
    bpy.context.scene.camera = obj


wood = material("Varnished oak", (0.27,0.11,0.052), grain=True)
dark = material("Walnut", (0.095,0.043,0.028), grain=True)
wall = material("Warm plaster", (0.39,0.27,0.23), grain=True)
paper = material("Cream paper", (0.69,0.57,0.40))
notes = material("Ink on paper", (0.13,0.105,0.085))
brass = material("Aged brass", (0.53,0.30,0.09), 0.32, grain=True)
blue = material("Painted petrol blue", (0.061,0.14,0.20), grain=True)
saffron = material("Window glow", (0.91,0.48,0.16), emission=1.7)
sky_night = material("Twilight sky", (0.16,0.26,0.43), emission=0.42)
sky_day = material("Morning sky", (0.38,0.55,0.69), emission=0.40)
felt = material("Dusty blue fabric", (0.15,0.24,0.25), grain=True)
covers = [material(f"Cloth {i}", color, grain=True) for i,color in enumerate([
    (0.37,0.105,0.09),(0.51,0.33,0.12),(0.14,0.28,0.32),(0.16,0.25,0.17),
    (0.29,0.15,0.27),(0.43,0.32,0.22)
])]


def room(dusk=False, window_x=-1.9):
    box("Continuous hardwood subfloor", (0,.65,-.15), (9,8,.16), dark)
    for row in range(15):
        for col in range(5):
            box("Offset floorboard", (-4+col*1.85+(row%2)*0.38,-3.1+row*.46,-.065),
                (1.83,.448,.115), wood if (row+col)%4 else dark, .006)
    box("Right plaster wall", (4.18,1.4,1.75), (.16,7.0,3.5), wall)
    box("Left plaster wall", (-4.30,1.4,1.75), (.18,7.0,3.5), wall)
    for x, width in [(-3.82,1.35),(1.72,5.0)]:
        box("Back plaster wall", (x,3.72,1.78), (width,.14,3.55), wall)
    box("Wall below window", (window_x,3.72,.50), (2.42,.15,1.0), wall)
    box("Wall above window", (window_x,3.72,3.08), (2.42,.15,.9), wall)
    box("Sky beyond window", (window_x,5.0,2.0), (6.4,.07,4), sky_night if dusk else sky_day)
    for i in range(11):
        x=window_x-2.6+i*.49
        height=.28+rng.random()*1.28
        box("Neighboring apartment", (x,4.77,height*.5), (.39,.2,height), blue if i%3 else dark)
        for z in range(1,int(height/.16)):
            for dx in [-.105,.105]:
                if rng.random()>.23:
                    box("Apartment window", (x+dx,4.663,z*.16), (.063,.01,.048), saffron if dusk else paper, 0)
    for x in [window_x-1.19,window_x,window_x+1.19]:
        box("Window mullion", (x,3.61,1.79), (.07,.13,1.6), dark)
    for z in [1.0,1.77,2.59]:
        box("Window rail", (window_x,3.61,z), (2.46,.14,.07), dark)
    box("Deep window sill", (window_x,3.55,.99), (2.61,.34,.12), wood)
    for i in range(12):
        angle=i*.15
        x=window_x-.87+i*.085
        cylinder("Curtain fold", (x-.24,3.44+math.cos(angle)*.062,1.87), .075, 1.48, felt)
    box("Skirting", (0,3.6,.12), (8.25,.08,.16), dark)
    box("Left skirting", (-4.17,1.35,.12), (.08,6.9,.16), dark)
    box("Calendar frame", (-4.16,2.47,1.85), (.055,.53,.68), dark,.022)
    box("Calendar page", (-4.123,2.47,1.84), (.031,.46,.58), paper,.010)
    box("Calendar header", (-4.101,2.47,2.037), (.011,.46,.090), covers[0],.004)
    for row in range(4):
        for day in range(7):
            box("Calendar date marks", (-4.103,2.278+day*.064,1.928-row*.075), (.01,.024,.021), notes,.002)


def table(x, y, width=2.8, length=1.12):
    box("Table top", (x,y,1.02), (width,length,.115), wood, .055)
    for dx in [-width*.42,width*.42]:
        for dy in [-length*.38,length*.38]:
            box("Tapered table leg", (x+dx,y+dy,.48), (.12,.12,1.0), dark, .034)


def lamp(x, y, floor=1.08):
    cylinder("Lamp base", (x,y,floor+.025), .16, .05, brass)
    cylinder("Lamp stem", (x,y,floor+.24), .023, .45, brass)
    cylinder("Amber cloth shade", (x,y,floor+.51), .27, .25, saffron, .13)
    light("Light around lamp", (x,y-.19,floor+.42), 115, (1,.69,.33), .48, (x-.2,y-.2,floor))


def book(x,y,z,width=.29,depth=.4,angle=0,finish=None):
    finish = finish or covers[0]
    box("Bound cover", (x,y,z), (width,depth,.069), finish, .018, angle)
    box("Paper block", (x,y,z+.014), (width*.88,depth*.91,.052), paper, .012, angle)
    box("Top cloth cover", (x,y,z+.044), (width,depth,.027), finish, .010, angle)


def open_book(x,y,z):
    for side in [-1,1]:
        page = box("Open book page", (x+side*.16,y,z), (.32,.44,.035), paper, .014)
        page.rotation_euler.y = side*-.15
        for line in range(7):
            box("Typeset lines", (x+side*.16,y-.145+line*.041,z+.023), (.21-(line%3)*.018,.006,.004), notes,.002)
    box("Book crease", (x,y,z-.014), (.018,.43,.025), dark, .007)


def bookcase(x):
    box("Bookcase back", (x,3.30,1.42), (2.56,.1,2.8), dark)
    for side in [-1,1]:
        box("Rounded upright", (x+side*1.27,3.0,1.42), (.11,.66,2.8), wood)
    for shelf in [.15,.82,1.49,2.16,2.80]:
        box("Shelf front", (x,2.99,shelf), (2.66,.65,.095), wood)
    for shelf in [.82,1.49,2.16]:
        cursor=x-1.15
        while cursor<x+.98:
            width=.075+rng.random()*.085
            height=.28+rng.random()*.21
            finish=rng.choice(covers)
            box("Cloth spine", (cursor,2.81,shelf+.05+height*.5), (width,.29,height), finish,.009)
            box("Spine title", (cursor,2.656,shelf+height*.72), (width*.62,.006,.024), paper,.002)
            cursor+=width+.018+rng.random()*.045
    for i in range(4):
        book(x-.65+i*.40,2.97,.24,.34,.40,.08*i,covers[i])


def family_room(budget=False):
    start(dusk=budget)
    room(dusk=budget)
    table(.45,.25,2.98,1.33)
    lamp(1.19,.59)
    bookcase(2.43)
    if budget:
        for index, (x,y,rotation) in enumerate([(-.38,.12,.15),(.08,.23,-.26),(.48,-.16,.28)]):
            box("Household envelope", (x,y,1.087+index*.002), (.51,.26,.024), paper,.007,rotation)
            box("Pencil mark", (x+.03,y-.038,1.103+index*.002), (.28,.01,.004), notes, .001,rotation)
        for i in range(5):
            cylinder("Loose coins", (-.98+.073*i,.40,1.086), .031,.012,brass)
        receiver = globe("Telephone receiver", (1.51,.19,1.21), (.24,.084,.062), blue)
        receiver.rotation_euler.z = -.26
        box("Telephone base", (1.51,.19,1.147), (.41,.31,.11), blue,.055)
        for row in range(3):
            for col in range(3):
                box("Telephone key", (1.40+col*.06,.054+row*.039,1.206),(.038,.025,.015),paper,.006)
        camera((3.4,-5.3,2.55),(.0,.65,1.24),43)
    else:
        open_book(-.5,.00,1.104)
        book(.08,.33,1.13,.35,.39,-.19,covers[3])
        globe("Cushion", (-1.82,1.11,.34), (.56,.45,.15), felt)
        camera((3.6,-5.7,2.8),(.01,.68,1.34),44)


def library():
    start()
    room()
    bookcase(-.08)
    bookcase(2.66)
    table(.43,-.1,3.32,1.49)
    open_book(-.08,-.285,1.111)
    lamp(1.45,.24)
    for i in range(4):
        book(.57,.14,1.112+.073*i,.42,.38,.20+i*.12,covers[i])
    cylinder("Tea cup", (-.64,.03,1.17), .082,.16,blue,.105)
    globe("Tea surface", (-.64,.03,1.242), (.090,.090,.009), dark)
    camera((.2,-4.65,2.35),(.53,1.12,1.39),37)


def classroom():
    start()
    room()
    board = material("Chalkboard", (0.073,0.17,0.143), grain=True)
    box("Board surround", (1.44,3.47,2.05), (3.4,.16,1.42), dark,.054)
    box("Bottle green chalk surface", (1.44,3.37,2.05), (3.17,.055,1.23), board,.01)
    for line in range(3):
        box("Chalk trace", (.66+line*.41,3.335,2.26-line*.14), (.53,.008,.013), paper,.003)
    box("Chalk tray", (1.43,3.27,1.39), (3.05,.28,.055), wood,.015)
    box("Felt eraser", (1.96,3.21,1.45), (.23,.11,.09), dark,.035)
    for y in [-.32,1.31,2.60]:
        for x in [-2.62,-.74,1.18,2.84]:
            desk_height=.76
            box("Desk", (x,y,desk_height), (.94,.64,.082), wood,.04)
            for dx in [-.37,.37]:
                for dy in [-.22,.22]:
                    cylinder("Steel desk leg", (x+dx,y+dy,desk_height*.45), .025,.68,blue)
            box("Chair seat", (x,y-.62,.46), (.50,.43,.06), wood,.034)
            box("Chair back", (x,y-.82,.70), (.48,.048,.28), wood,.040)
            for dx in [-.18,.18]:
                cylinder("Steel chair leg", (x+dx,y-.66,.22), .025,.45,blue)
            if rng.random()>.32:
                book(x-.17,y,desk_height+.052,.28,.24,.15,covers[rng.randrange(len(covers))])
    camera((3.25,-5.8,2.72),(.1,1.58,1.55),41)


def door(opened=False):
    start(dusk=True)
    bricks = [material("Corridor brick", col, grain=True) for col in [
        (.15,.139,.163),(.18,.156,.17),(.22,.184,.177),(.192,.192,.203)
    ]]
    box("Corridor floor", (0,0,-.08), (9,8,.16), dark)
    for row in range(12):
        for col in range(19):
            x = -4.6+col*.49+(row%2)*.245
            z = .14+row*.275
            if abs(x) < .80 and z < 2.40:
                continue
            box("Corridor brick", (x,1.00,z), (.475,.12,.253), rng.choice(bricks),.017)
    for x in [-.72,.72]:
        box("Blue jamb", (x,.93,1.19), (.13,.30,2.38), blue,.027)
    box("Lintel", (0,.93,2.36), (1.58,.30,.17), blue,.026)
    box("Door sill", (0,.72,.055), (1.69,.64,.11), dark)
    if opened:
        light("Lit new room", (0,1.61,1.75), 310, (1,.64,.31), 1.5, (0,.4,.25))
        box("Warm wall inside", (0,2.18,1.17), (1.41,.1,2.34), material("Warm paint", (.66,.39,.16), emission=.19))
        box("Hall floor", (0,1.53,-.024), (1.38,1.34,.05), wood)
    leaf_x = -.40 if opened else 0.0
    turn = math.radians(-56) if opened else 0
    hinge = Vector((-.66, .82, 0))
    leaf = box("Blue apartment door", (leaf_x,.79,1.18), (1.29,.105,2.22), blue,.052,turn)
    if opened:
        leaf.location.x = hinge.x+.65*math.cos(turn)
        leaf.location.y = hinge.y+.65*math.sin(turn)
    for z in [0.52,1.66]:
        local = Vector((0,-.065,0))
        p = leaf.location + leaf.rotation_euler.to_matrix()@local
        box("Raised door panel", (p.x,p.y,z), (1.01,.04,.70), blue,.024,turn)
    p=leaf.location+leaf.rotation_euler.to_matrix()@Vector((.46,-.13,-.11))
    globe("Brass door knob",p,(.073,.057,.051),brass)
    for x,y,z,scale in [(1.48,.39,.22,1.0),(1.80,.63,.54,.73)]:
        box("Moving carton",(x,y,z),(.67*scale,.54*scale,.44*scale),paper,.019)
        box("Parcel tape",(x,y,z+.223*scale),(.082*scale,.50*scale,.012),brass,.004)
    light("Ceiling stair lamp", (-2.2,-.25,2.9), 145, (1,.72,.40),.6,(-1,.4,1))
    camera((.8,-4.35,1.82),(0,.84,1.17),42)


OUTPUT.mkdir(parents=True, exist_ok=True)
selected = set(sys.argv[sys.argv.index("--")+1:]) if "--" in sys.argv else set()
for name, draw in {
    "home": family_room,
    "family_budget": lambda: family_room(True),
    "library": library,
    "classroom": classroom,
    "door": door,
    "door_open": lambda: door(True),
}.items():
    if selected and name not in selected:
        continue
    rng.seed(233)
    draw()
    bpy.context.scene.render.filepath = str(OUTPUT / f"{name}.png")
    bpy.ops.render.render(write_still=True)
