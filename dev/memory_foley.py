"""Frank's room, in seconds. Filtered rain, glass on felt and a finger flick."""
from pathlib import Path
from random import Random
from math import sin, exp, tau
from array import array
import wave

rng=Random(1966)
rate=24000
samples=int(21.3*rate)
sound=[0.]*samples
lo=mid=air=0.
for i in range(samples):
    t=i/rate
    noise=rng.uniform(-1,1)
    lo+=.008*(noise-lo)
    mid+=.11*(noise-mid)
    air+=.4*(mid-air)
    sound[i]=(lo*.059+air*.017+noise*.00087)*(.9+.09*sin(t*1.36)+.08*sin(t*3.02))
# Droplets patter on the sill behind the blinds.
for _ in range(920):
    start=rng.randrange(samples)
    strength=.019*rng.random()**3
    hz=rng.uniform(480,1820)
    for j in range(min(660,samples-start)):
        t=j/rate
        sound[start+j]+=strength*exp(-217*t)*sin(t*tau*hz*(1.+8*t))
for start,hz,volume,decay in [(3.574,144,.104,69),(3.575,1385,.026,11),(3.588,2134,.008,15),(14.838,671,.028,83)]:
    for j in range(rate//2):
        t=j/rate
        sound[round(start*rate)+j]+=volume*sin(t*tau*hz)*exp(-t*decay)*min(1,t*950)
for j in range(3400):
    t=j/rate
    noise=rng.uniform(-1,1)
    mid+=.39*(noise-mid)
    sound[round(14.776*rate)+j]+=mid*(.021*exp(-abs(t-.067)*48)+.106*exp(-abs(t-.064)*420))
data=array('h',(round(32767*s*min(1,i/(rate*.8),(samples-i)/(rate*.68))) for i,s in enumerate(sound)))
with wave.open(str(Path(__file__).resolve().parents[1]/'art/frank_room.wav'),'wb') as dst:
    dst.setparams((1,2,rate,0,'NONE',''))
    dst.writeframes(data.tobytes())
