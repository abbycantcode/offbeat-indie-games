"""Small scenes tied to Vale's radio memories. Coordinates in metres, Y up."""
rng.seed(9138)
enamel='a5ad9b'
patina='356251'
ceramic='ced6ba'

def pail(x,z,h,w,c,y=0,handle=True):
    for ratio,width in [(0,.88),(.15,.90),(.86,.98),(.95,.99)]:
        dy=h*ratio
        rod((x,y+dy,z),(x,y+dy+h*.05,z),w*width,iron if ratio==.15 else steel,n=11)
    rod((x,y,z),(x,y+h*.96,z),w*.84,c,w*.966,n=13)
    rod((x,y+h,z),(x,y+h+.003,z),w*.89,'28373a',n=13)
    if handle:
        for s in (-1,1):
            rod((x+s*w,y+h*.79,z),(x+s*w*.38,y+h*1.41,z),.008,steel,n=4)
        rod((x-w*.38,y+h*1.41,z),(x+w*.38,y+h*1.41,z),.016,stem,n=6)

# Rain collection at the end of the platform. Fragments of an enamel washbasin
# lie beneath a spring tap with a faded pressure gauge.
for x in [-.42,.39]:
    rod((x,0,0),(x,.53,0),.053,'686456',n=7)
    box(x,.024,0,.18,.05,.22,rust)
box(0,.54,0,1.12,.15,.48,patina)
for x in [-.53,.53]:box(x,.71,0,.06,.235,.49,enamel)
for z in [-.21,.21]:
    box(0,.71,z,1.016,.23,.05,enamel)
    box(0,.818,z,1.06,.026,.067,iron)
box(0,.628,0,1.03,.012,.445,'41615a')
rod((.36,.0,-.16),(.36,1.37,-.16),.037,'7d5029',n=8)
for t in range(4):
    y=.33*t+.13
    rod((.36,y,-.16),(.36,y+.051,-.16),.054,steel,n=8)
rod((.36,1.34,-.16),(.36,1.34,.145),.034,rust,n=8)
rod((.36,1.37,.145),(.36,1.21,.145),.031,stem,n=8)
for j in range(5):
    orb(.36,.76+.093*j,.145,.007,.018,.007,'80c7c1',4)
rod((.24,1.04,-.16),(.36,1.04,-.16),.027,steel)
rod((.211,1.04,-.2),(.211,1.04,-.11),.102,black,n=15)
rod((.211,1.04,-.105),(.211,1.04,-.102),.088,ceramic,n=15)
rod((.211,1.04,-.1),(.192,1.094,-.1),.008,rust,n=4)
for x,z,h,c in [(-.43,.4,.44,steel),(-.06,.365,.28,'718e83'),(.35,.4,.37,rust),(.72,.1,.38,patina)]:
    pail(x,z,h,.173,c)
finish('Catchment')

# Mill workers hung their wet coats from the overhead clothes rail.
rod((-.98,-1.13,0),(.98,-1.13,0),.038,rust,n=10)
for x in [-.91,.91]:rod((x,0,0),(x,-1.13,0),.024,iron)
for j,c in enumerate(['935032','386462','b07a37']):
    x=(j-1)*.647
    y=-1.48-r(0,.12)
    z=r(-.082,.082)
    rod((x,-1.09,0),(x,y+.12,z),.015,steel)
    for k in [-1,1]:
        rod((x,y+.15,z),(x+k*.23,y+.026,z),.024,rim)
        rod((x+k*.192,y,z),(x+k*.273,y-.631,z+.074),.101,c,.077,8)
        rod((x+k*.262,y-.49,z+.059),(x+k*.266,y-.551,z+.066),.082,ceramic,n=8)
        box(x+k*.104,y-.487,z+.16,.127,.132,.028,c,k*.067)
        box(x+k*.105,y-.418,z+.173,.126,.026,.013,rim)
        box(x+k*.062,y+.041,z+.103,.091,.183,.057,'615230',-.62*k)
    orb(x,y,z,.248,.102,.145,c,12)
    # Folded oilcloth, a ragged hem and a strip of old reflective tape.
    rings=16
    b=len(vs)
    for t in range(12):
        f=t/11
        for k in range(rings):
            a=k*2*pi/rings
            w=.197+f*.05+.018*sin(a*5+f*2+j)
            vs.append((x+cos(a)*w,y-f*.91+.034*cos(4*a+j)*f,z+sin(a)*w*.68+.037*f))
        if not t:continue
        for k in range(rings):
            u=b+t*rings+k;v=b+t*rings+(k+1)%rings
            face([u-rings,v-rings,v,u],ceramic if t==9 else c)
    for n in range(6):orb(x,y-.095-n*.107,z+.163,.015,.015,.014,iron)
    box(x-.098,y-.178,z+.139,.124,.068,.021,ceramic)
    for n in range(3):box(x-.106,y-.168-n*.013,z+.151,.083,.006,.004,black)
finish('Oilskins')

# Niches for the missing. Folded cards and a row of white votives.
box(0,.37,0,1.52,.74,.4,'422f24')
for y in [.05,.41,.76]:
    box(0,y,0,1.62,.053,.49,'665039')
for k in range(6):
    for j in range(2):
        x=k*.242-.609
        y=.23+j*.345
        box(x,y,.211,.23,.29,.034,pick(['7b5c3d','805c39','795c42','674a36']))
        box(x,y+.06,.232,.165,.078,.022,ochre)
        box(x,y+.06,.244,.143,.052,.002,ceramic)
        for n in range(3):box(x-.018,y+.074-n*.014,.247,r(.04,.098),.006,.004,black)
        orb(x,y-.044,.248,.035,.029,.036,steel)
        if k%2==j:
            rod((x,.788,0),(x,.921,0),.063,ceramic,n=8)
            rod((x,.921,0),(x,.964,0),.004,black)
            orb(x,.991,0,.012,.039,.012,gold)
for j in range(5):
    x=r(-.68,.68)
    box(x,.015,.47,.155,.008,.213,'b8ac88',.037)
    for n in range(6):box(x-.016,.023,.411+n*.019,r(.047,.109),.001,.006,black)
finish('Votives')

# Ward water cart. Empty hooks, overturned tumbler, half a medical chart.
for t in [-1,1]:
    for s in [-1,1]:
        x=.46*s
        z=.242*t
        rod((x,.1,z),(x,1.,z),.022,enamel,n=6)
        rod((x,.084,z-.03),(x,.084,z+.03),.086,black,n=10)
        rod((x,.084,z-.04),(x,.084,z+.04),.044,rim,n=8)
        rod((x,.12,z),(x,.26,z),.037,rust,n=6)
    rod((x,.98,-.248),(x,.98,.248),.026,enamel,n=6)
for y in [.31,.849]:
    box(0,y,0,.98,.046,.525,patina)
    for z in [-.24,.24]:box(0,y+.05,z,.928,.082,.031,enamel)
    for x in [-.46,.46]:box(x,y+.05,0,.026,.082,.475,enamel)
for i in range(4):
    pail(i*.222-.346,.015,.21,.105,pick(['85482b',enamel,'936d47']),.332,False)
pail(-.32,-.02,.31,.124,ceramic,.873,False)
for i in range(3):
    pail(i*.14-.038,.116,.115,.057,enamel,.873,False)
rod((.208,.94,-.093),(.37,.94,-.078),.059,enamel,n=10)
box(.018,.824,.284,.204,.278,.003,'e4d1a1',-.094)
for j in range(8):box(.007,.91-j*.024,.288,r(.08,.16),.007,.004,iron,-.094)
rod((-.468,.35,-.173),(-.468,1.88,-.173),.016,steel,n=6)
rod((-.64,1.84,-.173),(-.27,1.84,-.173),.016,steel,n=6)
for x in [-.62,-.29]:
    box(x,1.623,-.17,.103,.309,.047,'abd4b4')
    box(x,1.58,-.143,.106,.084,.014,ceramic)
    rod((x,1.47,-.17),(x,1.426,-.17),.022,patina)
    cord([(x,1.44,-.17),(x,1.06,.13),(x-.142,.91,-.26),(x-.115,.24,.11)],[.004,.005,.005,.004],enamel,4,13)
finish('NightCart')

# Vale's espalier, with fruit growing only along the break in the glass.
box(0,.225,0,1.196,.434,.682,'4d4434')
for j in range(4):
    for z in [-.35,.35]:box(0,.067+j*.119,z,1.27,.091,.042,'815b37')
for x in [-.54,.54]:box(x,.23,0,.092,.46,.789,'4f4434')
rod((0,.415,0),(-.16,1.52,.04),.138,'664c36',.071,n=9)
for i in range(12):
    a=i*2.39
    h=r(1.83,3.31)
    d=r(.48,1.21)
    p=V((-.121,1.32,.04))
    tip=V((d*cos(a),h,d*sin(a)))
    bend=p.lerp(tip,.63)+V((.181,.129,-.07))
    rod(p,bend,.048,'61472f',.023,n=6)
    rod(bend,tip,.026,'473724',.004,n=5)
    for j in range(18):
        anchor=bend.lerp(tip,j/18)
        b=r(0,6.28)
        leaf(anchor,(.3*cos(b),r(-.236,.087),.3*sin(b)),.082,pick(leaves))
        if j in [3,14]:
            rod(anchor,anchor+V((0,-.09,0)),.007,stem,n=4)
            orb(anchor.x,anchor.y-.133,anchor.z,.072,.08,.075,pick(['ef8f4b','c6532b','eea85a','c23d25']),7)
for i in range(9):
    a=i*2.39
    orb(.91*cos(a),.067,.66*sin(a),.068,.079,.072,pick(['e48442','b67a26','8a4d26']),7)
bake('Espalier')

# Furnace. An operator's cast-iron housing with five ceramic relays.
box(0,.391,0,1.21,.745,.76,'4d4233')
for x in [-.546,.546]:
    box(x,.391,0,.074,.783,.811,steel)
for i in range(18):box(-.454+.053*i,.434,.397,.024,.484,.031,black)
for i in range(5):
    x=i*.211-.42
    for j in range(5):
        y=.78+j*.037
        rod((x,y,0),(x,y+.035,0),.068,ceramic,.032,n=8)
    rod((x,.98,0),(x,1.06,0),.022,rust,n=7)
    cable((x,1.04,0),(x+.172,.13,.773),r(.51,.71),.019,black)
    box(x,.18,.419,.067,.027,.017,gold if i!=2 else maroon)
for i in range(6):
    a=i*1.12
    x=.67*cos(a)
    z=.67*sin(a)
    rod((x-.157,.067,z),(x+.093,.067,z+.093),.067,rust,n=7)
finish('Porcelain')

# The heavy Warden is recognisable down an unlit corridor by a split red fan.
for s in [-1,1]:
    for i in range(7):
        u=i/6
        x=s*(.53-.34*u)
        y=.16+.51*u
        end=V((x,y,-.116))
        conk(end,.172,.91,.89,-s*(1.24-.81*u),16)
        cord([(0,.084,0),(.21*s,.197,-.159),(.71*x,y*.97,-.223),end],[.065,.086,.043,.014],maroon,7,9)
        orb(x,y,-.076,.059,.047,.047,'ff6341',7)
        orb(x*1.04,y+.044,-.086,.024,.031,.025,gold,6)
    for j in range(5):
        x=s*(.292+j*.026)
        cord([(s*.2,.172,-.077),(x*1.36,.049,-.121),(x*1.22,-.176,-.142),(x,-.536+.049*j,.011)],[.025,.024,.009,.001],'843421',6,9)
bake('Vesper')
