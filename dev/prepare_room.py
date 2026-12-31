"""Make a seamless stereo room bed from the original Sound take."""
from pathlib import Path
import sys, wave
import numpy as np
base=Path(__file__).resolve().parents[1]
with wave.open(sys.argv[1],"rb") as f:
    fs=f.getframerate()
    assert f.getnchannels()==2 and f.getsampwidth()==2 and fs==48000
    data=np.frombuffer(f.readframes(f.getnframes()),'<i2').reshape(-1,2)/32768.
# Crossfade the ends, with equal power throughout the wrap.
k=int(2.4*fs)
t=np.linspace(0,np.pi/2,k)[:,None]
data[:k]=data[-k:]*np.cos(t)+data[:k]*np.sin(t)
data=data[:-k]
# Tuck individual voices into the crowd. The EQ is circular to preserve the seam.
data=data+.54*np.roll(data[:,::-1],int(13.79*fs),axis=0)
freq=np.fft.rfftfreq(len(data),1/fs)
eq=1/np.sqrt((1+(105/np.maximum(1,freq))**4)*(1+(freq/2750)**6))
data=np.fft.irfft(np.fft.rfft(data,axis=0)*eq[:,None],axis=0)
# Smooth the gain around the handful of nearby transients.
def rms(x):return np.sqrt(np.mean(x*x))
block=480
power=np.mean(data.reshape(-1,2*block)**2,axis=1)
average=sum(np.roll(power,i) for i in range(-6,7))/13
gain=np.minimum(1,(np.median(average)*1.45/average)**.46)
data*=np.interp(np.arange(len(data))/block,np.arange(len(gain))+.5,gain,period=len(gain))[:,None]
data=.34*np.tanh(data*.04/rms(data)/.34)
with wave.open(str(base/'art/crowd.wav'),'wb') as f:
    f.setparams((2,2,fs,0,'NONE','none'))
    f.writeframes(np.int16(np.round(data*32767)).tobytes())
print('Duration, rms dB, peak dB, wrap jump',len(data)/fs,20*np.log10(rms(data)),20*np.log10(abs(data).max()),max(abs(data[0]-data[-1])))

