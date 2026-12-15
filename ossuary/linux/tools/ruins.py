"""Second plate of the kit. Executed in the same Blender scene as aftergrowth.py."""
# Foliage curtains and broken masonry. The rods are part of the window frames.
rng.seed(958)
for s in (-1,1):
    for j in range(12):
        y=-18.6+3.18*j
        for k in range(4):
            x=k*3-4.5
            if r(0,1)<.27:continue
            glass=pick(['1b2627','242e2c','121e20','353e3f','181c1b'])
            box(x,y+1.47,s*6.13,1.99,1.65,.054,glass)
            box(x,y+.68,s*6.33,2.26,.13,.57,rim)
            if r(0,1)<.75:
                box(x,y+1.52,s*6.22,.084,1.61,.08,steel)
                box(x,y+1.88,s*6.21,1.94,.047,.06,steel)
            if r(0,1)<.155:
                box(x,y+1.72,s*6.31,1.81,.285,.09,'513824',r(-.54,.54))
                box(x-.42,y+1.16,s*6.32,.86,.56,.51,slab)
            if r(0,1)<.092:
                box(x,y+.86,s*6.74,2.84,.17,1.72,rim)
                box(x,y+1.75,s*7.52,2.81,.068,.081,steel)
                for a in range(7):box(x-1.32+a*.44,y+1.3,s*7.52,.048,.86,.055,steel)
        if j%4==1:
            cable((-5.27,y+1.,s*6.89),(4.7,y+2.61,s*7.23),r(1.9,4.4),.028,black)
            for k in range(3):
                x=r(-4.3,4.3)
                h=r(.2,2.84)
                rod((x,y+.65,s*6.47),(x+r(-.51,.82),y-h,s*6.74),.096,stem,.006,4)
                for u in range(8):
                    leaf(V((x,y+.65-u*(h+.63)/8,s*6.7)),(r(-.41,.41),-.43,s*.22),r(.14,.32),pick(leaves),V((0,0,1)))
    box(s*6.49,-1,-1.9,.23,38,.23,rust)
    for j in range(6):
        box(s*6.73,j*5.16-13.,-1.9,.23,.17,.39,steel)
    for k in range(4):
        x=s*r(.6,5.6)
        y=r(18.39,23.)
        rod((x,17.19,1.),(x,y,1.),.07,steel,.026,5)
        box(x,y-.4,1.,1.13,.048,.046,iron)
finish('Tenements')
# A split retaining wall; trees have taken root in the ledges.
box(0,-.74,0,1.69,1.46,2.48,rim)
box(0,-5.86,0,1.28,10.77,1.34,'48483f')
for j in range(12):
    x=r(-.75,.75);z=r(-1.,1.)
    orb(x,-.23,z,.46,.35,.48,pick([rim,slab,moss]),5)
    cord([(x,0,z),(.9,-.63,z),(.91,-2.03,z),(.39,-3.97,z)],[.084,.12,.046,.006],stem,5,7)
    for i in range(5):
        leaf(V((x,-.12,z)),(r(-.7,.7),r(.09,.74),r(-.77,.77)),.153,pick(leaves))
finish('Pile')
for i in range(84):
    a=i*2.39
    p=V((r(-.62,.62),r(-.31,.31),r(-.72,.72)))
    v=V((cos(a),r(-.51,.76),sin(a)))*.6
    leaf(p,v,.19,pick(leaves))
    leaf(p,v*.5+V((0,-.32,.15)),.13,pick(leaves))
bake('Copse')
# Pendulous, breathing tendrils around the Kiln Host's petals.
for k in range(5):
    s=1 if k%2 else -1
    x=s*r(.08,.37);z=r(.06,.33)
    y=r(1.84,2.92)
    cord([(x,.1,.061),(x*1.91,.71,z*1.53),(x*1.06,1.88,z),(x*1.34,y,z*.43)],[.045,.071,.019,.002],pick([maroon,vein,silt,'8f3420']),6,13)
    for j in range(5):
        u=.36+.263*j
        orb(x*1.43,u,z*1.17,.062,.091,.056,pick([vein,wax,acid,cork]),6)
    conk((x,r(.39,1.77),z),r(.16,.37),r(.39,1.36),.91,s*.77,10)
bake('Stamen')
for j in range(42):
    a=j*2.39
    x,y=cos(a),sin(a)
    d=r(2.73,5.54)
    cord([(x*.63,y*.63,0),(x*2.35,y*2.35,1.34),(x*d+.68,y*d,-.73),(x*d,y*d+.67,-1.23)],[.148,.27,.06,.002],pick([silt,maroon,bone,vein]),7,13)
    for k in range(3):
        u=r(1.36,2.63)
        conk((x*u,y*u,.43),r(.15,.51),r(.28,1.74),.73,a,12)
bake('Nerves')
# A weathered line worker's oilskin hanging from a single shoulder.
for j in range(16):
    a=j*2*pi/16
    x=.364*cos(a)
    z=.221*sin(a)
    p=V((.84*x,.58,.92*z))
    q=V((x,.343,z))
    tip=V((x*.89,r(-.14,.08),z))
    c=pick(['393f3e','64574b','6b5840','4b4034'])
    if j not in [2,3,4,5,6]:
        k=len(vs)
        for i,t in enumerate([p,q,tip]):
            offset=V((-.086*sin(a),.016,.079*cos(a)))
            vs.extend([t-offset,t+offset])
        face([k,k+1,k+3,k+2],c)
        face([k+2,k+3,k+5,k+4],c)
        rod(p,q,.014,stem,.009,n=4)
        rod(q,tip,.012,'5c4d3e',.003,n=4)
for j in range(8):
    x=-.22+r(-.13,.07)
    cord([(x,.51,.076),(x-.08,.64,.307),(x-.11,.34,.246),(x-.15,.05,.24)],[.046,.083,.025,.007],pick([steel,rust,iron]),5,8)
box(-.22,.413,.253,.103,.144,.02,'ad975f',-.18)
for j in range(3):box(-.22,.426-.024*j,.267,.069,.008,.019,black,-.18)
finish('Oilskin')
