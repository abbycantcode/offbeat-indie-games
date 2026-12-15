"""Bake contiguous wings and the Kiln Host in independent Blender meshes."""
import os,ast
src=open(os.path.join(ROOT,'tools','depths.py')).read().split('# Independently moving chest')[0]
exec(src.replace('Ossuary | depths','Ossuary | service levels'))
plan=open(os.path.join(ROOT,'game','plans.gd')).read()
maps=ast.literal_eval(plan.split('const MAPS=')[1])
step=float(plan.split('const STEP=')[1].splitlines()[0])
centers=ast.literal_eval(plan.split('const ORIGIN=')[1].splitlines()[0])
widths=[13,15,16,18,19,20]
half=step*.5
jade='2a6059';ink='202c30'; teal='45968c';ivory='bebdaf'; orange='c35221'
def hoop(x,y,z,size,fat,c,n=16):
    for j in range(n):
        a=j*2*pi/n;b=(j+1)*2*pi/n
        rod((x+size*sin(a),y+size*cos(a),z),(x+size*sin(b),y+size*cos(b),z),fat,c,n=5)
def flat(x,y,z,size,fat,c,n=28):
    for j in range(n):
        a=j*2*pi/n;b=(j+1)*2*pi/n
        rod((x+size*sin(a),y,z+size*cos(a)),(x+size*sin(b),y,z+size*cos(b)),fat,c,n=4)
def wall(i,j,height):
    # Surface faces +Z. Service bays have different panels and silhouettes.
    base=pick([slab,rim,'515454'])
    stripe=[jade,orange,'7a4836',teal,'49683e','983f24'][i]
    box(0,height*.5,-.094,step+.04,height,.16,base)
    box(0,1.11,.009,step,.54,.068,stripe)
    box(0,.79,.028,step,.054,.04,ivory)
    box(0,.18,.04,step,.29,.14,iron)
    for u in [-2.17,2.17]:
        box(u,height*.5,.088,.18,height,.214,iron)
        box(u,1.14,.203,.186,.68,.046,ochre)
        for y in [.41,1.96,2.42]:box(u,y,.21,.225,.16,.063,rust)
    if i==0:
        for k in range(3):
            y=1.72+.48*k
            rod((-2.31,y,.175),(2.31,y,.175),.19,[steel,jade,rust][k],n=8)
            for x in [-1.62,1.58]:rod((x,y,.175),(x+.094,y,.175),.24,iron,n=8)
        if j%2==0:
            x=.64
            hoop(x,1.76,.48,.446,.043,'c53822',12)
            for a in range(5):
                rod((x,1.76,.48),(x+.42*sin(a*1.256),1.76+.42*cos(a*1.256),.48),.027,rust,n=4)
    if i==1:
        box(0,2.5,.082,3.74,3.64,.11,black)
        for x,y,u in [(-.7,2.38,1.04),(.932,1.88,.601),(.55,3.65,.541)]:
            hoop(x,y,.236,u,.109,steel)
            for k in range(16):
                a=pi*k/8
                box(x+u*sin(a),y+u*cos(a),.181,.19,.32,.226,ochre,-a)
                if k%4==0:rod((x,y,.205),(x+u*sin(a),y+u*cos(a),.205),.056,rust,n=4)
            rod((x,y,.08),(x,y,.43),.158,iron,n=8)
        box(1.81,2.51,.176,.068,3.38,.06,gold)
    if i==2:
        for k in range(4):
            x=-1.55+k*1.04
            box(x,1.92,.004,.862,3.54,.19,ink)
            for h in range(4):
                y=.52+h*.91
                box(x,y-.282,.177,.875,.076,.29,bone)
                rod((x,y-.239,.21),(x,y+.16,.21),.167,steel,.222,n=7)
                box(x,y+.17,.21,.455,.062,.432,marrow)
                box(x,y+.26,.21,.161,.12,.191,spore if (k+h+j)%6==0 else clay)
                box(x,y-.016,.419,.153,.092,.023,pale)
        for x in [-1.72,1.72]:rod((x,3.71,.16),(0,5.45,.21),.081,bone,n=6)
    if i==3:
        for k in range(3):
            for l in range(4):
                x=-1.273+k*1.273;y=.693+l*.81
                box(x,y,.049,1.212,.751,.134,'8b9d98' if j%2 else '5b7375')
                box(x,y,.144,.475,.083,.108,iron)
                box(x+.364,y+.145,.136,.217,.149,.047,pale)
                box(x-.467,y-.223,.141,.06,.06,.051,spore if (k+j*l)%5==1 else rust)
        if j%3==0:
            box(0,2.11,.19,1.4,1.4,.121,jade)
            for a,b in [(1.,.303),(.303,1.)]:box(0,2.11,.264,a,b,.061,spore)
    if i==4:
        box(0,1.96,.07,4.,3.51,.156,'234540')
        for x in [-1.87,0,1.87]:box(x,2.14,.21,.09,4.36,.14,steel)
        for k in range(8):
            x=r(-1.77,1.77);y=r(1.25,3.73)
            rod((x,.12,.22),(x,y,.24),.053,moss,.021)
            petal((x,y-.71,.24),(x+r(-.83,.683),y+.51,.25),.219,lichen)
            orb(x,y,.31,.094,.178,.124,spore if k%3==0 else pith,6)
        box(0,.4,.19,4.,.775,.44,iron)
    if i==5:
        for k in range(9):
            x=-1.724+k*.434
            box(x,2.08,.06,.218,3.26,.146,red if k%3==0 else 'a3381b')
            box(x-.178,2.08,.18,.135,3.46,.182,iron)
        for y in [.5,1.91,3.6]:box(0,y,.23,3.96,.22,.25,steel)
    for k in range(4):
        x=r(-2.,2.)
        box(x,.33,.114,.16,.056,.077,pale)

for i,grid in enumerate(maps):
    h=[4.35,5.5,5.9,4.15,5.36,5.2][i]
    c=[spore,gold,gold,spore,spore,red][i]
    center=centers[i]
    # The UV lintel provides a physical, legible border between platform and refuge.
    for s in [-1,1]:
        x=s*half
        edge=1.24-center if s<0 else widths[i]-center
        box((edge+x)/2,2.6,0,abs(edge-x),5.2,.36,rim)
        box((edge+x)/2,1.24,.185,abs(edge-x),.51,.082,steel)
        box(x,2.,0,.46,4.3,.94,iron)
        box(x-s*.215,1.88,.47,.104,3.71,.178,spore)
        for y in [.24,3.6]:box(x,y,.461,.672,.34,.24,ochre)
        for j in range(6):
            box(x+s*.652,.61+.52*j,.216,.41,.18,.11,ochre,s*.68)
    box(0,4.63,0,step+.48,1.64,.64,steel)
    box(0,4.296,.36,step+.421,.889,.09,ink)
    box(0,3.734,.288,step,.114,.266,spore)
    for row,line in enumerate(grid):
        for column,token in enumerate(line):
            if token=='#':continue
            x=(column-3)*step;z=-(row+.5)*step
            box(x,-.374,z,step,.736,step,slab)
            for m in [-1,1]:
                for n in [-1,1]:
                    box(x+m*step*.25,-.05,z+n*step*.25,half-.024,.1,half-.024,pick([rim,slab,'606760']))
            box(x,h+.16,z,step+.01,.33,step+.01,ink)
            for s in [-1,1]:
                box(x+s*1.55,.012,z,.088,.02,step,ochre if i!=3 else pale)
                box(x+s*1.642,.015,z,.019,.02,step,steel)
                rod((x+s*1.36,h-.129,z-half),(x+s*1.36,h-.129,z+half),.092,steel,n=5)
            if (row+column)%2 or token!='.':
                box(x,h-.174,z,2.56,.268,.471,steel)
                box(x,h-.32,z,2.28,.078,.3,c)
                cable((x-1.56,h-.064,z),(x+1.4,h-.063,z-1.6),.78,.029)
            for k in range(11):
                box(x+r(-2.,2.),.019,z+r(-2,2),r(.06,.41),.04,r(.08,.37),pick([slab,iron,pale,rust]))
            for dx,dy,rot in [(0,1,0),(0,-1,pi),(-1,0,pi/2),(1,0,-pi/2)]:
                a,b=column+dx,row+dy
                if 0<=b<len(grid) and 0<=a<7 and grid[b][a]!='#':continue
                if token=='S' and dy==-1:continue
                if token=='X' and dy==1:continue
                start=len(vs)
                wall(i,row+column+dx,h)
                for k in range(start,len(vs)):
                    u,y,v=vs[k]
                    vs[k]=(x+half*dx+u*cos(rot)+v*sin(rot),y,z-half*dy-u*sin(rot)+v*cos(rot))
            if token in 'SPX':
                for side in [-1,1]:box(x+side*2.02,.024,z,.08,.041,step,spore)
                flat(x,.014,z,1.48,.026,ochre)
            if i==2:
                for s in [-1,1]:
                    rod((x+s*2.26,3.25,z),(x,5.87,z),.116,marrow,n=6)
                    rod((x+s*1.874,4.43,z),(x,5.84,z),.145,bone,n=6)
                if (row+column)%2==0:
                    rod((x,h,z),(x,4.26,z),.029,ochre)
                    rod((x,4.26,z),(x,3.61,z),.26,ochre,.478,n=9)
            elif i==4:
                for k in range(4):
                    u=x+r(-1.95,1.95);v=z+r(-1.77,1.77)
                    rod((u,h,v),(u,3.172,v),.034,moss,n=4)
                    orb(u,3.172,v,.128,.253,.132,lichen,6)
            elif i==0:
                for s in [-1,1]:
                    for k in range(3):box(x+s*.99,.018,z+k*.24,.53,.027,.076,iron)
            elif i==1:
                for s in [-1,1]:
                    rod((x+s*1.65,h-.27,z),(x+s*1.65,3.155,z),.036,rust)
                    rod((x+s*1.65,3.155,z),(x+s*1.54,2.88,z),.09,steel,.038)
    finish('Wing'+str(i))
# Sealed salvager's cache with front strip and stencilled chevrons.
box(0,.491,0,1.365,.968,.91,ink)
box(0,1.03,0,1.466,.174,.978,steel)
for s in [-1,1]:
    box(s*.538,.582,0,.12,1.091,.994,ochre)
    box(0,.776,s*.475,.861,.105,.058,spore)
    for k in [-1,1]:box(k*.124,.462,.48*s,.296,.073,.041,pale,.466*k)
    box(.696*s,.65,0,.046,.24,.524,spore)
finish("Salvage")
# Free-standing machinery terminal.
for s in [-1,1]:
    box(.649*s,.911,0,.21,1.79,.771,iron)
    box(.649*s,1.482,.41,.182,.43,.17,ochre)
box(0,.256,0,1.72,.461,.99,steel)
box(0,1.331,0,1.235,1.73,.564,rim)
for s in [-1,1]:
    box(0,1.616,s*.32,1.106,.84,.12,ink)
    for k in range(7):
        box(-.43+k*.142,1.655,s*.394,.061,.205+.19*sin(k*2.5),.051,spore)
    for k in range(4):box(-.342+k*.225,1.063,s*.337,.157,.098,.123,amber)
box(0,2.24,0,1.277,.106,.624,steel)
rod((0,2.294,0),(0,2.468,0),.132,spore,n=9)
finish('Operator')
box(0,2.,0,4.588,4.,.222,ink)
for j in range(11):
    box(0,.167+j*.362,0,4.54,.324,.31,rim)
    for s in [-1,1]:box(s*1.919,.167+j*.362,0,.411,.212,.346,ochre,s*.348)
for side in [-1,1]:box(side*1.44,2,0,.086,3.81,.355,red)
finish('Shutter')
# Furnace sanctuary. Local origin is the centre of the archway.
box(0,-.43,-11,22,.81,22,slab)
for ix in range(11):
    for iz in range(11):
        x=-10+ix*2;z=-1-iz*2
        box(x,-.042,z,1.981,.085,1.986,pick([rim,steel,slab]))
        if ix in [2,8]:box(x,.021,z,.076,.036,1.985,ochre)
for s in [-1,1]:
    box(6.64*s,5,0,8.7,10,.431,iron)
    box(11*s,6,-11,.56,12,22,iron)
    for j in range(7):
        z=-1.45-3.2*j
        rod((10.9*s,0,z),(10.9*s,11,z),.61,steel,n=10)
        for y in [.47,1.06,5.,6.,8.4]:
            rod((10.9*s,y,z),(10.9*s,y+.164,z),.72,rust,n=9)
        box(10.27*s,3.5,z,.08,5,.164,red)
        rod((10.5*s,5.7,z),(4.1*s,11.92,z),.37,rim,n=7)
        cable((10.6*s,8,z),(3.1*s,10.81,z-1.),2.54,.044)
    box(2.44*s,3.6,0,.23,7.4,.774,ochre)
    for x in [3.1,5.8,8.8]:
        box(s*x,5,-21.56,.592,11.93,1.09,rust)
        box(s*x,4.,-20.98,.161,6.878,.16,gold)
box(0,6,-22.,22,12,.46,ink)
for rad in [1.88,3.11,4.72,7.51,9.71]:flat(0,.032,-11,rad,.031,ochre if rad!=7.51 else amber,56)
for rad in [4.12,4.66,5.57]:
    hoop(0,4.65,-20.85,rad,.084,red if rad==4.66 else ochre,44)
for j in range(27):
    a=j*pi*2/27
    rod((4.85*sin(a),4.65+4.85*cos(a),-20.92),(6.71*sin(a),4.65+6.71*cos(a),-20.92),.146,steel,.095)
finish('Intake')
# A cathedral-sized mycelial host. Separate roots, petals, pendula and heart.
orb(0,.22,0,1.62,1.98,1.14,tendon,14)
for k in range(24):
    a=2*pi*k/24
    root=(sin(a)*.67,-1.51,.52*cos(a))
    mid=(sin(a)*1.62,-2.41,1.13*cos(a))
    toe=(sin(a)*r(1.73,2.98),-3.71,1.87*cos(a))
    rod(root,mid,.241,pick([bone,gut,steel]),.183)
    rod(mid,toe,.18,marrow,.058)
    orb(*mid,.235,.247,.232,clay)
    if k%2==0:orb(*mid,.099,.11,.268,amber)
for side in [-1,1]:
    for j in range(7):
        a=(.68*side,-1.142+j*.34,.42)
        b=((2.04+.416*sin(j*.7))*side,-.63+j*.291,-.214)
        d=(side*(2.46+.262*j),1.36+j*.52,-1.224)
        rod(a,b,.183,marrow,.267)
        rod(b,d,.263,bone,.014)
        orb(*b,.282,.25,.293,rust)
        rod((b[0],b[1],.092),(b[0],b[1]-.762,.082),.038,gut,.013)
    for j in range(3):
        mid=(side*(3.05+j*.511),1.43+j*.81,-.351)
        tip=(side*(4.14+j*.75),-1.19+j*.446,.324)
        rod((side,1.,-.3),mid,.327,rust,.194)
        rod(mid,tip,.212,marrow,.103)
        orb(*mid,.29,.268,.273,gut)
        rod(tip,(tip[0],tip[1]-.971,tip[2]),.261,ochre,.51,n=9)
        orb(tip[0],tip[1]-1.,tip[2],.271,.181,.251,amber)
for k in range(9):
    rod((0,1.42,-.24),((k-4)*.552,4.932-abs(k-4)*.621,-.11),.194,marrow,.036)
    orb((k-4)*.552,4.932-abs(k-4)*.621,-.11,.094,.181,.094,gold)
hoop(0,.17,.921,1.392,.16,marrow,24)
finish("KilnHost")
# Swept living blades shut over the eye between phases.
for k in range(4):
    petal((0,0,0),(r(-.43,.43),r(1.67,2.53),r(-.5,.5)),.468,pick([bone,rust,clay,pith]))
rod((0,0,0),(0,2.36,.23),.123,marrow,.014)
for k in range(5):orb(.071*sin(k),.348+.307*k,.152,.044,.091,.058,amber,6)
finish("Calyx")
orb(0,0,0,1.18,1.23,.641,spore,16)
for j in range(16):
    a=j*pi/8
    rod((.97*sin(a),.97*cos(a),.38),(.43*sin(a),.43*cos(a),.661),.067,ink,.016)
orb(0,0,.618,.38,.435,.19,iron,12)
orb(0,0,.81,.127,.303,.09,gold,9)
finish("Iris")
flat(0,.022,0,1.,.021,red,64)
flat(0,.022,0,.984,.012,amber,64)
finish('Surge')
for i in range(3):flat(0,.02,0,.92-i*.27,.024,amber if i==0 else red,26)
for i in range(6):
    a=i*pi/3
    rod((.96*sin(a),.05,.96*cos(a)),(.58*sin(a),.05,.58*cos(a)),.023,red,n=4)
finish('Blight')
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT,'.cache','interiors.glb'),use_selection=True,export_animations=False,export_materials='NONE')
col.hide_viewport=True
col.hide_render=True
