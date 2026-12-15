"""Blender 4.0. Build the elevated railway kit in a separate collection.
Design coordinates in metres, Y up, -Z outbound."""
import bpy, math, random, os
from mathutils import Vector as V
from math import sin,cos,pi
rng=random.Random(484)
r=rng.uniform
pick=rng.choice
scene=bpy.context.scene
col=bpy.data.collections.new("Ossuary | foundry")
scene.collection.children.link(col)
bpy.ops.object.select_all(action='DESELECT')
steel='51443d'; iron='2e3330'; rust='964c2c'; ochre='c48243'; pale='bbb399'; black='1b2222'; slab='7c7e72'; rim='545956'; moss='414838'; gut='813c27'; bone='c79374'; spore='45ffdf'; red='ff3121'; gold='ffcd71'
vs=[]; fs=[]; cs=[]
def face(indices,c):
    fs.append(indices)
    cs.append(c)
def box(x,y,z,w,h,d,c,tilt=0):
    base=len(vs)
    for u,v,t in ((-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)):
        a=u*w*.5; b=v*h*.5
        vs.append((x+a*cos(tilt)-b*sin(tilt),y+b*cos(tilt)+a*sin(tilt),z+t*d*.5))
    for f in ((3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)):
        face([base+i for i in f],c)
def rod(a,b,d,c,end=None,n=6):
    if end==None:end=d
    a=V(a);b=V(b)
    k=(b-a).normalized();i=k.orthogonal().normalized();j=k.cross(i)
    base=len(vs)
    for p,radius in ((a,d),(b,end)):
        for t in range(n):
            vs.append(p+radius*(i*cos(2*pi*t/n)+j*sin(2*pi*t/n)))
    for u in range(n):
        v=(u+1)%n
        face([base+u,base+v,base+v+n,base+u+n],c)
    face(list(range(base+n-1,base-1,-1)),c)
    face(list(range(base+n,base+2*n)),c)
def orb(x,y,z,w,h,d,c,n=7):
    base=len(vs)
    for t in range(4):
        p=pi*((t+.035)/3.07-.5)
        for u in range(n):
            a=2*pi*u/n
            vs.append((x+cos(a)*cos(p)*w,y+h*sin(p),z+sin(a)*cos(p)*d))
    for t in range(3):
        for u in range(n):
            v=(u+1)%n;o=base+t*n
            face([o+u,o+n+u,o+n+v,o+v],c)
def cable(a,b,sag,d,c=black,n=10):
    p=V(a)
    for t in range(1,n+1):
        q=V(a).lerp(V(b),t/n)-V((0,sin(pi*t/n)*sag,0))
        rod(p,q,d,c,n=4);p=q
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([(x,-z,y) for x,y,z in vs],[],fs)
    mesh.update()
    colors=mesh.color_attributes.new(name='COLOR_0',type='BYTE_COLOR',domain='CORNER')
    palette={}
    for f,h in zip(mesh.polygons,cs):
        if h not in palette:palette[h]=tuple(v/255 for v in bytes.fromhex(h))+(1.,)
        for idx in f.loop_indices:colors.data[idx].color_srgb=palette[h]
    ob=bpy.data.objects.new(name,mesh)
    col.objects.link(ob)
    ob.select_set(True)
    vs.clear();fs.clear();cs.clear()
    print(name,len(mesh.polygons))
# Single guideway. Expansion joints, fish plates, duct, maintenance line and sleepers.
box(0,-.72,0,1.7,1.15,12.2,rim)
box(0,-.22,0,2.65,.3,12.17,slab)
box(0,-.06,0,1.52,.15,12.05,black)
for i in range(16):
    z=-5.625+i*.75
    box(0,.025,z,1.78,.105,.2,pick([iron,steel,rim]))
for s in [-1,1]:
    x=.59*s
    box(x,.115,0,.1,.165,12.08,rust)
    box(x,.2,0,.135,.055,12.08,pale)
    box(s*1.32,-.26,0,.08,.1,12.11,rust)
    box(s*1.16,-.046,0,.08,.02,11.85,ochre)
    cable((s*1.18,-.27,-6),(s*1.18,-.27,6),1.76,.036)
box(0,-1.46,0,3.55,.58,1.8,rim)
box(0,-1.94,0,2.84,.55,1.6,slab)
box(0,-10.65,0,1.64,17,1.36,slab)
for i in [-1,1]:
    box(-1.26,.4,i*3,.055,.94,.065,rust)
for y in [.39,.85]:box(-1.26,y,0,.055,.044,12.14,steel)
finish("Guideway")
for s in [-1,1]:
    x=1.93*s
    box(x,2.6,0,.16,5.4,.25,rust)
    box(x,.38,0,.32,.87,.39,iron)
    for y in [.32,.58]:box(x,y,0,.34,.11,.41,ochre)
    rod((x,3.6,0),(.6*s,5,0),.066,steel)
    cable((x,5,0),(x,5,24),1.25,.018)
    cable((x,5.13,0),(x,5.13,24),.54,.021)
box(0,5,0,4.8,.19,.32,iron)
box(1.58,3.3,0,.56,1.05,.26,black)
rod((1.56,3.51,.12),(1.56,3.51,.18),.163,red,n=10)
box(-.71,4.84,0,.84,.1,.19,gold)
box(0,-.2,0,4.46,.35,.45,rim)
for s in (-1,1):
    rod((s*2,-.31,0),(s*.78,-1.17,0),.125,iron,n=4)
    box(s*1.94,-.05,0,.49,.22,.58,steel)
finish('Gantry')
# Ruined towers, broken ribbons of glass, deep piers, exposed roof bars.
for style in range(3):
    box(0,-1,0,12,38,12,black)
    for s in (-1,1):
        for i in range(12):
            y=-18.6+3.18*i
            h=pick([1.25,1.45,1.3]) if style!=1 else .74
            box(0,y,s*6.11,12.58,h,.59,pick([rim,slab,slab]))
            box(s*6.11,y,0,.58,h,12.4,slab)
            for j in range(4):
                xx=-4.5+3*j
                if r(0,1)<.28:box(xx,y+1.42,6.055*s,2.95,1.68,.15,pick([rim,steel,iron]))
                if r(0,1)<.05:box(s*6.08,y+1.4,xx,.23,1.7,2,pick([iron,rim,steel]))
            if style==1 and i%3==0:
                box(0,y+.66,6.85*s,13,.33,1.75,rim)
                box(0,y+1.08,7.64*s,13,.66,.15,slab)
        for j in range(5):
            k=-6+j*3;w=.74 if style!=2 else 1.4
            box(k,-.96,s*6.3,w,38,.5,rim if j==2 else slab)
            box(s*6.27,-1,k,.45,38,w,slab)
        cable((s*6,17,6.7),(s*1,4,6.8),3,.041)
    box(0,18.17,0,13.7,.42,13.6,slab)
    for i in range(11):
        x=r(-5,5);z=r(-5,5)
        rod((x,18,z),(x+r(-1,1),r(19,24),z),.062,rust,n=4)
    if style!=2:box(2,19,-1,6,3.4,5,rim)
    finish('Tower'+str(style))
# Elevated concourse runs 24 metres outbound.
box(7,-.45,-9,11.6,.82,28,slab)
for j in range(14):
    for i in range(6):
        box(2.2+i*1.92,-.025,4-j*2,1.9,.049,1.98,pick([rim,'636961','6d7168']))
    box(1.55,.015,4-j*2,.13,.026,1.95,ochre)
    for k in range(4):
        box(1.8,.012,4.72-j*2-k*.45,.22,.018,.11,pale)
    if j%2==0:
        box(12.4,2.55,4-j*2,.8,5.2,.8,slab)
        box(7,4.92,4-j*2,11.65,.54,.68,rim)
        if j%4==0:
            box(3.3,2.5,4-j*2,.65,5,.78,slab)
            box(3.3,1.5,4-j*2,.67,.49,.8,rust)
            box(3.3,.23,4-j*2,.84,.46,.92,rim)
    else:
        box(12.5,1.2,4-j*2,.53,2.4,3.5,rim)
        box(12.5,3.84,4-j*2,.55,2.35,3.5,black)
box(3.6,5.32,-9,5.3,.46,28,slab)
box(11.2,5.32,-9,3.6,.46,28,slab)
for i in range(5):
    x=1.2+i*2.7
    box(x,5.26,-9,.092,.1,28,rust)
    box(x,1.04,-22.5,.088,2.05,.08,rust)
for y in [.56,1.21]:
    box(7,y,-22.5,11,.09,.088,iron)
for z in [0,-8,-16]:
    box(6,4.37,z,3.2,.22,.31,iron)
    box(6,4.25,z,2.95,.06,.23,gold)
    for x in (4.55,7.45):box(x,4.72,z,.05,.52,.05,iron)
    cable((3.7,4.55,z-4),(9,5,z-7),1.35,.04)
    for i in range(3):
        x=r(3,11)
        rod((x,5.12,z),(x-.25,r(2.1,4),z-.3),.086,moss,.01)
for i in range(86):
    x=r(2,12);z=r(-22,4)
    box(x,.021,z,r(.08,.52),r(.03,.14),r(.08,.52),pick([steel,iron,rim,slab]),r(-.33,.33))
finish("Platform")
# Substation switch, tool chest, and freight barriers.
box(0,1,0,1.58,2,.66,iron)
box(0,1.1,.34,1.45,1.65,.078,ochre)
box(0,1.33,.4,1.18,.78,.078,black)
for x in [-.4,-.2,0,.2,.4]:
    box(x,1.34,.46,.097,.58,.08,rim)
    box(x,1.25,.5,.09,.25,.145,pale)
for i in range(3):box(0,.44+.143*i,.4,.94,.064,.05,black)
rod((0,2,0),(0,2.32,0),.17,red,n=12)
finish('Breaker')
box(0,.49,0,1.4,.96,.8,rust)
box(0,.96,0,1.49,.165,.88,ochre)
for x in [-.51,.51]:
    box(x,.53,0,.085,1.08,.898,steel)
    box(x,.75,.46,.12,.22,.06,pale)
box(0,.7,.42,.46,.09,.03,gold)
finish("Chest")
box(0,.74,0,2.28,1.48,1.41,steel)
for x in [-1.03,0,1.03]:box(x,.79,0,.1,1.59,1.53,rim)
for y in [.09,1.47]:box(0,y,0,2.32,.12,1.55,rim)
for i in range(7):box(-.91+i*.29,1.18,.76,.135,.3,.03,ochre,-.46)
finish("Freight")
# Draisine shell with open right door, cabin, floor, throttle, gauges and light
box(0,.49,0,2.18,.29,4.85,iron)
for s in [-1,1]:
    for z in [-1.54,1.54]:
        rod((s*.37,.37,z),(s*.88,.37,z),.37,black,n=12)
        rod((s*.88,.37,z),(s*.94,.37,z),.23,steel,n=10)
    for z in [-1.05,1.54]:box(s*1,1.76,z,.113,2.3,.14,rust)
    box(s*.99,1.08,1.21,.11,.94,.72,rust)
    box(s*.99,1.08,-.87,.11,.94,.41,rust)
    box(0,1.05,s*1.29+.25,2,.86,.13,rust)
    box(0,2.7,s*1.29+.25,2,.29,.12,rust)
    box(.16,2.15,s*1.29+.25,.075,1.3,.12,iron)
    rod((s*1.09,.74,-.65),(s*1.09,2.36,-.65),.041,ochre)
box(-1,1.04,0,.085,1,2.21,rust)
box(0,2.93,.24,2.23,.19,2.93,steel)
box(0,1.13,-.72,1.86,.78,.45,steel)
box(0,1.53,-.72,1.91,.08,.48,iron)
for i in range(3):
    rod((i*.37-.49,1.63,-.74),(i*.37-.49,1.63,-.53),.15,black,n=14)
    rod((i*.37-.49,1.63,-.53),(i*.37-.49,1.63,-.515),.114,gold,n=14)
rod((.64,1.52,-.68),(.64,1.8,-.41),.034,pale)
orb(.64,1.84,-.39,.067,.08,.067,black)
box(-.21,1.01,.35,.66,.22,.61,black)
box(-.21,1.35,.65,.68,.88,.16,steel)
box(1.1,.26,.1,.43,.06,1.52,rim)
for x in [-.79,.79]:
    rod((x,1.05,1.58),(x,1.05,1.69),.115,red,n=10)
rod((0,2.91,0),(0,3.15,0),.105,gold)
for side in [-1,1]:
    for z in [-1.04,1.49]:
        for i in range(6):
            rod((1.04*side,1.04+i*.295,z),(1.08*side,1.04+i*.295,z),.029,pale,n=5)
    for x in [-.9,.9]:
        rod((x,2.84,-1),(x,2.84,1.53),.046,iron)
    box(side*.97,2.69,.24,.13,.39,2.65,rust)
for z in [-.88,-.5,-.04,.56,1.]:
    box(0,2.823,z,1.94,.09,.07,iron)
rod((-.34,2.76,.2),(-.34,2.6,.2),.11,gold,n=8)
for i in range(5):
    box(.14*i-.41,1.621,-.43,.045,.093,.12,steel)
    rod((.14*i-.41,1.64,-.39),(.14*i-.41,1.73,-.33),.031,pale)
finish("Cab")
box(0,1,-1.72,1.54,.93,1.4,rust)
box(0,1.48,-1.72,1.58,.091,1.42,steel)
for s in [-1,1]:
    for i in range(9):box(.78*s,1.11,-2.23+i*.1,.04,.39,.046,black)
    rod((s*.72,1.57,-1.08),(s*.72,1.57,-2.34),.032,iron)
for i in range(7):box(0,.79+i*.087,-2.43,1.35,.042,.08,iron)
rod((-.51,1.51,-1.91),(-.51,1.77,-1.91),.065,rust)
rod((-.51,1.77,-1.76),(-.51,1.77,-2.14),.149,ochre,n=14)
rod((-.51,1.77,-2.14),(-.51,1.77,-2.16),.131,gold,n=14)
rod((-.51,1.77,-1.76),(-.51,1.77,-1.68),.144,steel,.096,16)
rod((-.51,1.77,-1.68),(-.51,1.77,-1.65),.061,iron,.047,9)
rod((-.51,1.59,-1.75),(-.51,1.77,-1.68),.026,black)
for x in [-.64,-.38]:
    rod((x,1.77,-1.8),(x,1.77,-2.16),.024,black)
finish("Hood")
def shelf(x,y,z,size):
    orb(x,y,z,size,size*.31,size*.93,pick([gut,rust,ochre]))
    orb(x,y-size*.06,z,size*1.04,size*.14,size*.96,pick([bone,pale,ochre]))
    orb(x,y-size*.205,z,size*.74,size*.088,size*.72,spore)
for j in range(9):
    a=r(0,6.28);b=r(.22,.63)
    shelf(cos(a)*b,r(.36,2.32),sin(a)*b,r(.25,.64))
    rod((0,1.71,0),(cos(a)*r(.55,1.31),0,sin(a)*r(.6,1.2)),r(.1,.26),gut,.025)
    orb(r(-.54,.54),r(.1,1.95),r(-.54,.54),.078,.125,.091,spore,7)
rod((0,0,0),(0,2.58,0),.46,moss,.13)
for i in range(27):
    a=i*2.4; k=r(.2,.64)
    x=cos(a)*k;z=sin(a)*k
    y=r(.4,2.)
    rod((x,y,z),(x*1.44,y+r(.16,.45),z*1.3),.035,bone,.008,n=4)
    orb(x,y,z,.035,.078,.048,spore,5)
finish("Bloom")
for j in range(19):
    x=r(-7,7);z=r(-7,7)
    orb(x,r(-1.2,.35),z,r(1,3.2),r(.76,1.7),r(1,3.6),pick([iron,moss,'376454','35746b']),5)
    orb(x,.78,z,.36,.24,.4,spore,5)
finish("Bed")
# The Listener. Separate pivot meshes for its long, loose gait.
orb(0,.28,0,.239,.412,.167,'72413b')
orb(0,.51,0,.311,.222,.186,'694f43')
orb(0,.036,0,.245,.183,.173,steel)
rod((0,.4,.09),(0,.72,.18),.113,gut)
for s in [-1,1]:
    for i in range(5):
        rod((0,.18+i*.068,.139),(s*(.156+i*.022),.25+i*.062,.063),.017,bone)
    orb(.24*s,.54,0,.14,.128,.123,gut)
    for i in range(4):
        shelf(r(.1,.25)*s,r(.42,.62),r(-.19,-.08),r(.08,.16))
orb(0,.736,.183,.155,.204,.15,bone)
for i in range(13):
    a=i*2.4
    x=.21*sin(a);y=.836+.21*cos(a)
    rod((0,.75,.21),(x,y,.345),.049,gut,.083)
    shelf(x,y,.36,r(.073,.147))
for i in range(8):
    rod((r(-.12,.12),.78,.28),(r(-.16,.16),r(.46,.68),.317),.017,gut,.002)
finish("Listener")
rod((0,0,0),(.107,-.398,-.08),.087,'69362f',.064)
rod((.107,-.397,-.08),(.141,-.89,.052),.079,bone,.04)
orb(.134,-.89,.061,.06,.1,.047,gut)
for i in range(4):
    rod((.11+i*.018,-.93,.056),(.105+i*.029,-1.1,.106),.016,bone,.006)
finish("Arm")
rod((0,0,0),(0,-.461,.122),.135,iron,.079)
rod((0,-.46,.122),(0,-.91,-.073),.085,'825848',.048)
orb(0,-.92,.017,.094,.065,.165,steel)
finish("Leg")
# Rooftop Cantor
orb(0,0,0,2.03,2.15,2.55,black,11)
for i in range(29):
    a=i*2.4;x=cos(a);z=sin(a)
    u=r(1.9,4.35)
    rod((x,0,z),(x*u,r(1.2,3.4),z*u),r(.071,.36),pick([iron,steel,black]),.021)
    rod((x,-1,z),(x*r(.48,1.63),-r(2,5),z*1.25),.17,gut,.018)
    orb(x*1.96,r(-.7,.65),z*2.47,.16,.21,.16,red)
finish('Cantor')
rod((0,0,0),(3.74,-.48,0),.61,black,.31)
rod((3.74,-.48,0),(6.79,-6.36,0),.33,iron,.18)
rod((6.79,-6.36,0),(6.22,-10.85,0),.23,black,.042)
for j in range(6):
    rod((3.74,-.48,0),(r(3.1,5.6),r(-3,1.1),r(-1,1)),.153,black,.016)
finish('Stilt')
# Cistern: riveted standpipes in a wall recess with red valve handles.
for i in range(5):
    z=-5-i*3.2
    x=12.6
    rod((x,0,z),(x,5,z),.945,pick([steel,iron,steel]),n=12)
    for y in [.45,.61,2.95,3.22,4.7]:
        rod((x,y,z),(x,y+.1,z),1.01,rust,n=12)
    rod((x,1.6,z),(x-1.45,1.6,z),.11,rust,n=9)
    for j in range(12):
        a=pi*j/6
        p=(x-1.45,1.6+.49*cos(a),z+.49*sin(a))
        rod(p,(x-1.45,1.6+.49*cos(a+pi/6),z+.49*sin(a+pi/6)),.047,'ba3c21',n=4)
        if j%3==0:rod((x-1.45,1.6,z),p,.042,rust,n=4)
for z in [-4,-12,-20]:
    for i in range(3):
        x=9.6+i*.42
        rod((x,4.37,z+4),(x,4.37,z-4),.17,[steel,rust,iron][i])
        rod((x,4.37,z-1.2),(x,4.37,z-1.04),.212,rim)
finish('Cistern')
# Mill: idler flywheels and suspended chain conveyor
for z in (-6,-13,-19):
    x=11.94
    rod((x,2.3,z),(x-.57,2.3,z),.46,iron,n=10)
    for j in range(24):
        a=pi*j/12
        p=(x,2.3+1.9*cos(a),z+1.9*sin(a))
        rod(p,(x,2.3+1.9*cos(a+pi/12),z+1.9*sin(a+pi/12)),.14,rust,n=4)
        if j%3==0:rod((x,2.3,z),p,.108,steel,n=5)
        box(*p,.53,.41,.33,ochre)
for z in [-4,-9,-18]:
    for i in range(4):
        x=5.3+i*1.52
        y=r(2.4,4.)
        rod((x,5.2,z),(x,y,z),.028,iron,n=4)
        rod((x,y,z),(x-.14,y-.21,z),.062,rust,n=4)
        rod((x-.14,y-.21,z),(x-.3,y-.07,z),.048,rust,.018,n=4)
finish('Mill')
# Ossuary: branching ivory fruiting bodies erupted through the canopy.
for i in range(7):
    z=-i*3
    for x in [2.,11.6]:
        root=(x,5.,z)
        for j in range(5):
            a=r(0,pi*2); b=r(.45,2)
            end=(x+b*cos(a),r(2.73,4.4),z+b*sin(a))
            rod(root,end,.28,pale,.064)
            rod(end,(end[0]+r(-.64,.64),end[1]-.52,end[2]-.21),.09,bone,.01)
            orb(*end,.12,.16,.14,spore,5)
finish('Nest')
# West Bank
exec(open(os.path.join(ROOT,'tools','gantry.py')).read())
support()
for i in range(4):drum(i,flip=True)
finish('Gantry')
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','foundry.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
