"""Prepare four takes for hard flooring and the carpeted rooms."""
from pathlib import Path
import wave
import numpy as np

root = Path(__file__).resolve().parent.parent

def write(path,signal):
    with wave.open(str(path), 'wb') as out:
        out.setparams((1,2,24000,0,'NONE',''))
        out.writeframes((signal*32767).astype('<i2').tobytes())

with wave.open(str(root/'dev/music-7s-96059dce1293.wav')) as src:
    x = np.frombuffer(src.readframes(src.getnframes()),'<i2').reshape(-1,2).mean(axis=1)
demo = []
for floor, cutoff in [('stone',5500),('rug',1150)]:
    for i,t in enumerate([.477,2.137,4.055,5.896]):
        start=round(t*48000)
        v=x[start:start+16800]
        f=np.fft.rfftfreq(len(v),1/48000)
        response=(1-np.exp(-(f/68)**2))/(1+(f/cutoff)**3)
        v=np.fft.irfft(np.fft.rfft(v)*response)[::2]
        v[:180]*=np.linspace(0,1,180)
        v[4600:]*=np.linspace(1,0,len(v)-4600)**2
        gain=min(.32/abs(v).max(),.052/np.std(v[:3000]))
        v*=gain*(.81 if floor=='rug' else 1.)
        write(root/'art'/f'{floor}_step{i}.wav',v)
        demo.extend((v,np.zeros(2400)))
write(root/'dev/footsteps-test.wav',np.concatenate(demo))
