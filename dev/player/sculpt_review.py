"""Check isolated sculpt from front and side, independent of the wearable meshes."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from studio import stage, render, clear, paint, bpy
from portrait import face
clear()
skin=paint('Skin',(.447,.183,.088))
face(skin)
stage()
render("study",(.0,-.019,1.707),(.27,-1,.014),.30,590,630)
render("study_side",(.0,-.019,1.707),(.96,-.54,.01),.30,490,495)
