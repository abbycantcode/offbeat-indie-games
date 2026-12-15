"""Native kit. Work in game coordinates, reuse the campaign's cubic tendrils and colour pipeline."""
import os
ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../..'))
exec(open(os.path.join(ROOT,'tools','revenant.py')).read().split('# The web persists')[0].replace('Ossuary | revenant','Ossuary | aftergrowth'))
rng.seed(712435)
leaves=['425125','4e642c','627736','778749','394622','8c8241','406342','b3954d']
stem='594924'
def leaf(p,d,w,c,axis=None):
    d=V(d)
    across=(d.cross(axis or V((.33,1,.15)))).normalized()*w
    norm=across.cross(d).normalized()
    k=len(vs)
    for t,f in [(0,.03),(.34,1),(.68,.68),(1,.015)]:
        a=p+t*d+V((0,1,0))*(d.length*.14*sin(t*pi))
        vs.extend([a-across*f,a+norm*w*.38*f,a+across*f])
    for j in range(3):
        for u in [0,1]:
            a=k+3*j+u
            face([a,a+3,a+4,a+1],c)
def ivy(n,h):
    for j in range(n):
        p=V((r(-.78,.78),0,r(-.21,.21)))
        long=r(.3,1)*h
        for i in range(1,13):
            q=p+V((r(-.064,.064)+.058*sin(i*.72+j),-long/12,r(-.046,.046)))
            rod(p,q,.012 if j%2 else .007,stem,n=3)
            for k in [-1,1]:
                leaf(p,(r(.06,.17)*k,r(-.175,.045),r(-.088,.13)),r(.04,.087),pick(leaves),V((0,0,1)))
            p=q
ivy(12,2.8)
bake('Ivy')
for j in range(10):
    a=j*2.4;rad=r(.37,.76);h=r(.24,.73)
    p=V((0,0,0))
    along=V((cos(a),0,sin(a)))
    side=V((-sin(a),0,cos(a)))
    color=pick(leaves)
    for i in range(1,10):
        t=i/9
        q=along*rad*t+V((0,h*sin(t*2.32),0))
        rod(p,q,.007,stem,n=3)
        for s in [-1,1]:
            if i>1:leaf(p,along*.102+side*s*.17*(1.-t*.78)+V((0,.04,0)),.036*(1.-t*.57),color)
        p=q
bake('Fern')
for j in range(108):
    p=V((r(-.7,.7),0,r(-.27,.27)))
    h=r(.105,.46)
    q=p+V((r(-.13,.11),h,r(-.14,.14)))
    k=len(vs)
    w=V((.012,0,.006))
    vs.extend([p-w,p+w,q+w,q-w,q+V((.14,.22,0))*h*2])
    c=pick(leaves)
    face([k,k+1,k+2,k+3],c)
    face([k+3,k+2,k+4],c)
    if j%16==0:
        rod(q,q+V((.03,.138,0)),.015,'c9a567',.006,4)
bake('Rush')
# Bent, wind-thinned birch, seen in silhouette over apartment roofs.
def branch(p,v,w,n):
    q=p+v
    rod(p,q,w,'635444' if n>0 else '3a3328',w*.52,6 if n>1 else 4)
    if n:
        for i in range(3):
            a=r(0,6.28)
            branch(p.lerp(q,r(.63,1.)),(v*.45+V((cos(a)+.4,r(.06,.7),sin(a)))*v.length*.49),w*.57,n-1)
    else:
        for j in range(6):
            a=r(0,6.28)
            leaf(p.lerp(q,r(0,1)),(.48*cos(a),r(-.23,.22),.48*sin(a)),.18,pick(leaves))
branch(V((0,0,0)),V((.28,3.78,.23)),.245,3)
bake('Birch')
for j in range(12):
    a=r(0,6.28)
    s=r(.36,1)
    x,z=cos(a)*s,sin(a)*s
    cord([(0,.99,0),(x*.5,.12,z*.5),(x,.05,z),(x*1.35,.007,z*1.35)],[.076,.116,.041,.002],pick([silt,cork,'5a3624']),5,7)
for j in range(5):
    x,z=r(-.19,.19),r(-.2,.2)
    h=r(.85,1.78)
    cord([(x,0,z),(x*1.5,.76,z*1.6),(-x,1.,z),(x,h,z)],[.146,.22,.084,.035],pick(['885331','47372b','6a472d']),8,10)
    for i in range(5):
        t=i/5
        conk((x,h*(.27+.72*t),z),r(.21,.51)*(1.-.32*t),r(.01,.7),r(.77,1.6),r(-.96,.94),11)
for i in range(22):
    a=i*2.39
    x,z=cos(a)*.28,sin(a)*.28
    y=r(.2,1.4)
    rod((x*.61,y-.14,z*.61),(x*1.22,y,z*1.22),.019,wax,.009,n=4)
    orb(x*1.22,y,z*1.22,.032,.067,.032,pick([glow,seed,acid]),6)
bake('Garden')
# A face whose upper half has grown into an ear-like spiral.
orb(0,.011,0,.159,.218,.16,'886445',16)
orb(.015,-.096,.146,.087,.134,.069,'291719',15)
for s in [-1,1]:
    cord([(s*.13,.035,.084),(s*.163,-.06,.198),(s*.077,-.29,.244),(0,-.19,.188)],[.056,.038,.028,.018],'c3a47d',9)
    for j in range(6):
        x=s*(j*.011+.003)
        for y,dy in [(-.046,-.027),(-.181,.017)]:
            rod((x,y,.205),(x,y+dy*r(.64,1.62),.22),.008,milk,.003,n=5)
    for j in range(8):
        x=s*r(.012,.14)
        cord([(x,-.019,.119),(x*1.84,.082,.148),(x*.5,-.23,.24),(2*x,r(-.26,-.086),.25)],[.021,.016,.008,.001],pick([maroon,silt,vein]),6,9)
for j in range(14):
    a=j*.52
    t=j/14
    x=cos(a)*(.12+t*.099)
    y=.116+sin(a)*.105+.108*t
    conk((x,y,.006),r(.17,.29),r(.66,1.2),r(.7,1.15),-cos(a)*1.09,21)
for j in range(27):
    x=r(-.19,.21)
    a=r(.07,.25)
    end=(1.96*x,r(.29,.56),r(-.21,.13))
    cord([(x*.3,a-.04,.024),(x*1.35,a+.053,.19),(x,a+.23,-.21),end],[.017,.017,.007,.001],pick([cork,maroon,silt]),5,8)
    orb(*end,.012,.025,.016,pick([acid,glow]),6)
    orb(x,a,.17,.026,.027,.028,pick([cork,silt,acid]),7)
bake('Receiver')
for s in (-1,1):
    for j in range(8):
        t=j/8
        x=s*(.137+.13*t)
        y=.16+.41*t
        cord([(s*.014,y,.15+t*.113),(x*.63,y+.027,.24+t*.107),(x*1.17,y+.04,.134),(x*1.02,y-.064,-.078)],[.016,.031,.025,.015],pick([wax,'bd8a61','91624e']),7,10)
    for j in range(13):
        x=s*r(.056,.26);y=r(.29,.67)
        cord([(x,y,.155),(x*1.6,y-.1,.236),(x*.65,y-.247,.24),(x*1.2,y-.4,.16)],[.018,.035,.004,.002],pick([silt,maroon,cork]),5,7)
    for j in range(6):
        conk((s*r(.12,.22),.49+j*.028,-.025),r(.095,.239),r(.2,1.48),.88,-s*r(.18,1.02),12)
for j in range(17):
    a=j*2.39
    x,z=.18*cos(a),.154*sin(a)
    cord([(x,.18,z),(x*1.13,-.04,z*1.27),(x*1.48,-.18,z*.83),(x*1.25,r(-.39,-.12),z*1.76)],[.053,.032,.013,.001],pick([steel,'413933','716343']),5,6)
bake('Mantle')
for j in range(9):
    a=j*2.39
    x,z=.086*cos(a),.081*sin(a)
    cord([(x,0,z),(x*1.26,-.13,z*1.39),(x,-.23,z*1.22),(x*.67,-.446,z*.7)],[.032,.023,.019,.009],pick([maroon,silt,'b5866b','864634']),5,8)
for j in range(6):
    conk((.067,-.048*j,.035),r(.061,.136),r(.51,.96),.82,r(-.8,.7),9)
bake('Sinew')
# Platform ephemera.
for j in range(35):
    x,z=r(-1,1),r(-.65,.65)
    if j%3:
        orb(x,r(0,.03),z,r(.029,.145),r(.015,.078),r(.043,.11),pick([slab,rim,steel,iron,rust]),5)
    else:
        leaf(V((x,.014,z)),(r(-.12,.15),.001,r(-.15,.12)),.047,pick(['ba8134',ochre,stem]))
for j in range(4):
    x,z=r(-.74,.74),r(-.31,.31)
    box(x,.027,z,.159,.003,.225,'c6b992',r(-.11,.11))
    for i in range(6):box(x-.03,.035,z-.064+.016*i,r(.051,.076),.003,.004,rim)
finish('Litter')
box(0,.201,0,1.12,.397,.7,'533b28')
box(0,.294,0,1.132,.026,.719,ochre)
for x in [-.35,.35]:
    box(x,.21,0,.07,.412,.721,'282423')
    box(x,.28,.37,.097,.112,.021,'b28d4d')
for x in [-.13,.13]:box(x,.248,.413,.029,.044,.121,steel)
box(0,.248,.466,.266,.044,.049,steel)
box(-.116,.158,.357,.26,.127,.022,pale,-.257)
box(.231,.071,.53,.17,.133,.211,'382e25')
box(.231,.037,.64,.178,.067,.211,black)
rod((-.417,.091,.54),(-.44,.091,.732),.093,iron,n=12)
rod((-.42,.091,.568),(-.44,.091,.7),.096,rust,n=12)
finish('Baggage')
# Overhead service bundle with junction loops and insulators.
for j in range(6):
    x=r(-.7,.7)
    cable((x,0,-2),(x+.1,0,2),r(.19,1.43),r(.009,.026),pick([iron,black,rust,steel]),13)
box(0,0,0,1.12,.05,4.,rim)
for x in [-.51,.51]:
    box(x,.01,0,.076,.143,4,iron)
    for j in range(6):box(x,-.036,j*.67-1.7,.092,.079,.086,ochre)
finish('Duct')
# Scrap twirls out of the fictional Ember and Choir props.
rod((0,-.026,0),(0,.026,0),.014,'c89642',n=12)
rod((0,-.023,0),(0,-.016,0),.017,'d79b53',n=12)
rod((0,.021,0),(0,.027,0),.011,black,n=12)
finish('Brass')
# Visible repairs on the player's glove, frayed stitches, copper induction loops.
for i in range(13):
    a=i/13
    p=(-.23+.25*a,.023-.195*a,.49+.113*a)
    rod(p,(p[0]+.018,p[1]-.028,p[2]+.003),.006,'c6aa7d',n=5)
for i in range(6):
    y=-.034*i
    cord([(-.25,y,.4),(-.13,y+.16,.61),(.08,y+.116,.67),(.28,y,.574)],[.008,.006,.008,.003],pick([iron,'846548']),5,9)
finish('Sutures')
for i in range(8):
    box(-.352,.762,-.37-.111*i,.032,.044,.062,'bb834c' if i%2 else 'a65a2a',-.28)
for s in (-1,1):
    for j in range(5):
        y=1.19+j*.06
        rod((s*.35,y,-.166),(s*.35,y+.021,-.166),.056,steel if j%2 else 'a37545',n=10)
    for j in range(3):
        x=s*(.205-j*.046)
        box(x,.876,.492,.014,.042,.01,'c89642',-.24)
    cord([(s*.34,.76,-.13),(s*.42,.57,.28),(s*.12,.44,.52),(s*.198,.606,.48)],[.021,.022,.018,.016],'875335',8,18)
finish('Filigree')
exec(open(os.path.join(ROOT,'linux','tools','ruins.py')).read())
exec(open(os.path.join(ROOT,'linux','tools','relics.py')).read())
exec(open(os.path.join(ROOT,'linux','tools','signal_bridge.py')).read())
exec(open(os.path.join(ROOT,"linux","tools","last_service.py")).read())
out=os.path.join(ROOT,'linux','media','aftergrowth.glb')
bpy.ops.export_scene.gltf(filepath=out,use_selection=True,export_animations=False,export_materials='NONE')
bpy.data.libraries.write(os.path.join(ROOT,'.cache','Aftergrowth.blend'),{col},compress=True)
