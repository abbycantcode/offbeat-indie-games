"""Bake the Slough, its empty mantle and the Choir prop in a separate Blender collection."""
import os
exec(open(os.path.join(ROOT,'tools','fungal.py')).read().split('# Raised branching')[0].replace('Ossuary | colony','Ossuary | revenant'))
rng.seed(887)
# Continuous tapered cords. Transport a frame along a cubic so that bends
# don't leave seams between rings. Fluting picks up the moving light.
def cord(points,w,c,n=7,m=11):
    p,q,t,b=map(V,points)
    side=(q-p).orthogonal().normalized()
    seed=r(-4,4)
    for j in range(m+1):
        f=j/m;g=1-f
        a=p*g**3+3*q*f*g*g+3*t*f*f*g+b*f**3
        tangent=((q-p)*g*g+2*(t-q)*f*g+(b-t)*f*f).normalized()
        axis=tangent.cross(side).normalized()
        side=axis.cross(tangent)
        rad=sum(v*x for v,x in zip(w,[g**3,3*f*g*g,3*f*f*g,f**3]))
        start=len(vs)
        for k in range(n):
            theta=2*pi*k/n
            bulge=1+.074*sin(3*theta+seed+8*f)+.052*sin(17*f+seed)
            vs.append(a+rad*bulge*(cos(theta)*side+sin(theta)*axis))
        if j:
            for k in range(n):
                x=start+k;y=start+(k+1)%n
                face([x-n,y-n,y,x],c)
def bake(name):
    finish(name)
    for f in list(col.objects)[-1].data.polygons:f.use_smooth=True
# The web persists after the host has torn away.
for i in range(23):
    a=i*2*pi/23
    x=cos(a)*r(.77,1.68);y=sin(a)*r(.97,1.56)
    h=r(-.27,.31)
    cord([(0,.1,.061),(.25*x-h,.35*y,.206),(.67*x+h,.66*y,.077),(x,y,.004)],[.165,.09,.017,.002],pick(['6b4838','654e3e','806042','814937','695439']),7)
    for j in [-1,1]:
        dx=j*r(.06,.28)
        cord([(.23*x,.37*y,.11),(.57*x+dx,.58*y,.145),(.82*x+dx,.59*y,.106),(x+dx,y*.86,.012)],[.042,.013,.018,.002],pick([silt,'af895d','775c41']),5,8)
    if i%3:
        conk((x*.55,y*.66,.073),r(.11,.33),r(.06,.83),.95,r(-1.,.95),13)
for i in range(15):
    x=r(-.87,.87);y=r(-.21,.6)
    cord([(x,y,.121),(x+.24,y-.19,.19),(x-.12,y-.62,.197),(x+.09,y-r(.63,1.2),.15)],[.033,.011,.007,.001],pick(['b78861','aa5f33',silt]),5,9)
    orb(x,y,.143,.039,.046,.042,pick([seed,wax,cork]),7)
bake('Shuck')
# Emaciated, asymmetrical human outline spilling into long roots.
cord([(.07,-.86,-.08),(-.23,-.17,.34),(.16,.48,.13),(-.11,.61,.22)],[.039,.33,.41,.102],'664536',19,19)
for s in [-1,1]:
    h=.37 if s==1 else .265
    cord([(0,h-.1,.19),(.24*s,h+.3,.19),(.55*s,h-.09,.19),(.49*s,h-.37,.28)],[.145,.257,.091,.076],'89664e',12)
    end=(s*.25,-.43 if s==1 else -.61,.48)
    cord([(.49*s,h-.31,.23),(.65*s,h-.58,.29),(.39*s,h-.55,.5),end],[.09,.142,.067,.045],'9b7654',11)
    for j in range(5):
        x=s*(.20+j*.022);y=end[1]
        cord([end,(x,y-.108,.59),(x-s*.07,y-.16,.47),(x-s*.107,y-.23+j*.018,.374)],[.027,.022,.016,.003],'b5946f',6,8)
    for j in range(6):
        y=.41-.093*j;w=.27+.055*cos(j*.61)
        cord([(s*.015,y,.381),(s*w*.73,y-.015,.564),(s*w*1.25,y-.123,.28),(s*w,y-.19,.127)],[.028,.053,.031,.011],pick(['ce9569','af805c','bc956f']),8)
    for j in range(9):
        x=s*r(.01,.326)
        cord([(x,.2,.329),(x*1.67,-.31,.523),(x*.18,-.68,.02),(x*2,-1.49,.31)],[r(.034,.113),.092,.012,.001],pick(['734831','935635','514939','b4855b']),6,14)
# Hanging jaw with two sunken orbits and a torn vertical cleft.
orb(-.102,.633,.319,.214,.279,.201,'a58465',16)
orb(-.088,.512,.497,.094,.146,.073,'261415',14)
for s in [-1,1]:
    orb(-.1+s*.092,.655,.489,.076,.059,.036,'281918',12)
    cord([(-.1+s*.157,.66,.4),(-.11+s*.202,.523,.584),(-.1+s*.064,.309,.607),(-.079,.369,.497)],[.053,.051,.028,.019],'c59570',10)
    for j in range(6):
        x=-.089+.011*s*j
        cord([(x,.627,.544),(x,.581,.56),(x,.582,.553),(x,.541+r(-.037,.05),.566)],[.011,.009,.004,.001],milk,5,5)
    for j in range(5):
        x=s*(.16+.036*j)
        conk((x-.12,.66+.038*j,.32),.127+.049*j,.78+j*.12,.86,-s*(1.1-.18*j),17)
        conk((s*(.294+.041*j),.31-.081*j,.28),r(.121,.272),r(.17,1.1),1.,-s*.71,14)
        orb(x-.14,.686+.035*j,.48,.023,.027,.025,pick([seed,acid,cork]),7)
for i in range(17):
    x=r(-.27,.13);dx=r(-.37,.43)
    cord([(x,.74,.31),(x+dx,.83,.46),(x+dx*.14,1.17,.33),(x+dx*1.72,r(1.,1.53),.09)],[.044,.07,.007,.001],pick([maroon,cork,'d68747','97674a']),6)
bake('Husk')
# Same fitted glove and viewing aperture as the existing game art. A worn
# ceramic carapace, a luminous bioelectric organ and a bank of five cells.
props=open(os.path.join(ROOT,'tools','props.py')).read()
exec(props[props.index("charcoal="):props.index("# The cuff")])
exec(props[props.index("def pad("):props.index('casing(-.167')])
glove(0)
casing(-.16,.22,0,0,.216,.48,.028,rubber)
casing(-3.93,.44,0,.68,.394,.344,.108,'222c2c')
casing(-2.87,-.79,0,.689,.47,.402,.121,'81462c')
casing(-3.98,-2.91,0,.689,.325,.31,.079,'515b58')
for j in range(7):
    z=-3.95+j*.19
    casing(z,z+.065,0,.69,.374,.34,.062,brass if j in [0,6] else rubber)
for s in [-1,1]:
    x=s*.46
    rod((x,.731,-2.69),(x,.731,-.66),.136,'61ffc7',n=16)
    for j in range(8):
        z=-2.65+j*.258
        rod((x,.731,z),(x,.731,z+.151),.181,'353c38',n=10)
        rod((x,.731,z),(x,.731,z+.037),.187,brass,n=10)
    for j in range(5):
        box(s*.398,.681,j*.135-.58,.044,.346,.078,'936842')
casing(.16,.524,0,.731,.402,.278,.061,'56645b')
casing(.521,.558,0,.731,.31,.185,.036,rubber)
for j in range(5):box((j-2)*.087,.728,.569,.044,.138,.025,'6dffce')
exec(props[props.index('casing(-.588'):props.index('glove(0)')])
finish('Choir')
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','revenant.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
