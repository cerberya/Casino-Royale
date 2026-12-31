"""Prepare the original piano cue with dialogue dips and a silent tail."""
from pathlib import Path
from array import array
import wave
root=Path(__file__).resolve().parents[1]
with wave.open(str(root/'dev/piano.wav'),'rb') as src:
    assert src.getparams()[:3]==(2,2,48000)
    pcm=array('h',src.readframes(src.getnframes()))
assert len(pcm)==2044800

def ramp(t,a,b):
    x=min(1,max(0,(t-a)/(b-a)))
    return x*x*(3-2*x)

out=array('h')
for i in range(0,len(pcm),4):
    t=i/96000
    gain=4.2-2.55*(ramp(t,4.1,5.43)-ramp(t,18.35,19.0))
    gain*=1-.85*(ramp(t,11.45,12.25)-ramp(t,13.28,13.9))
    gain*=ramp(t,0,.09)*(1-ramp(t,19.65,21.17))
    for ch in (0,1):
        out.append(round((pcm[i+ch]+pcm[i+2+ch])*.5*gain))
with wave.open(str(root/'art/frank_piano.wav'),'wb') as dst:
    dst.setparams((2,2,24000,0,'NONE',''))
    dst.writeframes(out.tobytes())
