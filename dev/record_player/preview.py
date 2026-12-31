"""Encode 240 Godot frames from record_player_views.gd -- --film in Blender 5.1."""
import bpy, sys
from pathlib import Path
out=Path(__file__).resolve().parent
base=Path(sys.argv[sys.argv.index('--')+1]).resolve() if '--' in sys.argv else out
images=sorted((base/'frames').glob('*.jpg'))
assert len(images)==240
scene=bpy.context.scene
r=scene.render
r.resolution_x,r.resolution_y,r.resolution_percentage=1440,810,100
r.fps=24
scene.frame_start,scene.frame_end=1,len(images)
scene.view_settings.view_transform='Standard'
seq=scene.sequence_editor_create()
strip=seq.strips.new_image('Hotel suite',str(images[0]),1,1)
for p in images[1:]:strip.elements.append(p.name)
strip.frame_final_duration=len(images)
r.use_sequencer=True
r.image_settings.media_type='VIDEO'
r.image_settings.file_format='FFMPEG'
r.ffmpeg.format='MPEG4'
r.ffmpeg.codec='H264'
r.ffmpeg.constant_rate_factor='HIGH'
r.ffmpeg.audio_codec='NONE'
r.filepath=str(out/'Royale-Records.mp4')
bpy.ops.render.render(animation=True)
