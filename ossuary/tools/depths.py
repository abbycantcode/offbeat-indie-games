"""Extension kit. Run through Blender with ROOT set to the ossuary directory."""
import os
src=open(os.path.join(ROOT,'tools','forge.py')).read().split('# Single guideway.')[0]
exec(src.replace('Ossuary | foundry','Ossuary | depths'))
marrow='deb88a';amber='ffa23c';lichen='66a17e';clay='ad4930';pith='d58550';tendon='78362e'
def petal(a,b,w,c):
    a,b=V(a),V(b)
    d=b-a
    side=V((-d.y,d.x,0)).normalized()
    l=len(vs)
    for i in range(5):
        v=i/4
        mid=a.lerp(b,v)+V((0,0,-.09*sin(v*pi)))
        for j in [-1,0,1]:
            vs.append(mid+side*j*w*(.12+.86*sin(v*pi*.91))+V((0,0,.026 if j==0 else 0)))
    for i in range(4):
        for j in range(2):
            k=l+i*3+j
            f=[k,k+1,k+4,k+3]
            face(f,marrow if i==3 else c)
            face(f[::-1],pith if i==3 else tendon)
def fan(x,y,z,s,count):
    for j in range(count):
        a=j*2.4;rad=r(.74,1.08)*s
        petal((x,y,z),(x+sin(a)*rad,y+cos(a)*rad,z+r(.07,.25)),r(.083,.145)*s/.33,pick([clay,pith,bone,tendon]))
    orb(x,y,z+.11,.42*s,.48*s,.18*s,iron,9)
    for j in range(6):
        a=j*2.4
        orb(x+.24*s*sin(a),y+.31*s*cos(a),z+.16,.014,.03,.015,amber,5)
    orb(x,y,z+.165,.148*s,.22*s,.098*s,spore,7)
# Independently moving chest and crown. Forward is positive Z.
for big in (False,True):
    factor=1.5 if big else 1.
    orb(0,.05,0,.207,.17,.16,steel)
    rod((0,.025,0),(0,.47,.054),.135,gut,.243*factor,n=10)
    orb(0,.49,.018,.285*factor,.244,.199*factor,tendon,10)
    rod((0,.46,.05),(0,.71,.139),.146,bone,.094)
    for s in [-1,1]:
        for j in range(6):
            mid=(s*(.153+j*.016)*factor,.19+j*.062,(.103+j*.009)*factor)
            rod((0,.15+j*.062,(.175+j*.021)*factor),mid,.025,marrow,.033)
            rod(mid,(mid[0]*.94,mid[1]+.04,-.068),.034,bone,.017)
        orb(.252*s*factor,.513,.037,.134*factor,.124,.154,steel)
        for j in range(6):
            x=r(.137,.275)*s*factor
            petal((x,.528,.062),(x+s*r(.07,.18),r(.61,.84),r(-.21,.01)),.095,clay)
        for j in range(5):
            rod((s*.12,.28,.104),(s*r(.13,.23),r(-.11,.17),r(.13,.24)),.016,gut,.004)
        if big:
            for j in range(6):
                a=(s*r(.17,.37),r(.35,.74),r(-.26,-.11))
                b=(a[0]+s*r(.1,.31),a[1]+r(.16,.44),a[2]-.19)
                rod(a,b,.09,marrow,.018)
                orb(*a,.15,.11,.16,clay)
                orb(*b,.032,.043,.034,amber)
    for j in range(5):
        orb(0,.16+j*.091,.18+j*.019*factor,.031,.027,.021,amber,5)
    if big:
        fan(-.37,.58,.14,.27,11)
        for j in range(9):
            orb(.31+.089*sin(j),.47+.117*cos(j),.26,.058,.071,.07,pick([amber,rust,pith]))
    finish('Goliath' if big else 'Stalker')
orb(0,0,0,.164,.213,.166,bone,9)
fan(0,.055,.027,.32,17)
for s in [-1,1]:
    for j in range(4):
        rod((s*.101,-.041,.16),(s*r(.045,.117),r(-.3,-.151),r(.19,.28)),.019,marrow,.002)
    for j in range(4):
        a=(s*.118,.056,-.04)
        b=(s*r(.21,.36),r(.174,.39),r(-.17,-.04))
        rod(a,b,.029,bone,.004)
        orb(*b,.017,.026,.02,spore,5)
finish('Corolla')
# Paired upper and lower limbs with pivots at shoulders, elbows, hips and knees.
for limb in range(4):
    leg=limb>=2
    length=[.408,.46,.457,.466][limb]
    radius=[.096,.079,.129,.099][limb]
    rod((0,0,0),(0,-length,0),radius,steel if leg else tendon,radius*.63,n=8)
    orb(0,0,0,radius*1.04,radius,radius,bone if limb==1 else gut)
    for j in [-1,1]:
        rod((j*radius*.57,0,radius*.64),(j*radius*.4,-length,radius*.44),.025,marrow if not leg else rust,.012)
    if limb==1:
        orb(0,-length,0,.069,.105,.065,clay)
        for i in range(4):
            x=i*.028-.045
            rod((x,-.503,.014),(x*1.71,-.65,.07),.017,bone,.012)
            rod((x*1.71,-.65,.07),(x*1.64,-.69,.12),.012,marrow,.003)
        petal((.039,-.05,0),(.171,-.31,.01),.047,pith)
    if limb==3:
        orb(0,-length,.054,.086,.072,.169,iron)
        for j in range(3):orb(-.05+j*.05,-.483,.17,.024,.034,.066,bone,5)
    finish(['Upper','Reach','Thigh','Shin'][limb])
# Two lengths of rotating machine room fan.
for j in range(8):
    a=pi*j/4
    rod((0,0,0),(1.39*cos(a),1.39*sin(a),0),.053,slab,.296,n=5)
rod((0,0,-.2),(0,0,.2),.33,rust,n=12)
finish('Turbine')
def ring(x,y,z,rad,w,color,n=16):
    for j in range(n):
        a=j*2*pi/n;b=(j+1)*2*pi/n
        rod((x+rad*sin(a),y+rad*cos(a),z),(x+rad*sin(b),y+rad*cos(b),z),w,color,n=5)
# The second half of the line. Cold recovery ward, overgrown glasshouse, foundry.
for i,(width,end) in enumerate([(13,27),(15,31),(16,35),(18,35),(19,39),(20,43)]):
    mid=(width+1.2)/2;w=width-1.2
    dep=end+5;cz=5-dep/2
    box(mid,-.5,cz,w, .93,dep,slab)
    grids=int(w//2)
    for j in range(dep//2):
        z=4-j*2
        for u in range(grids):
            box(1.2+(u+.5)*w/grids,-.036,z,w/grids-.017,.072,1.983,pick([rim,'666660','666c68','494f4c']))
        box(1.67,.012,z,.11,.017,1.972,ochre)
        for t in range(3):box(1.88,.012,z-.66+t*.66,.17,.02,.131,pale)
        for x in [mid-1.7,mid+1.7]:
            box(x,.009,z,.068,.014,1.96,[ochre,'e88956',pale,'93cbc3','91c08b','b15131'][i])
        if j%3==0:
            for t in [-1,1]:
                box(mid+t*.235,.012,z,.55,.013,.107,ochre)
                box(mid+t*.355,.013,z-.159,.19,.015,.23,ochre)
        for debris in range(5):
            box(r(2,width-.6),.028,r(z-1,z+1),r(.06,.41),r(.024,.084),r(.08,.41),pick([slab,iron,steel,rust]),r(-.29,.29))
    for y in [.5,1.16]:
        for z in [4.86]:box(mid,y,z,w,.086,.091,steel)
    for x in range(2,width,2):
        for z in [4.86]:
            box(x,.659,z,.102,1.3,.103,rust)
    for z in range(4,-end,-4):
        height=[5,6,6.6,4.48,7.5,7.12][i]
        if (4-z)%8==0 and i not in [3,5]:
            box(3.3,height*.5,z,.56,height,.6,slab)
            for y in [.26,1.18,1.42]:box(3.3,y,z,.606,.135,.64,ochre if y>1 else rim)
        box(width-.28,height*.5,z,.61,height,.67,rim)
        if i!=4:
            box(mid,height,z,w,.41,.5,rim)
        if i in [0,1,3]:
            box(mid,height+.242,z,w,.22,4.046,slab)
            box(width-.27,height*.5,z,.4,height,4.1,slab)
        if i==2:
            for x in [3.3,width-.4]:
                rod((x,5.2,z),(mid,8.8,z),.24,bone,n=7)
                for j in range(4):
                    y=5.8+j*.29
                    rod((x,y,z),(x+(1 if x<6 else -1)*r(.89,3.3),y-1,z+r(-.6,.6)),.16,marrow,.021)
        if i==3:
            box(width-.7,1.56,z,.22,3.08,3.34,'759991')
            box(width-.85,2.01,z,.16,1.41,.42,spore)
            box(width-.85,2.01,z,.16,.43,1.41,spore)
            for side in [2.5,width-2]:
                box(side,3.82,z,1.71,.13,3.372,black)
                for k in [-.4,.4]:box(side+k,3.72,z,.13,.092,3.31,spore)
                for k in range(4):
                    box(side,3.14,z-.63+k*.181,1.1,.42,.14,pick([rust,rim,slab]))
        if i==4:
            for side in [2.35,width-.71]:
                rod((side,4.8,z),(mid,9,z),.141,rim,n=5)
                rod((side,4.35,z),(mid,8.54,z),.078,rust,n=5)
                rod((side,4.83,z),(side,4.83,z-4.03),.135,steel,n=6)
                for j in range(11):
                    x=side+r(-.7,1.1)
                    start=(x,4.9,z)
                    tip=(x+r(-.45,.45),r(1.75,4.14),z+r(-.8,.8))
                    rod(start,tip,.045,moss,.019)
                    petal(tip,(tip[0]+r(-.45,.45),tip[1]-.774,tip[2]+.15),.102,lichen)
                    orb(*tip,.071,.116,.078,spore,6)
            box(width-.37,.58,z,.53,1.15,4.,slab)
        if i==5:
            x=width-.879
            rod((x,0,z),(x,11,z),1.16,iron,n=12)
            for y in [.25,.46,3.53,3.8,6.7,7.2]:
                rod((x,y,z),(x,y+.13,z),1.244,rust,n=12)
            for t in range(6):
                box(x-1.12,1.93,z-.591+t*.209,.16,2.54,.091,red)
            for n in range(4):
                box(mid,5.41,z-.91+n*.36,w,.155,.241,iron)
                box(mid,5.315,z-.91+n*.36,w*.7,.054,.073,red)
            cable((2,6,z),(mid,5.6,z-4),1.82,.041)
        if z%8==0:
            box(mid,4.161,z,3.66,.21,.32,iron)
            box(mid,4.021,z,3.47,.086,.244,[gold,gold,spore,spore,gold,red][i])
            for x in [mid-1.6,mid+1.6]:rod((x,4.1,z),(x,height,z),.028,rust)
            cable((2,height,z),(width-.7,height,z),1.005,.048)
    # Open the service end. The interior kit now carries the bulkhead.
    finish('Deck'+str(i))
# Cargo-sized clusters with silhouettes specific to each district.
for i in range(3):
    if i==0:
        for z in [-.4,.4]:
            for x in [-.89,.89]:
                rod((x,.06,z),(x,1.4,z),.053,slab)
                orb(x,.084,z,.099,.092,.084,iron)
            for y in [.251,.92,1.31]:
                box(0,y,z,1.871,.073,.081,rim)
        box(0,.938,0,2.2,.244,1.08,'7d928b')
        box(0,.609,0,2.09,.364,1.04,iron)
        orb(-.27,1.167,0,.78,.216,.49,pale)
        orb(.626,1.192,0,.25,.212,.231,'978d79')
        for x in [-.754,.082]:box(x,1.197,0,.119,.45,1.06,steel)
        for s in [-1,1]:box(s*.98,1.341,0,.135,.131,1.04,rust)
    elif i==1:
        box(0,.4,0,2.201,.8,1.45,slab)
        for j in range(17):
            x=r(-.94,.94);z=r(-.536,.536)
            rod((x,.81,z),(x,1.34,z),.052,lichen,.019)
            orb(x,1.32,z,.122,.182,.09,spore,6)
            petal((x,.756,z),(x+r(-.21,.21),r(1.23,1.61),z+.26),.121,moss)
    else:
        for x in [-.69,0,.69]:
            rod((x,0,0),(x,1.49,0),.43,iron,n=10)
            for y in [.115,.286,1.26,1.44]:
                rod((x,y,0),(x,y+.086,0),.46,rust,n=10)
            for j in range(7):
                a=pi*j/3.5
                box(x+.415*sin(a),.82,.417*cos(a),.068,.737,.063,red)
    finish(['Stretcher','Culture','Boiler'][i])
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','depths.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
