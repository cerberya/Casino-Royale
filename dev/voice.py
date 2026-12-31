"""Prepare compact game calls from the private 48 kHz session WAVs in dev."""
from pathlib import Path
import numpy as np
import wave
def read(name):
    with wave.open("dev/"+name) as w:
        assert w.getframerate()==48000 and w.getnchannels()==2
        return np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2).mean(axis=1)
def trim(x):
    rms=np.sqrt((x[:len(x)//480*480].reshape(-1,480)**2).mean(axis=1))
    nz=np.flatnonzero(rms>42)
    y=x[max(0,nz[0]-6)*480:(nz[-1]+9)*480].copy()
    assert len(y)>12000
    return y
def fade(x):
    x=x.copy()
    x[:720]*=np.linspace(0,1,720)
    x[-720:]*=np.linspace(1,0,720)
    return x
def cut(x,a,b):
    return fade(x[round(a*48000):round(b*48000)])
def write(path,x):
    with wave.open(str(path),'wb') as w:
        w.setparams((1,2,24000,0,'NONE',''))
        w.writeframes(x.reshape(-1,2).mean(axis=1).astype('<i2').tobytes())
parts={}
for name,rows in [["music-57s-ae1455a8feef.wav",[["welcome",5.3],["yourturn",1.55],["deal",2.4],["seat0",1.39],["seat1",1.39],["seat2",1.39],["seat3",1.39],["seat4",1.39],["seat5",1.39],["seat6",1.39],["seat7",1.39],["fold",1.28],["check",1.27],["call",1.22],["bet",1.09],["raise",1.35],["allin",1.43],["sb",1.85],["bb",1.75],["wins",1.5],["split",1.54],["flop",1.6],["turn",1.59],["river",1.56],["show",1.4],["rank0",1.55],["rank1",1.55],["rank2",1.55],["rank3",1.9],["rank4",1.55],["rank5",1.55],["rank6",1.55],["rank7",1.9],["rank8",1.55],["rank9",1.55]]],["music-103.6s-50a2538d9b75.wav",[["chat",4.6],["join",2.1],["dismiss",2.1],["wait",3.1],["usd50",1.57],["usd100",1.93],["usd150",2.65],["usd200",1.93],["usd250",2.65],["usd300",1.93],["usd400",1.93],["usd500",1.93],["usd600",1.93],["usd750",2.65],["usd800",1.93],["usd1000",1.93],["usd1500",2.65],["usd2000",1.93],["usd2500",2.65],["usd3000",1.93],["usd4000",1.93],["usd5000",1.93],["usd7500",2.65],["usd10000",1.93],["usd15000",2.45],["usd20000",1.93],["usd30000",1.93],["usd40000",1.93],["usd60000",1.93],["usd80000",1.93],["n1",1.02],["n2",1.02],["n3",1.02],["n4",1.02],["n5",1.02],["n6",1.02],["n7",1.02],["n8",1.02],["n9",1.02],["n10",1.02],["n11",1.24],["n12",1.24],["n13",1.24],["n14",1.24],["n15",1.24],["n16",1.24],["n17",1.24],["n18",1.24],["n19",1.24],["n20",1.24],["n30",1.24],["n40",1.24],["n50",1.24],["n60",1.24],["n70",1.24],["n80",1.24],["n90",1.24],["hundred",1.18],["thousand",1.23],["and",0.91],["dollar",1.18],["dollars",1.22]]]]:
    x=read(name)
    t=0
    for key,d in rows:
        parts[key]=cut(x,t,t+d)
        t+=d
# Use the straight and flush from the same session for a crisp straight flush.
parts['rank8']=np.concatenate([cut(parts['rank4'],.376,1.31),cut(parts['rank8'],.659,1.48)])
mix={}
for k,part in parts.items():
    x=fade(trim(part))
    rate=.91 if k=='join' else (.94 if k.startswith('n') or k in ['and','dollar','dollars','hundred','thousand'] else 1.)
    if rate!=1:
        x=np.interp(np.arange(0,len(x),rate),np.arange(len(x)),x)
        x=x[:len(x)//2*2]
    x*=min(17700/max(abs(x)),3190/np.sqrt(np.mean(x*x)))
    x=x*.88+np.pad(x[:-640],(640,0))*.12
    mix[k]=x
    write(Path("art")/("isla_"+k+".wav"),x)
write('dev/calls.wav',np.concatenate([mix[k] for k in 'seat0 bet usd250 seat4 raise usd15000 rank8 chat join seat7 raise n3 hundred and n30 n3 dollars allin'.split()]))
