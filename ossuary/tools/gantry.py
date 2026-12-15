"""Railway interlock at West Bank. Paint letters in local geometry for both renderers."""
patterns={
'H':(17,17,17,31,17,17,17),'O':(14,17,17,17,17,17,14),'L':(16,16,16,16,16,16,31),
'D':(30,17,17,17,17,17,30),'P':(30,17,17,30,16,16,16),'E':(31,16,16,30,16,16,31),
'N':(17,25,25,21,19,19,17)}
def support():
    for s in [-1,1]:
        x=3.7*s
        box(x,6,0,1.6,12,1.2,slab)
        for y in (2,8,11):box(x,y,0,2.14,.42,1.8,rim)
        rod((x,7,-1.14),(s*1.5,11,-1.14),.215,steel)
        box(x,-10,0,1.88,20,1.62,rim)
        box(x,-1.2,0,2.6,2.4,2.1,slab)
    box(0,11.7,0,9,.7,1.57,rim)
    box(0,-1.83,0,9,.85,1.31,steel)
    box(0,9.47,-.68,5.86,2.68,.22,'1a262a')
    for y in [8.18,10.79]:box(0,y,.08,5.95,.265,1.51,'354747')
    for x in [-2.69,2.69]:
        box(x,9.47,.05,.51,2.58,1.39,'334743')
        box(x,9.47,.769,.102,2.31,.06,ochre)
    for j in range(5):
        x=(j-2)*1.19
        box(x,9.46,-.12,.082,2.42,1.32,iron)
    for i in range(6):
        x=(i-2.5)*.716
        box(x,10.56,.684,.564,.245,.212,iron)
        box(x,10.56,.81,.433,.109,.055,'5d3330')
    for x in [-1.98,1.98]:
        box(x,11.11,0,.4,.65,.48,steel)
        rod((x,8.51,0),(x*1.72,7.32,0),.083,rust)
def drum(i,flip=False,detail=False):
    x=0 if detail else (i-1.5)*1.19
    y=0 if detail else 9.34
    box(x,y,0,1.086,1.65,.32,'141e21')
    for side,letter,ink in [(1,'HOLD'[i],'ffad55'),(-1,'OPEN'[i],'7bffcb')]:
        if not detail and side!=(-1 if flip else 1):continue
        sign=side if detail else 1
        box(x,y,sign*.171,1.08,1.636,.038,'22282a' if side>0 else '163938')
        for j,bits in enumerate(patterns[letter]):
            for k in range(5):
                if bits & (16>>k):
                    box(x+(k-2)*.169,y+sign*(3-j)*.18,sign*.198,.165,.177,.023,ink)
        if detail:
            for ux in [-.47,.47]:
                for dy in [-.736,.736]:
                    rod((ux,dy,.19*sign),(ux,dy,.22*sign),.025,rim,n=7)
            box(0,0,.235*sign,1.036,.022,.014,black)
            for h in [-.773,.773]:box(0,h,.202*sign,.832,.014,.012,'636156')
    if detail:
        rod((-.61,0,0),(.61,0,0),.059,rust,n=10)
        for h in [-.55,.55]:
            for t in range(14):
                a=t*pi/7
                rod((h,.125*sin(a),.125*cos(a)),(h,.192*sin(a),.192*cos(a)),.022,ochre,n=5)
