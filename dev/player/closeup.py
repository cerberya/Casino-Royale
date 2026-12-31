"""Three views of the portrait sculpt, with shared lighting and scale."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import DEV, clear, stage, render, paint, bpy
from portrait import face, shade_eyes
from math import radians

clear()
skin=paint("Skin",(.447,.183,.088),.61)
original=face(skin)
shade_eyes(original)
for index,angle in enumerate([0,38,88]):
    head=original if index==0 else original.copy()
    if index: bpy.context.collection.objects.link(head)
    head.rotation_euler.z=radians(-angle)
    head.location.x=(index-1)*.24+(.012 if index else 0.)
stage()
scene=bpy.context.scene
scene.cycles.samples=18
scene.view_settings.exposure=-1.04
render("portrait",(0,0,1.713),(0,-1,.018),.723,1776,694)
