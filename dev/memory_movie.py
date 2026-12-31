"""Run Blender in background after dev/memory_views.gd -- --film at 1280x720."""
import bpy
import wave
from pathlib import Path
root=Path(__file__).resolve().parents[1]
frames=root/'dev/memory_frames'
s=bpy.context.scene
s.view_settings.view_transform='Standard'
s.frame_start=1
s.frame_end=512
r=s.render
r.resolution_x=1280
r.resolution_y=720
r.resolution_percentage=100
r.fps=24
r.image_settings.media_type='VIDEO'
r.image_settings.file_format='FFMPEG'
r.ffmpeg.format='MPEG4'
r.ffmpeg.codec='H264'
r.ffmpeg.constant_rate_factor='HIGH'
r.ffmpeg.audio_codec='AAC'
r.filepath=str(root/'previews/Frank - The War II.mp4')
seq=s.sequence_editor_create().strips
strip=seq.new_image('The War',str(frames/'0000.jpg'),1,1)
for i in range(1,512):
    strip.elements.append(f'{i:04}.jpg')
strip.frame_final_duration=512
seq.new_sound('Frank',str(root/'art/frank_memory.wav'),2,1+round(5.4*24))
seq.new_sound('Piano',str(root/'art/frank_piano.wav'),6,1)
seq.new_sound('Rain, tumbler and flick',str(root/'art/frank_room.wav'),3,1)
path=str(frames/'breath_timed.wav')
with wave.open(str(frames/'breath.wav'),'rb') as src, wave.open(path,'wb') as dst:
    dst.setparams(src.getparams())
    dst.setframerate(round(src.getframerate()*.8))
    dst.writeframes(src.readframes(src.getnframes()))
cue=seq.new_sound('Draw',path,4,1+round(3.9*24))
cue.volume=10**(-15/20)
bpy.ops.render.render(animation=True)
