"""Blender build and inspection tools for the Royale player, camera looks down -Z."""
from pathlib import Path
import bpy
import math
from mathutils import Vector, Matrix
import sys
sys.path.insert(0,str(Path(__file__).parent))
from hands import hand
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/"art"/"player"
DEV=Path(__file__).resolve().parent


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def paint(label, rgb, roughness=.6, metal=0):
    mat=bpy.data.materials.new(label)
    mat.diffuse_color=(*rgb,1)
    mat.use_nodes=True
    node=mat.node_tree.nodes.get("Principled BSDF")
    for key,value in [("Base Color",(*rgb,1)),("Roughness",roughness),("Metallic",metal)]:
        node.inputs[key].default_value=value
    return mat


class Armature:
    def __init__(self):
        self.data={}

    def add(self,name,head,tail,parent="",normal=(0,0,1)):
        self.data[name]=(head,tail,parent,normal)

    def bind(self,items):
        data=bpy.data.armatures.new("Royale")
        rig=bpy.data.objects.new("Royale",data)
        bpy.context.collection.objects.link(rig)
        bpy.context.view_layer.objects.active=rig
        rig.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        for name,(a,b,parent,n) in self.data.items():
            j=data.edit_bones.new(name)
            j.head, j.tail=a,b
            j.align_roll(Vector(n))
            if parent:
                j.parent=data.edit_bones[parent]
        bpy.ops.object.mode_set(mode="OBJECT")
        for item in items:
            item.parent=rig
            item.modifiers.new("Deform","ARMATURE").object=rig
        return rig


def export(rig, filename, items=None, vertex_color="MATERIAL"):
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for obj in rig.children if items is None else items:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(filepath=str(filename),export_format="GLB",use_selection=True,
        export_vertex_color=vertex_color,
        export_apply=True,export_all_influences=False,export_animations=False,
        export_yup=True,export_cameras=False,export_lights=False)


def stage():
    scene=bpy.context.scene
    scene.render.engine="CYCLES"
    scene.cycles.samples=6
    scene.cycles.max_bounces=3
    scene.cycles.use_denoising=True
    scene.render.image_settings.file_format="PNG"
    scene.render.resolution_percentage=100
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="AgX - Medium High Contrast"
    scene.view_settings.exposure=-1.18
    world=bpy.data.worlds.new("Studio")
    world.use_nodes=True
    world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.062,.088,.129,1)
    scene.world=world
    for loc,watts,size,color in [
            ((-2,-3,4.1),320,2.3,(1,.84,.70)),
            ((2,-1.6,2.5),205,2.2,(.76,.87,1)),
            ((-.6,2.4,2.8),480,1.7,(1,.86,.68)),
            ((0,0,-2),125,3,(.91,.91,1))]:
        light=bpy.data.lights.new("Softbox","AREA")
        light.energy,light.shape,light.size,light.color=watts,"DISK",size,color
        lamp=bpy.data.objects.new("Softbox",light)
        bpy.context.collection.objects.link(lamp)
        lamp.location=loc
        lamp.rotation_euler=(Vector((0,0,1))-lamp.location).to_track_quat("-Z","Y").to_euler()
    cam=bpy.data.objects.new("Review",bpy.data.cameras.new("Review"))
    scene.camera=cam
    bpy.context.collection.objects.link(cam)
    cam.data.type="ORTHO"


def render(name,center,eye,span,w=900,h=600,up=(0,0,1)):
    scene=bpy.context.scene
    cam=scene.camera
    normal=Vector(eye).normalized()
    right=Vector(up).cross(normal).normalized()
    vert=normal.cross(right)
    cam.matrix_world=Matrix.Translation(Vector(center)+normal*3) @ Matrix([right,vert,normal]).transposed().to_4x4()
    cam.data.ortho_scale=span
    scene.render.resolution_x,scene.render.resolution_y=w,h
    scene.render.filepath=str(DEV/(name+".png"))
    bpy.ops.render.render(write_still=True)


def curl(rig,side,amount):
    for i,digit in enumerate(["Index","Middle","Ring","Little","Thumb"]):
        parts = ["Base","Proximal","Middle","Distal"] if i!=4 else ["Base","Proximal","Distal"]
        angles=[.065,.35,.39,.195] if i!=4 else [.33,.41,.26]
        for j,part in enumerate(parts):
            p=rig.pose.bones[side+digit+part]
            p.rotation_mode='XYZ'
            p.rotation_euler.x=-angles[j]*amount[i]
            if i==4 and j==0:
                from mathutils import Quaternion
                a=amount[i]
                sign=1 if side=='Left' else -1
                p.rotation_mode='QUATERNION'
                p.rotation_quaternion=Quaternion((1,0,0),-.33*a) @ Quaternion((0,0,1),-.25*sign*a) @ Quaternion((0,1,0),.67*sign*a)
    bpy.context.view_layer.update()


if __name__=="__main__":
    clear()
    skin=paint("Skin",(.57,.274,.155))
    nail=paint("Nails",(.69,.365,.264),.39)
    arms=Armature()
    meshes=[]
    for side,s in [("Left",1),("Right",-1)]:
        def xyz(u,v,w):
            return Vector((s*(.10+.001*u),.001*v,1+.001*w))
        arms.add(side+"Forearm",xyz(-80,0,0),xyz(0,0,0))
        meshes.append(hand(side,xyz,skin,nail,arms.add))
    rig=arms.bind(meshes)
    export(rig,DEV/"hands.glb")
    stage()
    render("dorsal",(.18,-.012,1),(.07,-.23,1),.257,900,620,(0,1,0))
    render("palmar",(-.18,-.012,1),(-.07,-.24,-1),.257,900,620,(0,1,0))
    curl(rig,"Left",[.4,1.9,2.5,2.7,.67])
    render("bend",(.18,-.012,.97),(1,.65,1.1),.259,900,620)
