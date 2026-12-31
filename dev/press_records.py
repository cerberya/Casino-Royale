"""Prepare the three original Sound WAVs for the library's mono console."""
import wave, sys, numpy as np
for n,src in enumerate(sys.argv[1:]):
    with wave.open(src,'rb') as f:
        assert f.getparams()[:3]==(2,2,48000)
        x=np.frombuffer(f.readframes(f.getnframes()),'<i2').reshape(-1,2).astype(float).mean(axis=1)/32768
    if n==0: x=x[:59*48000]
    x[:960]*=np.linspace(0,1,960)
    k=int(48000*(.4 if n==0 else 2.25))
    x[-k:]*=np.cos(np.linspace(0,np.pi/2,k))**2
    x*=min(.82/abs(x).max(),.079/(x**2).mean()**.5)
    with wave.open(f'art/record_{n}.wav','wb') as f:
        f.setparams((1,2,48000,0,'NONE','none'))
        f.writeframes(np.int16(np.round(x*32767)).tobytes())
    print(n,len(x)/48000,20*np.log10(abs(x).max()),20*np.log10((x**2).mean()**.5))
