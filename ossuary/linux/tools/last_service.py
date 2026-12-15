"""An abandoned relief train, the water co-op and close-up creature sculpts.
Authoring space is shared with aftergrowth.py. Front faces point down +Z.
"""
rng.seed(42398)
enamel,cream,tar,light='a13726','ded1a8','17191a','ffce77'
zinc='69716d'
# Six bays, splintered glazing, ribbed footwell, seats and overhead grab loops.
box(0,.02,0,2.86,.29,13.92,steel)
box(0,-.25,0,1.98,.39,12.4,tar)
box(0,2.85,0,2.82,.23,14.,zinc)
box(0,2.995,0,2.42,.15,13.91,iron)
for s in (-1,1):
    x=1.395*s
    box(x,.67,0,.09,1.11,13.93,enamel)
    box(x,2.57,0,.11,.32,13.98,cream)
    for y,w,c in [(.19,.087,tar),(.76,.062,cream),(.86,.032,cream),(1.21,.113,cream),(2.39,.114,iron),(2.82,.061,rust)]:
        box(x*1.016,y,0,.11,w,14,c)
    for i in range(7):
        z=-6.93+2.31*i
        box(x,1.8,z,.11,1.17,.19,cream)
        if i==6:break
        box(x,2.14,z+1.155,.09,.052,2.18,steel)
        box(x,2.268,z+1.155,.047,.19,2.12,'49595a')
        if i in [1,4]:
            for a in [-1,1]:
                box(x*1.044,1.37,z+1.155+.43*a,.07,2.56,.8,steel)
                box(x*1.078,1.37,z+1.155+.43*a,.03,2.47,.74,enamel)
                box(x*1.094,1.72,z+1.155+.43*a,.032,.92,.58,tar)
                box(x*1.116,1.11,z+1.155+.27*a,.042,.23,.054,cream)
            box(x*1.05,.04,z+1.155,.46,.08,1.83,iron)
        else:
            for j in range(7):
                l=z+.12+j*.29
                k=len(vs)
                vs.extend([(x,1.27,l),(x,1.27,l+.29),(x,1.27+r(.02,.32),l+.18)])
                face([k,k+1,k+2],'738e86')
            for j in range(3):
                l=z+.48+j*.7
                box(s*.975,.58,l,.62,.192,.64,'38453d')
                box(s*1.2,.94,l,.16,.66,.64,'727552',s*.12)
                rod((s*.79,2.65,l),(s*.79,2.28,l),.016,rim,n=4)
                box(s*.79,2.25,l,.23,.046,.041,'d69b47')
            if i in [0,3]:box(s*.77,2.7,z+1,.094,.073,1.32,light)
        for j in range(8):
            y=r(.27,1.1)
            box(x*1.047,y,z+r(.06,2.05),.013,r(.036,.32),r(.01,.08),pick([rust,'6a3827',steel]))
    rod((s*.69,2.54,-6.6),(s*.69,2.54,6.6),.03,slab)
    for z in [-5.26,-4.,4.,5.26]:
        rod((s*.54,-.57,z),(s*1.21,-.57,z),.44,tar,n=14)
        rod((s*1.21,-.57,z),(s*1.29,-.57,z),.19,rust,n=10)
    box(s*1.25,-.54,0,.157,.16,11.,iron)
    box(0,.69,s*6.94,2.79,1.21,.15,enamel)
    box(0,2.52,s*6.94,2.8,.43,.12,cream)
    box(0,2.57,s*7.018,1.73,.31,.088,tar)
    for x in [-1.32,0,1.32]:box(x,1.81,s*6.94,.134,1.11,.135,cream)
    for x in [-.99,.99]:
        rod((x,.9,s*7.02),(x,.9,s*7.14),.197,tar,n=14)
        rod((x,.9,s*7.14),(x,.9,s*7.154),.128,light if x>0 else '582e26',n=14)
        rod((x*.456,1.26,s*7.056),(x*1.1,1.95,s*7.056),.019,iron,n=4)
        rod((x*.72,1.53,s*7.078),(x*1.27,2.12,s*7.078),.022,tar,n=4)
    box(0,.136,s*7.022,2.7,.19,.28,black)
    for x in range(11):box(-1.19+x*.238,.206,s*7.174,.115,.18,.02,'d09536',-.47)
for i in [-4.6,.4,4.6]:
    box(0,3.17,i,1.7,.33,1.66,slab)
    for j in range(12):box(0,3.348,i-.683+.126*j,1.57,.058,.041,tar)
for i in range(13):
    x,z=r(-1.38,1.11),r(-6.,6.)
    for j in range(11):
        leaf(V((x,3.,z)),(r(-.55,.55),r(.24,.85),r(-.62,.61)),r(.08,.21),pick(leaves))
finish('ReliefCar')
# Independent trestle so the carriage can lean off the track.
box(0,-1.38,0,3.53,.45,17.8,rim)
for s in (-1,1):
    box(s*1.45,-2.13,0,.19,.87,17.8,steel)
    box(s*1.45,-2.52,0,.38,.099,17.8,rust)
    box(s*.88,-1.09,0,.134,.19,17.8,steel)
    for i in range(13):
        z=-8.55+1.38*i
        rod((s*1.61,-1.64,z),(s*1.61,-2.48,z+.61),.072,rust,n=4)
        rod((s*1.61,-2.48,z+.61),(s*1.61,-1.64,z+1.38),.072,rust,n=4)
    for i in range(9):
        x=r(-1.62,1.66)
        rod((x,-1.59,8.8*s),(x+r(-.53,.37),r(-3.14,-1.62),s*r(9.,10.7)),.021,rust,n=4)
    box(0,-10.91,5.45*s,1.78,17.41,1.62,slab)
    box(0,-2.81,5.45*s,4.2,.7,2.11,iron)
    for j in range(3):cable((-1.6,-2,5.6*s),(-1.7,-1.56,-.5*s),r(1.,4.25),.03,black)
finish('Trestle')
# Water co-op. Bent hoop bands and an exterior ladder leading to the tank.
for s in (-1,1):
    for t in (-1,1):
        x,z=s*1.52,t*1.52
        box(x,-4.2,z,.24,26,.24,rust)
        for y in [-5.,-1.,3.,7.]:
            rod((x,y,z),(-x,y-4.,z),.08,steel,n=4)
            rod((x,y,z),(x,y-4.,-z),.08,steel,n=4)
            box(0,y,z,3.3,.18,.15,rust)
    rod((s*.32,-1.,2.66),(s*.32,11.53,2.66),.051,rust,n=5)
for j in range(37):box(0,-.83+.327*j,2.66,.61,.045,.046,iron)
box(0,6.89,0,4.6,.29,4.6,steel)
rod((0,7.,0),(0,11.,0),2.08,'7f4f34',n=24)
for j in range(40):
    a=j*pi/20
    x,z=2.08*cos(a),2.08*sin(a)
    rod((x,7.,z),(x,11.,z),.035,steel,n=4)
for y in [7.1,7.64,8.3,9.7,10.64,10.97]:
    rod((0,y,0),(0,y+.113,0),2.14,iron,n=24)
rod((0,11.,0),(0,12.,0),2.35,'63564a',.24,n=24)
rod((0,12.,0),(0,14.,0),.081,iron,.036)
orb(0,14.,0,.134,.215,.134,'ff3010')
for j in range(5):
    cable((0,6.7,r(-1.56,1.56)),(-10.5,7.47,r(-6.,3.)),r(1.24,3.2),.032,black)
finish('CisternTower')
# The platform's lost-person board. Curled postcards, family photographs, wax,
# torn departure orders, thumbnail portraits, flat-headed nails and trailing wire.
box(0,0,0,2.42,1.61,.091,'45332a')
for s in [-1,1]:
    box(s*1.21,0,.019,.073,1.69,.12,rust)
    box(0,s*.792,.021,2.49,.078,.114,steel)
    box(s*.89,.94,.19,.055,.08,.4,steel)
    box(s*.9,-.84,.14,.042,.093,.31,rust)
box(0,.943,.334,2.12,.138,.21,iron)
box(0,.875,.35,1.96,.081,.12,light)
box(0,-.817,.162,2.46,.058,.36,steel)
for k in range(3):cable((-.96,.88,.17),(.78,.92,.23),.036+.01*k,.008,black)
for s in (-1,1):
    box(s*.65,-1.24,-.174,.114,2.34,.119,iron)
    box(s*.65,-2.35,-.154,.39,.088,.46,steel)
for j in range(22):
    x,y,z=-1.+(j%7)*.331+r(-.067,.072),.414-(j//7)*.41+r(-.08,.06),.068+j*.002
    if j==21:x,y=.11,-.55
    w,h=r(.20,.4),r(.254,.49)
    a=r(-.22,.22)
    box(x,y,z,w,h,.006,pick(['ded4ad','a6a497','b98b54','d4be8c']),a)
    def paper(u,v,c,d,color,extra=.005):
        box(x+u*cos(a)-v*sin(a),y+v*cos(a)+u*sin(a),z+extra,c,d,.003,color,a)
    paper(0,h*.38,.88*w,.03,'953724' if j%2 else iron)
    if j%3!=1:
        paper(0,h*.069,w*.6,h*.481,'473832')
        paper(0,h*.051,.072,.086,'b89a78',.009)
        paper(.01,h*.17,.09,.04,'231e1b',.012)
        paper(0,-h*.126,.104,.048,'846956',.01)
    for line in range(4 if j%3!=1 else 12):
        paper(0,-h*(.435-.052*line),r(.45,.87)*w,.007,iron)
    orb(x,y+.43*h,z+.013,.012,.012,.009,pick([red,iron,rust]),4)
for j in range(13):
    x=r(-1.13,1.09)
    h=r(.043,.183)
    rod((x,-.79,.24),(x,-.79+h,.24),.03,cream,n=7)
    if j%3==0:orb(x,-.765+h,.24,.013,.039,.014,light,5)
finish('RollCall')
# A high strip of service ceiling. Broken conduits, hoses, inspection lights.
for s in (-1,1):
    box(0,0,s*.6,8.4,.29,.16,rust)
    for k in range(30):
        box(-4.+k*.274,0,s*.695,.124,.18,.014,ochre if k%2 else black,-.39)
    for j in range(3):
        cable((s*4.,0,.55),(s*.81,.06,-.32),r(.22,1.44),r(.012,.038),pick([steel,black,rust]))
    for k in range(7):
        x=s*(.67+k*.524)
        box(x,.08,0,.09,.06,1.18,iron)
        rod((x,-.14,.6),(x,-.19,.6),.036,steel,n=5)
    box(s*2.,-.19,.27,1.,.106,.26,iron)
    box(s*2.,-.26,.27,.86,.06,.163,light)
for j in range(12):box(0,.11,-.57+j*.1,8.39,.04,.046,rim)
finish('ServiceRack')
# A single rook is instanced. The wing roots are along local X, bill faces -Z.
orb(0,0,0,.072,.075,.216,tar,7)
orb(0,.076,-.192,.065,.063,.073,tar)
rod((0,.071,-.218),(0,.043,-.309),.037,rim,.001,n=4)
for s in [-1,1]:
    for j in range(8):
        x=.169+j*.059
        k=len(vs)
        vs.extend([(s*.03,.026,-.12),(s*.039,.018,.143),(s*x,.032,.27-j*.038),(s*(x-.017),.028,.164-j*.045)])
        face([k,k+1,k+2,k+3],tar if j%2 else '252422')
    box(.034*s,0,.226,.086,.021,.195,tar)
finish('Rook')
# The crop here was growing in the filtration cloth. Sculpt folded, radially
# ridged plates, rather than scaling the original fungal crown.
def gill(start,direction,width,lobe,seedno):
    p=V(start)
    long=V(direction)
    cross=long.cross(V((0,0,-1))).normalized()
    out=cross.cross(long).normalized()
    base=len(vs)
    palette=['633223','9c432b','9c4028','c56733','b0371e','c8854a','e5bf86','efdab2']
    for i in range(9):
        t=i/8
        for j in range(lobe+1):
            u=j/lobe*2.-1.
            edge=sin(u*7.+seedno)*.046+cos(u*13.)*.052
            tip=long*t*(1.+t*edge-.19*u*u*t)
            wave=sin(t*5.5+seedno)*.025+u*u*.068+.016*(j%2)
            vs.append(p+tip+cross*(u*width*(.05+sin(2.1*t)))+out*wave*t)
    for i in range(8):
        for j in range(lobe):
            a=base+i*(lobe+1)+j
            face([a,a+1,a+lobe+2,a+lobe+1],palette[i] if j%2 or i>4 else '743023')
def split_maw():
    orb(0,0,-.044,.158,.196,.171,'472826',14)
    orb(0,-.03,.104,.122,.159,.093,'200e11',12)
    for s in [-1,1]:
        cord([(s*.103,.133,.104),(s*.213,.016,.195),(s*.079,-.24,.238),(0,-.176,.21)],[.073,.044,.02,.02],wax,8)
        for j in range(9):
            a=-1.16+.286*j
            x,y,z=s*.106*cos(a),-.027+.14*sin(a),.207
            rod((x,y,z),(x*.5,y-.033*sin(a),z+.04),.012,'dcbd88',.001,5)
            orb(x*1.3,y,z-.012,.015,.018,.013,pick(['6e311d',cork,acid]),6)
        for j in range(5):
            x=s*(.05+.029*j)
            cord([(x,0,.086),(x*2.,-.076,.256),(.014,-.29,.305),(x*1.76,r(-.29,-.087),.33)],[.016,.011,.006,.001],pick(['723226','c19064',silt]),4,8)
split_maw()
for j in range(8):
    a=.46+j*.47
    gill((.044*cos(a),.087,0),(.34*cos(a),.34*sin(a),r(-.22,.06)),.117,12,j*.67)
bake('Rosette')
# Independent lobes around two off-centre hinges, each with embedded spores.
for j in range(5):
    a=-.34+j*.43
    gill((0,0,.02*j),(cos(a)*(.347-.023*j),sin(a)*.394,.08+j*.04),.12,18,.82*j)
    for i in range(4):
        x,y=cos(a)*.25,sin(a)*.26
        end=V((x+r(.043,.21),y+r(-.058,.091),r(.073,.273)))
        cord([(0,0,.06),(x*.6,y,.292),(x*.72,y+.106,.071),end],[.012,.011,.007,.001],wax,4,6)
        orb(*end,.011,.019,.012,pick([acid,'edca62','e0c773']),5)
bake('Bladder')
split_maw()
# A different silhouette for the drowned. Frayed blue-black hood, pale ivory
# finger coral with forked branching tips and wet, luminescent hanging fruit.
for j in range(16):
    a=j*2.4
    x,z=.142*cos(a),.123*sin(a)
    reach=r(.125,.52)
    base=V((x,.052,z))
    tip=V((x*1.9-.119*reach,.12+reach,z*1.59))
    cord([base,(x,.23,z),(x*2.91,reach*.8,z*1.91),tip],[.062,.044,.026,.007],pick(['99846e','d2c995','a19578']),6,10)
    for k in range(3):
        off=V((r(-.097,.093),r(.023,.16),r(-.056,.06)))
        p=base.lerp(tip,.68+.14*k)
        rod(p,p+off,.016,'b9a571',.007,n=5)
        orb(*(p+off),.021,.043,.022,pick(['4effda','79cfa8','e2c7a4']),6)
    if z<.05:
        cord([base,(x*2.,-.06,z*1.7),(x*2.27,-.34,.061),(x*2.64,r(-.65,-.38),.114)],[.091,.076,.027,.003],pick(['334448','363a37','7c7160']),6,9)
for j in range(5):
    x=-.089+j*.043
    orb(x,.11+.045*sin(j),.176,.044,.035,.037,'56513d',8)
    orb(x,.11+.045*sin(j),.21,.024,.024,.019,'49ffca',7)
bake('Brine')
# Chitinous, fanned knuckles. Pivot at the wrist.
for j in range(5):
    x=.038*(j-2)
    cord([(0,.034,-.036),(x,-.029,.019),(x*1.6,-.205,0),(x*1.28,-.203-.052*cos(j*1.5),.127)],[.036,.027,.017,.001],pick([wax,'cea87c',silt]),6,8)
    orb(x,-.055,.014,.023,.034,.023,'8b6645',6)
bake('Hook')
# Offhand, wrist and a luminous glass charge captured separately for animation.
props=open(os.path.join(ROOT,'tools','props.py')).read()
exec(props[props.index('charcoal='):props.index('# The cuff')])
exec(props[props.index('def pad('):props.index('casing(-.167')])
glove(1)
# Mirror the skin and preserve the outward winding.
vs[:]=[(-x,y,z) for x,y,z in vs]
fs[:]=[list(reversed(f)) for f in fs]
bake('Offhand')
rod((0,-.482,0),(0,.98,0),.184,'2c3534',n=12)
rod((0,.371,0),(0,.966,0),.205,'52ffbc',n=16)
for i in [-.45,.336,.45,.511,.856,.95]:
    rod((0,i,0),(0,i+.052,0),.231,brass,n=16)
for j in range(8):
    a=j*pi*.25
    box(.202*cos(a),.68,.202*sin(a),.043,.38,.043,'292825')
rod((0,.987,0),(0,1.1,0),.16,rubber,.149,12)
finish('Ampere')
# A ceramic cistern wagon. Crossed hose couplings and a service catwalk.
box(0,-.15,0,2.8,.45,13.6,iron)
rod((0,1.42,-5.83),(0,1.42,5.83),1.347,'d5c290',n=36)
for s in [-1,1]:
    rod((0,1.42,s*5.83),(0,1.42,s*6.21),1.34,'c5ac82',.96,n=30)
    rod((0,1.42,s*6.21),(0,1.42,s*6.34),.96,'a08960',.49,n=24)
    rod((0,1.42,s*6.34),(0,1.42,s*6.45),.41,iron,n=20)
    for j in range(12):
        a=j*pi/6
        x,y=.364*cos(a),1.42+.364*sin(a)
        rod((x,y,6.452*s),(x,y,6.487*s),.03,ochre,n=5)
    box(s*1.38,1.42,0,.053,.44,11.8,'305650')
    for i in range(9):
        z=-5.83+i*1.45
        box(s*1.38,1.69,z,.035,.051,1.41,'456352')
        box(s*1.42,.16,z,.096,.47,.183,rust)
        rod((s*1.42,.33,z),(s*1.21,.85,z),.078,steel,n=4)
    for z in [-5.27,-4.,4.,5.27]:
        rod((s*.77,-.53,z),(s*1.17,-.53,z),.48,black,n=14)
        rod((s*1.17,-.53,z),(s*1.26,-.53,z),.273,rust,n=12)
    for j in range(8):
        height=.38+j*.36
        box(0,height,6.66*s,.78,.049,.05,steel)
    for x in [-.41,.41]:box(x,1.71,6.66*s,.04,3.55,.04,iron)
    for j in range(3):
        cable((s*1.08,.45,6.),(s*.74,1.5,6.86),.48+r(.43,1.04),.042,black)
    box(0,.43,s*6.74,2.72,.28,.05,rust)
    for j in range(8):box(-1.21+j*.335,.43,s*6.78,.14,.28,.02,ochre,.52)
    orb(s*1.26,.62,6.79,.09,.11,.05,red)
for i in range(9):
    z=-5.83+1.449*i
    rod((0,1.42,z),(0,1.42,z+.14),1.396,steel,n=28)
box(0,2.81,0,1.07,.105,13.,iron)
for s in [-1,1]:
    box(s*.54,3.58,0,.055,.056,13.,rust)
    for j in range(10):box(s*.54,3.21,-6.45+j*1.421,.051,.76,.047,steel)
for z in [-4.,0.,4.]:
    rod((0,2.78,z),(0,3.18,z),.33,steel,n=12)
    rod((0,3.18,z),(0,3.24,z),.39,ochre,n=12)
for j in range(49):
    z=r(-5.74,5.74)
    h=r(.19,.93)
    rod((-1.368,1.18,z),(-1.368+.54*h*h,1.18-h,z),r(.021,.086),pick([rust,'9a753e']),.005,n=4)
finish('Reservoir')
# A broken loading crane, cantilevered over the inbound line.
for i in range(4):
    x,z=(1 if i%2 else -1),(1 if i<2 else -1)
    box(x,-2.,z,.24,31.,.24,'a86d2b')
    for level in range(-4,12,2):
        rod((x,level,z),(-x,level+2,z),.062,rust,n=4)
        rod((x,level,z),(x,level+2,-z),.066,ochre,n=4)
    box(0,9.14,z,4.22,.26,.136,iron)
box(0,9.,0,4.1,.22,4.1,steel)
box(-1.98,10.24,0,1.95,2.31,2.25,'ae6930')
box(-1.98,10.72,0,2.,1.06,2.33,tar)
for x in [-2.89,-2.,-1.1]:box(x,10.64,1.18,.061,1.41,.087,rust)
box(-1.91,11.46,0,2.26,.14,2.59,iron)
for z in [-.67,.67]:
    for y in [12.,13.41]:box(-4.6,y,z,22.,.169,.155,ochre)
    for j in range(15):
        x=-15.58+j*1.463
        rod((x,12,z),(x+.71,13.4,z),.074,rust,n=4)
        rod((x+.71,13.4,z),(x+1.46,12,z),.076,ochre,n=4)
    for x in [-9.,-8.49]:
        cable((x,12,z),(x-.14,7.2,z*.37),.02,.024,iron,6)
    rod((0.,16.7,0.),(-13.,13.41,z),.047,steel)
    rod((0.,16.7,0.),(4.,13.41,z),.047,steel)
box(0,14.55,0,.43,4.4,.43,rust)
orb(0,16.93,0,.176,.187,.177,red)
box(4.75,11.31,0,2.87,1.27,1.65,rim)
box(-8.86,7.26,0,1.18,.64,.67,ochre)
for i in range(3):box(-9.29+i*.36,7.26,.35,.18,.63,.061,tar,-.27)
cord([(-8.89,7.,0),(-9.76,6.,0),(-8.24,5.84,0),(-8.36,6.56,0)],[.149,.108,.065,.019],iron)
finish('Hoist')
