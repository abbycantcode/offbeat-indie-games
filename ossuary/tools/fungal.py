"""Original, vertex-coloured fruiting bodies for THE OSSUARY LINE. Run in Blender."""
import os
src=open(os.path.join(ROOT,'tools','forge.py')).read().split('# Single guideway.')[0]
exec(src.replace('Ossuary | foundry','Ossuary | colony'))
rng.seed(9)
maroon='542525'; cork='b34620'; vein='e99557'; milk='e8d5a4'; wax='efb569'
silt='675646'; glow='84ffbc'; acid='f7db92'; pitch='191314'; seed='56ffc9'
def thread(a,b,w,c,steps=7,whip=.08):
    a,b=V(a),V(b)
    last=a
    noise=V((r(-1,1),r(-1,1),r(-1,1)))*whip
    for k in range(1,steps+1):
        t=k/steps
        end=a.lerp(b,t)+noise*sin(t*6.283)
        rod(last,end,w*(1.-.86*(t-1/steps)),c,w*(1.-.86*t),4)
        last=end

# Irregular fan with a rolled cream lip, rust bands and radial gills.
def conk(origin,rad,tilt,spread=.99,roll=0.,lobes=15):
    center=V(origin)
    start=len(vs)
    phase=r(0,6)
    for i in range(lobes+1):
        u=i/lobes
        a=(2*u-1)*spread*1.34
        swell=(.82+.18*sin(u*pi))*(1+.048*sin(phase+u*39)+.057*cos(u*18))
        for f,y in [(.025,-.06),(.42,.12),(.75,.17),(.94,.15),(1.,.126),(.997,.059),(.91,.01),(.44,-.068),(.025,-.096)]:
            x=sin(a)*f*swell
            z=cos(a)*f*swell
            h=y+f*(.1*sin(9*a+phase)+.06*sin(4*a)+.13*(1-cos(a)))
            yy=h*cos(tilt)+z*sin(tilt)
            zz=z*cos(tilt)-h*sin(tilt)
            vs.append(center+V((x*cos(roll)-yy*sin(roll),yy*cos(roll)+x*sin(roll),zz))*rad)
    for i in range(lobes):
        k=start+i*9
        for j,c in enumerate([maroon,'983722',cork if i%3 else 'd56528',wax,milk,vein,'96512d' if i%2 else 'ba8050',silt]):
            face([k+j,k+j+1,k+10+j,k+9+j],c)
        if i%2==0:rod(vs[k+7],vs[k+5],rad*.014,milk,rad*.007,3)
def stalk(x,y,z,h,slant):
    a=V((x,y,z));b=a+V((slant*.41,.46*h,.13*h));d=a+V((slant,h,.23*h))
    rod(a,b,.044,silt,.033,5);rod(b,d,.035,wax,.019,5)
    orb(*d,.036,.087,.036,pick([milk,glow,acid]),5)

# Raised branching networks cling to pipes, concrete and doorframes.
for variant in range(3):
    # Irregular mass behind the branches seats them into the masonry.
    orb(0,0,-.121,.72,.84,.32,'59352c',10)
    for j in range(8):
        a=j*pi*.25
        rod((0,0,-.29),(1.1*cos(a),.84*sin(a),-.08),.235,silt,.034,6)
    for k in range(18):
        a=2*pi*k/18+r(-.15,.15)
        p=V((0,0,.06))
        reach=r(.66,2.04)
        w=r(.036,.099)
        for j in range(6):
            a+=r(-.54,.54)
            q=p+V((cos(a),sin(a),0))*reach/6
            q.z=r(.017,.095)
            rod(p,q,w,pick([silt,'a48160','bda680']),w*.73,5)
            if j in [2,4]:
                b=a+pick([-1,1])*r(.34,1.22)
                thread(q,q+V((cos(b),sin(b),0))*r(.31,.69),w*.68,milk,4,.041)
            w*=.73;p=q
    for j in range(26):
        a=r(0,6.28);d=r(.06,.75)
        rad=r(.08,.31)*(1.-d*.53)
        orb(d*cos(a),d*sin(a),.11,rad,rad,rad*.75,pick([maroon,'81513b','a25734','8d5636']),6)
    if variant<2:
        for j in range(12 if variant==0 else 7):
            y=r(-.77,.93);x=r(-.77,.77)
            conk((x,y,.166),r(.17,.62),r(.04,.76),roll=r(-.67,.67))
    if variant!=0:
        for j in range(27):
            x=r(-.61,.61)
            stalk(x,r(-.51,.51),r(.09,.31),r(.19,.76),x*.64)
    for j in range(20):
        a=r(0,6.28);q=r(.3,.93)
        orb(q*cos(a),q*sin(a),.172,.028,.038,.034,seed if j%3==1 else wax,5)
    finish(['SaltBracket','SaltWhorl','SaltReed'][variant])

# Suspended filaments with pointed fruits at the ends.
for j in range(16):
    x=r(-1.31,1.31);z=r(-.4,.4);h=r(.57,2.02)
    thread((x,0,z),(x,-h,z+.14),r(.014,.043),pick([milk,silt,wax]),8,.067)
    orb(x,-h,z+.14,.047,.13,.05,pick([vein,cork,seed]),5)
    for k in range(3):
        p=V((x,-r(.3,h),z+.08))
        thread(p,p+V((r(-.16,.16),-.25,.04)),.013,milk,4,.014)
finish('SaltSilk')
# The Fold. A dark vertical rent surrounded by ears, with bone gills hanging beneath.
orb(0,.012,0,.257,.312,.209,maroon,10)
orb(0,-.036,.123,.139,.228,.109,pitch,9)
for s in [-1,1]:
    for i in range(6):
        f=i/5
        conk((s*(.077+f*.034),-.102+.32*f,.094),.193+.12*f,.85+.32*f,.87,-s*(.85-.4*f),12)
        thread((s*.104,-.038+i*.04,.19),(s*.044,-.174+i*.034,.254),.013,milk,4,.012)
        stalk(s*.099,.14,.04,.21+r(0,.24),s*r(.08,.42))
        orb(s*.064,.068-i*.026,.252,.012,.014,.014,seed if i<3 else wax,5)
    for j in range(4):
        x=s*r(.086,.21)
        thread((x,-.113,.091),(x+s*.036,-r(.25,.51),.173),.022,vein,5,.043)
finish('SaltCanticle')
for s in [-1,1]:
    for i in range(5):
        conk((.105*s,.24+i*.068,-.125),.164+i*.03,.38,.93,-s*.55,9)
    for j in range(7):
        x=s*r(.03,.25)
        thread((x,.52,-.16),(x*1.56,r(-.36,.06),-.31),.033,silt,6,.056)
finish('SaltShroud')
# A missing conductor's outline pressed into the wall. The lamps in the old
# breathing mask are dark. Shelf fungi have replaced the top of the helmet.
for i in range(21):
    a=i*2.4
    x=sin(a)*r(.19,.64);y=cos(a)*r(.45,1.03)
    thread((x*.33,y*.33,.04),(x*2.14,y*1.71,.032),r(.021,.061),pick([silt,vein,'936643']),9,.092)
    orb(x,y,.026,.184,r(.11,.39),.21,pick([maroon,'674039','5d4132']),8)
orb(0,.13,.18,.32,.47,.244,'373a31',12)
orb(.06,-.31,.147,.267,.263,.206,'4d4535',10)
for s in (-1,1):
    a=(s*.23,.354,.18)
    b=(s*.59,.14+.4*s,.224)
    c=(s*.7,.49+.44*s,.23)
    rod(a,b,.134,'464638',.083,9)
    rod(b,c,.099,'555446',.065,8)
    orb(*a,.142,.155,.147,iron,8)
    orb(*b,.097,.105,.111,silt,8)
    orb(*c,.092,.118,.063,'9a8065',8)
    for j in range(5):
        dx=(j-2)*.043
        d=(c[0]+1.47*dx,c[1]+.24-.026*abs(j-2),c[2]-.036)
        thread((c[0]+dx,c[1]+.035,c[2]),d,.021,milk,4,.016)
        thread(d,(d[0]+dx,d[1]+.21,d[2]-.17),.014,vein,5,.03)
    rod((.12*s,-.39,.184),(.249*s,-.73,.216),.137,'444638',.093,8)
    for j in range(7):
        y=.33-j*.057
        thread((0,y,.421),(.28*s,y+.052,.311),.022,milk,5,.021)
    rod((.183*s,.417,.36),(.14*s,-.196,.372),.045,ochre,.053)
    for k in range(4):
        conk((s*.29,.362-.072*k,.209),.19-.014*k,.53,roll=-s*.61,lobes=10)
    for k in range(4):
        conk((s*.16,-.43-.113*k,.165),.22,.41,.91,-s*.32,10)
orb(-.046,.589,.201,.218,.249,.214,silt,11)
orb(-.046,.633,.324,.197,.121,.133,'181f1d',11)
orb(-.047,.526,.389,.102,.096,.105,iron,9)
rod((-.042,.512,.461),(-.042,.512,.535),.086,'776253',.09,10)
rod((-.042,.512,.531),(-.042,.512,.554),.067,pitch,.067,10)
for k in range(9):
    x=r(-.21,.11)
    conk((x,.76+r(-.057,.054),.234),r(.103,.256),r(.45,1.31),.82,-x*3.1,11)
    stalk(x,.75,.235,r(.16,.42),x*1.77)
finish("WallCast")
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','fungal.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
