"""Prepare Frank's private monologue with a subtle machine resonance."""
from pathlib import Path
from array import array
from math import sin, tau
import wave
root=Path(__file__).resolve().parents[1]
with wave.open(str(root/'dev/frank_memory.wav'),'rb') as source:
    assert source.getparams()[:3]==(2,2,48000)
    data=array('h',source.readframes(source.getnframes()))
mono=[sum(data[i:i+8])/8 for i in range(0,len(data),8)]
peak=max(map(abs,mono))
out=array('h')
for i,s in enumerate(mono):
    t=i/12000
    echo=mono[i-216]*.16 if i>=216 else 0
    fade=max(0.,min(1.,(t-.1)*14.,(13.45-t)*10.))
    out.append(int((s*(.86+.14*sin(72*tau*t))+echo)*26700*fade/peak))
with wave.open(str(root/'art/frank_memory.wav'),'wb') as target:
    target.setparams((1,2,12000,0,'NONE',''))
    target.writeframes(out.tobytes())
