"""First-person game art in arbitrary local units. Shared Blender kit helpers."""
import os
src=open(os.path.join(ROOT,'tools','forge.py')).read().split('# Single guideway.')[0]
exec(src.replace('Ossuary | foundry','Ossuary | stage props'))
charcoal='222729';rubber='171c20';leather='50372a'; hide='6b4833';stitch='b79869'
amber='ff8136'; nickel='abb5b4'; enamel='405153'; brass='b67333'
# Coloured polygonal bands give soft silhouettes and painted seams.
def wrap(a,b,w,d,c):
    rod(a,b,w,c,d,n=14)
# The cuff follows a separate wrist joint, keeping its other end below the camera.
wrap((0,0,0),(0,0,.405),.347,.427,leather)
wrap((0,0,.246),(0,0,1.),.424,.52,'353a39')
for j in range(3):
    t=.205+.086*j
    wrap((0,0,t),(0,0,t+.082),.433+.015*j,.442+.015*j,[rubber,brass,leather][j])
for j in range(3):
    t=.57+.133*j
    wrap((0,0,t),(0,0,t+.022),.48+j*.016,.483+j*.016,iron)
finish('Cuff')
# Each object includes its own posed glove, in the same art coordinates.
def pad(x,y,z,w,h,d,c,n=14):
    start=len(vs)
    for j in range(9):
        t=-pi*.496+pi*.992*j/8
        for k in range(n):
            a=2*pi*k/n
            vs.append((x+w*cos(a)*cos(t),y+h*sin(t),z+d*sin(a)*cos(t)))
    for j in range(8):
        for k in range(n):
            a=start+j*n+k;b=start+j*n+(k+1)%n
            face([a,a+n,b+n,b],c)
def glove(kind):
    tight=kind==1
    ox=.02 if tight else 0
    # Fitted palm, wrist gusset and fluted back panels.
    pad(.193,-.054,.128,.306,.458,.319,'46352b')
    pad(.144,-.126,.328,.345,.375,.314,'493d32')
    pad(.256,-.032,.188,.262,.407,.32,'2b2c27')
    for i in range(4):
        y=.272-i*.19
        tip=-.248+.027*i
        bend=-.32+.03*i
        if not tight and i==0: bend-=.172; y+=.01
        if kind==2:bend+=.034
        a=(.318,y,.106)
        b=(.286,y,-.143)
        c=(.146,y,bend)
        d=(tip+.065,y-.02,bend+.038)
        e=(tip,y-.023,-.063)
        f=(tip+.01,y-.04,.095)
        q=.111 if i<3 else .10
        for k,(p,t) in enumerate(zip([a,b,c,d,e],[b,c,d,e,f])):
            color=['504235','644732','61432e','372d28','242726'][k]
            wrap(p,t,q,q*.975,color)
            pad(*p,q*1.04,q,q,color,10)
            wrap(V(p).lerp(V(t),.68),V(p).lerp(V(t),.78),q*1.034,q*1.044,rubber)
        pad(*f,q,.085,.091,rubber,10)
        pad(.396,y-.013,-.086,.091,.089,.16,'292b2a',12)
        for x in [.434,.449]:
            pad(x,y,.027,.017,.025,.023,stitch,7)
    # Thumb wraps across the fist, on the visible face.
    pad(-.108,.03,.325,.228,.322,.212,'644732')
    a=(-.153,.057,.367)
    b=(-.32,.227,.202 if tight else .25)
    c=(-.33,.267,-.103 if tight else -.19)
    if kind==2:b=(-.292,.221,.19)
    wrap(a,b,.17,.135,hide)
    pad(*b,.146,.145,.154,'725439')
    wrap(b,c,.142,.118,leather)
    for i in [.25,.39,.63]:
        wrap(V(b).lerp(V(c),i),V(b).lerp(V(c),i+.06),.145-i*.018,.145-i*.018,'2a2925')
    wrap(V(b).lerp(V(c),.64),c,.136,.119,rubber)
    pad(*c,.113,.108,.12,charcoal)
    for i in range(9):
        t=i/8
        pad(-.24+t*.26,.023-.194*t,.481+t*.116,.012,.012,.019,stitch,7)
    wrap((-.115,-.172,.505),(-.115,-.172,.557),.041,.036,brass)
# Stylised foundry sidearm, with a worn metal casing and amber charging glyphs.
def casing(z0,z1,x,y,w,h,cut,c):
    ring=[(-w+cut,-h),(w-cut,-h),(w,-h+cut),(w,h-cut),(w-cut,h),(-w+cut,h),(-w,h-cut),(-w,-h+cut)]
    i=len(vs)
    for z in [z0,z1]:
        for a,b in ring:vs.append((a+x,b+y,z))
    for k in range(8):
        u=(k+1)%8
        face([i+k,i+u,i+8+u,i+8+k],c if k%2==0 else rim)
    face(list(range(i+7,i-1,-1)),c)
    face(list(range(i+8,i+16)),c)
casing(-.167,.187,0,.022,.22,.55,.042,rubber)
casing(-1.96,.28,0,.508,.284,.216,.07,charcoal)
casing(-1.83,.382,0,.79,.318,.228,.075,enamel)
casing(-1.86,-1.64,0,.78,.344,.246,.072,brass)
casing(-1.63,-1.58,0,.78,.34,.24,.07,iron)
casing(.24,.448,0,.787,.329,.228,.082,steel)
casing(.448,.479,0,.78,.269,.176,.066,rubber)
casing(.477,.489,0,.782,.206,.109,.036,iron)
for x in [-.212,.212]:
    box(x*1.04,.945,.457,.063,.021,.02,brass)
    box(x*1.52,.766,-.87,.036,.164,.947,black)
    box(x*1.52,.747,-1.18,.047,.082,.262,ochre)
    box(x*1.46,.557,-.612,.025,.061,1.99,nickel)
    for j in range(7):
        box(x*1.55,.82,.18-.081*j,.018,.275,.041,rubber)
        box(x*1.47,.946,.18-.081*j,.024,.023,.051,slab)
    for z in [-1.47,-.462,.321]:
        rod((0,.803,z),(x*1.63,.803,z),.047,brass,n=8)
# A worn display, inset bolts and an open arch for the in-game reticle.
for j in range(2):box(-.061+j*.122,.78,.497,.083,.036,.012,amber)
for x in [-.205,.205]:
    for y in [.697,.87]:
        rod((x,y,.462),(x,y,.491),.022,nickel,n=8)
box(0,1.025,-.631,.34,.017,1.41,iron)
for i in range(5):box(0,1.038,-1.35+i*.138,.213,.012,.043,brass)
box(0,.294,-.859,.283,.106,1.228,leather)
casing(-.588,-.104,0,1.048,.356,.059,.028,iron)
arch=[(-.351,1.064),(-.351,1.525),(-.276,1.624),(-.172,1.666),(.172,1.666),(.276,1.624),(.351,1.525),(.351,1.064)]
for (x,y),(u,v) in zip(arch,arch[1:]):
    rod((x,y,-.254),(u,v,-.254),.051,charcoal,n=8)
    rod((x,y,-.418),(u,v,-.418),.046,rubber,n=8)
    rod((x,y,-.202),(u,v,-.202),.012,'93836d',n=6)
    face0=len(vs)
    vs.extend([(x,y,-.418),(u,v,-.418),(u,v,-.254),(x,y,-.254)])
    face([face0+i for i in range(4)],iron)
for s in [-1,1]:
    box(.353*s,1.137,-.34,.12,.175,.325,enamel)
    rod((s*.35,1.149,-.19),(s*.35,1.149,-.15),.038,brass,n=10)
    for j in range(3):box(.343*s,.696,-.826+j*.121,.015,.029,.065,nickel)
glove(0)
finish("Ember")
# Asymmetric chipped edge and beaten brass spine.
rod((0,-.62,0),(0,.54,0),.225,leather,n=12)
for i in range(10):
    y=-.598+i*.127
    rod((0,y,0),(0,y+.05,0),.235,black,n=12)
rod((0,.434,0),(0,.557,0),.302,brass,n=10)
box(0,.56,0,.865,.089,.226,rubber,.03)
box(-.397,.585,0,.142,.114,.231,brass,.03)
profile=[(-.254,.6),(.228,.6),(.228,1.824),(.184,2.124),(-.014,2.584),(-.146,2.313),(-.218,2.051),(-.247,1.64),(-.214,1.59),(-.249,1.52)]
idx=len(vs)
for x,y in profile:vs.append((x,y,0))
for s in [-1,1]:
    o=len(vs)
    for x,y in profile:vs.append((x*.67,.61+(y-.61)*.944,.051*s))
    face(list(range(o,o+len(profile))),rim)
    for i in range(len(profile)):
        j=(i+1)%len(profile)
        face([idx+i,idx+j,o+j,o+i],nickel if i>=4 else '767e78')
    box(.055,1.172,.055*s,.048,1.035,.012,iron)
    for j in range(3):box(-.074,.771+j*.081,.058*s,.103,.026,.013,ochre,.26)
rod((0,-.67,0),(0,-.579,0),.266,brass,n=10)
glove(1)
finish("Shard")
# Abstract, self-contained recovery ampoule and station aid box.
rod((0,-.47,0),(0,1.11,0),.193,slab,n=12)
rod((0,.416,0),(0,1.04,0),.208,spore,n=14)
for y in [.387,1.018,1.16]:
    rod((0,y,0),(0,y+.126,0),.228,iron,n=14)
for i in range(5):box(-.045,.489+i*.108,.208,.132,.031,.018,pale)
rod((0,1.29,0),(0,1.39,0),.12,ochre,.09,n=12)
glove(2)
finish("Ampoule")
box(0,.365,0,1.05,.72,.679,iron)
box(0,.725,0,1.08,.104,.698,'447966')
for s in [-1,1]:
    box(.388*s,.38,0,.054,.784,.728,pale)
    box(0,.387,.349*s,.422,.126,.02,spore)
    box(0,.387,.349*s,.125,.431,.02,spore)
    box(.53*s,.379,0,.033,.124,.399,spore)
    box(.53*s,.379,0,.033,.399,.128,spore)
for x in [-.24,0,.24]:
    rod((x,.736,0),(x,.944,0),.064,spore,n=10)
    rod((x,.944,0),(x,.993,0),.071,pale,n=10)
finish("AidCase")
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','props.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
