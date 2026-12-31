"""A tailored interchangeable outfit for the Royale player."""
from tailor import Fabric, SIDES, paint, trunk, ramp, blend, sqrt
from math import sin, cos, pi

SHOULDER=(.194,0.,1.489)
ELBOW=(.482,.003,1.489)
WRIST=(.735,0.,1.489)
HIP=(.092,0.,.937)
KNEE=(.123,-.018,.505)
ANKLE=(.147,.022,.092)


def evening():
    ivory=paint("Shirt",(.82,.771,.659))
    blue=paint("Midnight wool",(.024,.033,.060),.8)
    leather=paint("Oxford",(.024,.015,.022),.28)
    sole=paint("Sole",(.009,.008,.012),.66)
    velvet=paint("Bottle green",(.009,.097,.080),.52)
    grosgrain=paint("Grosgrain",(.009,.032,.039),.32)
    gold=paint("Antique brass",(.82,.44,.104),.3,.76)
    shirt=Fabric("Shirt")
    vest=Fabric("Waistcoat")
    trousers=Fabric("Trousers")
    shoes=Fabric("Shoes")
    tie=Fabric("BowTie")
    chest=[(.972,.157,.117),(1.032,.155,.112),(1.096,.149,.11),
           (1.155,.15,.112),(1.233,.168,.118),(1.324,.19,.129),
           (1.399,.202,.129),(1.478,.214,.106),(1.521,.19,.091),
           (1.552,.096,.078),(1.562,.06,.06)]
    shirt.rings([(z,0,0,a,b) for z,a,b in chest],ivory,trunk)
    shirt.rings([(1.523,0,0,.095,.087),(1.536,0,0,.096,.087),(1.586,0,0,.077,.076)],
                ivory,"Chest")
    for side,s in SIDES:
        def sleeve_weight(p):
            x=abs(p[0])
            if x<.228:
                return blend(side+"Shoulder",side+"UpperArm",ramp(x,.15,.228))
            return blend(side+"UpperArm",side+"Forearm",ramp(x,.415,.542))
        profile=[(.118,.046,-.004),(.140,.069,-.003),(.159,.075,-.002),
                 (.174,.079,-.002),(.191,.081,-.004),(.204,.081,-.007),(.22,.078,-.011),
                 (.26,.07,-.012),(.31,.061,-.012),(.37,.058,-.008),(.414,.054,-.007),
                 (.431,.058,-.007),(.442,.054,-.005),(.458,.053,-.002),(.479,.051,.0),
                 (.496,.054,.0),(.51,.052,-.002),(.52,.055,-.003),(.56,.054,-.005),
                 (.62,.047,-.007),(.65,.045,-.007),(.662,.049,-.007),(.681,.046,-.004),
                 (.687,.037,-.001),(.698,.032,.0)]
        shirt.rings([(s*x,0,1.489+dz,r,r*.98) for x,r,dz in profile],ivory,sleeve_weight,"x",20)
        # Bow tie leaves and folded collar points.
        tie.rings([(s*x,y,z,a,b) for x,y,z,a,b in [(.001,-.111,1.523,.011,.015),
            (.036,-.116,1.525,.017,.027),(.059,-.106,1.526,.016,.036),
            (.069,-.099,1.526,.012,.033)]],grosgrain,"Chest","x",12)
        collar=[[(s*.008,-.085,1.547),(s*.070,-.044,1.575)],
                [(s*.027,-.107,1.509),(s*.088,-.083,1.531)],
                [(s*.057,-.116,1.471),(s*.062,-.113,1.475)]]
        shirt.patch(collar,ivory,"Chest")
    tie.dot((0,-.126,1.523),(.022,.014,.023),grosgrain,"Chest")
    # Open, shaped vest with a deep V, satin facing, gold piping and welt pockets.
    for s in [-1,1]:
        def panel(z,a,b,f,offset=0):
            cut=max(0.,z-1.24)*1.74
            angle=cut+(pi-cut)*f
            return (s*(a+offset)*sin(angle),-(b+offset)*cos(angle),
                    z-.040*max(0,1-f*4)*(1-ramp(z,.988,1.075))-.080*ramp(z,1.31,1.445)
                    *max(0,1-abs(angle-pi/2)*1.34))
        vest.patch([[panel(z,a,b,i/32,.005) for i in range(33)] for z,a,b in chest[:-1]],
                   velvet,trunk)
        for f,d,r,mat in [(0.,.023,.008,grosgrain),(.021,.002,.010,gold)]:
            vest.patch([[panel(z,a,b,q,r) for q in (f,f+d)] for z,a,b in chest[:-1]],mat,trunk)
        for z0 in [1.078]:
            vest.patch([[(s*x,-.121*sqrt(1-(x/.16)**2),z+x*.11)
                         for x in [.053,.071,.09,.108,.128]] for z in (z0,z0+.011)],grosgrain,trunk)
    for i in range(5):
        z=1.006+i*.052
        vest.dot((0,-.123-(z-1.09)**2*.36,z),(.010,.006,.010),gold,trunk,16)
    for z in (1.32,1.39,1.45):
        shirt.dot((0,-.133 if z<1.4 else -.116,z),(.005,.004,.005),ivory,"Chest")

    # Each leg uses half the waist loop. They meet along one common inseam.
    waist=[(.868,.003,.181,.114),(.909,.005,.178,.128),(.946,.007,.169,.128),
           (1.002,.005,.157,.119),(1.04,.005,.15,.105)]
    trousers.patch([[(a*sin(i*pi/16),y-b*cos(i*pi/16),z) for i in range(32)]
                    for z,y,a,b in waist],blue,"Hips",True)
    for side,s in SIDES:
        def leg(p):
            z=p[2]
            if z>.65:
                return blend(side+"Thigh","Hips",ramp(z,.81,.989))
            return blend(side+"Shin",side+"Thigh",ramp(z,.433,.578))
        lower=[(.081,.148,.012,.068,.082),(.095,.148,.015,.071,.089),(.112,.147,.019,.068,.08),
               (.126,.146,.015,.064,.076),(.144,.145,.012,.068,.077),(.182,.142,.018,.061,.068),
               (.317,.135,.013,.067,.076),(.415,.128,-.004,.065,.067),(.463,.125,-.011,.063,.067),
               (.49,.124,-.014,.069,.071),(.506,.123,-.017,.068,.070),(.53,.121,-.017,.066,.069),
               (.564,.119,-.017,.068,.073),(.664,.11,-.012,.077,.085),(.778,.098,-.006,.087,.103),
               (.81,.095,-.003,.09,.105)]
        leg_rows=[]
        for z,x,y,a,b in lower:
            leg_rows.append([(s*(x+a*sin((i-2)*pi/12)), y-b*cos((i-2)*pi/12), z) for i in range(24)])
        arc=[(s*.181*sin(i*pi/16), .003-.114*cos(i*pi/16), .868) for i in range(17)]
        arc+=[(0,.003+.114*cos(i*pi/8),.868-.045*sin(i*pi/8)) for i in range(1,8)]
        trousers.patch(leg_rows+[arc],blue,leg,True)
        for arr,mat in [
            ([(.002,-.045,.075,.147),(.012,-.045,.078,.149),(.022,-.045,.078,.148),
              (.027,-.045,.075,.146)],sole),
            ([(.022,-.045,.076,.146),(.037,-.045,.076,.146),(.052,-.046,.072,.144),
              (.063,-.043,.069,.139),(.074,-.024,.065,.115),(.09,.002,.062,.09),
              (.116,.016,.056,.068),(.14,.021,.051,.058)],leather)]:
            shoes.rings([(z,s*.147,y,a,b) for z,y,a,b in arr],mat,side+"Foot",n=24)
        for i in range(4):
            shoes.dot((s*.147,-.113+i*.012,.08+i*.006),(.037,.004,.004),sole,side+"Foot")
    return [shirt.finish(),vest.finish(),tie.finish(),trousers.finish(True),shoes.finish()]
