"""Fit the hands and inspect the removable layers on a local player mannequin."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import clear, stage, render, export, curl, ART, DEV, bpy, Vector
from tailor import attach_hands, skeleton, Fabric, paint, SIDES
from evening import evening, SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE
from math import pi, cos, sin, exp, sqrt
from mathutils import Quaternion


def headpiece(skin):
    eyes=paint("Warm ivory",(.79,.726,.606),.29)
    brown=paint("Umber",(.141,.054,.025),.30)
    pupil=paint("Lashes",(.019,.008,.009),.54)
    glint=paint("Catchlight",(.97,.96,.87),.17)
    lips=paint("Lip",(.455,.133,.091),.64)
    shadow=paint("Fold",(.19,.045,.022),.8)
    ear=paint("Ear",(.415,.143,.089),.65)
    face=Fabric("Face")
    detail=Fabric("Features")
    profile=[(1584,22,-47,32,0),(1589,36,-46,45,0),(1596,45,-39,56,0),
             (1607,58,-24,70,0),(1620,68,-14,84,0),(1634,73,-3,98,0),
             (1647,77,1,97,2),(1653,79,3,98,12),(1659,81,4,98,26),
             (1666,84,5,99,30),(1675,87,6,101,21),(1687,88,7,101,16),
             (1699,87,7,99,14),(1713,86,8,101,10),(1724,86,8,108,5),
             (1737,87,8,109,1),(1751,88,9,108,0),(1770,86,10,105,0),
             (1791,80,12,99,0),(1810,66,13,83,0),(1826,42,13,56,0),
             (1833,21,13,29,0),(1835,5,13,6,0)]
    def sample(z,x):
        for a,b in zip(profile,profile[1:]):
            if a[0]<=z<=b[0]:
                f=(z-a[0])/(b[0]-a[0])
                w,c,d,n=[p+f*(q-p) for p,q in zip(a[1:],b[1:])]
                break
        y=c-d*max(0,1-(x/w)**2)**.405
        y-=n*exp(-(x/(12 if z>=1675 else 15))**2)
        y-=6*exp(-((abs(x)-14)/6)**2-((z-1659)/6)**2)
        y-=6*exp(-((abs(x)-48)/21)**2-((z-1678)/16)**2)
        y-=3*exp(-(x/31)**2-((z-1628)/13)**2)
        return y
    def front(x,z,d=0):
        return x*.001,(sample(z,x)-d)*.001,z*.001
    contour=[]
    for z,w,c,d,n in profile:
        ring=[]
        for j in range(80):
            t=j*2*pi/80
            x=w*sin(t)
            y=sample(z,x) if cos(t)>0 else c-d*cos(t)
            ring.append((x*.001,y*.001,z*.001))
        contour.append(ring)
    face.patch(contour,skin,"Head",True,True)
    face.rings([(1.509,0,.008,.068,.065),(1.545,0,.011,.065,.066),
                (1.588,0,.009,.056,.059),(1.615,0,.011,.054,.061),
                (1.68,0,.011,.065,.075)],skin,"Head",n=24)
    for _,s in SIDES:
        face.dot((s*.086,-.002,1.679),(.017,.02,.033),skin,"Head",16)
        face.dot((s*.094,-.016,1.68),(.008,.006,.021),ear,"Head",12)
        face.dot((s*.09,-.02,1.673),(.007,.006,.011),skin,"Head",12)
        # Arched brows, almond eye openings, irises, upper lids.
        def eye(u,v,lift=0):
            x=s*(34+u*21)
            curve=max(0,1-u*u)
            z=1702+2*u+(11 if v>0 else 7.8)*curve**.72*v
            return front(x,z,(1.3+5.5*curve*(1-v*v))+lift)
        detail.patch([[eye(i/12,v) for i in range(-12,13)] for v in [-1,-.65,-.33,0,.33,.65,1]],
                     eyes,"Head")
        for k,mat in [(1,pupil),(.84,brown),(.54,pupil)]:
            rows=[]
            for r in [.01,.45,.82,1.]:
                ring=[]
                for i in range(24):
                    a=i*pi/12
                    u=-.069+k*r*.395*cos(a)
                    v=.08+r*k*.87*sin(a)
                    ring.append(eye(u,v,1.1-k*.69))
                rows.append(ring)
            detail.patch(rows,mat,"Head",True)
        detail.dot(eye(-.069-.12*s,.38,1.5),(.0022,.0013,.0022),glint,"Head")
        detail.patch([[eye(i/12,v,1.3) for i in range(-12,13)] for v in [.87,1.12]],pupil,"Head")
        detail.patch([[front(s*x,z+w*f,1.6) for x,z,w in [
            (11,1720,4),(16,1721,8),(34,1727+s*1.7,8),(44,1728+s*2,7),
            (56,1726+s*2,5),(65,1721,1)]] for f in [0,.55,1]],pupil,"Head")
        detail.dot(front(10*s,1656,0),(.004,.002,.0027),shadow,"Head")
    for band,material in [((-6,-2,0),lips),((0,2.5,4),lips),((-1.1,.2,1.1),shadow)]:
        rows=[]
        for v in band:
            strip=[]
            for i in range(-14,15):
                t=i/14
                z=1627+5*t*t+1.7*t+v*(1-t*t)
                strip.append(front(t*31,z,(1-t*t)*(3.4-abs(v)*.43)+(.9 if material==shadow else .25)))
            rows.append(strip)
        detail.patch(rows,material,"Head")
    return [face.finish(True),detail.finish()]


def relax(rig):
    for side,s in SIDES:
        # Lower the arms at the shoulders and turn the palms toward the legs.
        arm=rig.pose.bones[side+"UpperArm"]
        arm.rotation_mode="QUATERNION"
        arm.rotation_quaternion=Quaternion((1,0,0),-1.414) @ Quaternion((0,1,0),s*.18)
        elbow=rig.pose.bones[side+"Forearm"]
        elbow.rotation_mode="QUATERNION"
        elbow.rotation_quaternion=Quaternion((0,0,1),-.23*s)
        curl(rig,side,[.69,.86,1.06,1.23,.51])


def fit():
    clear()
    skin=paint("Skin",(.539,.233,.129))
    nails=paint("Nails",(.637,.295,.195),.43)
    rig=skeleton(SHOULDER,ELBOW,WRIST,HIP,KNEE,ANKLE,(0,.005,1.618),
                 (0,.013,1.835),(0,.013,1.762),(0,-.095,1.615))
    parts=evening()+headpiece(skin)+attach_hands(rig,skin,nails)
    actor=rig.bind(parts)
    export(actor,DEV/"fitting.glb")
    if "--quick" in sys.argv:
        return
    bpy.context.preferences.filepaths.save_version=0
    actor.show_in_front=False
    actor.data.display_type="STICK"
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.wm.save_as_mainfile(filepath=str(DEV/"fitting.blend"),compress=True)
    stage()
    relax(actor)
    render("fitting",(0,0,.935),(.38,-1,.07),2.08,660,1050)


if __name__=="__main__":
    fit()
