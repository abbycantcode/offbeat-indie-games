"""Four independent letter drums and a six-circuit indicator bank."""
rng.seed(18372)
exec(open(os.path.join(ROOT,'tools','gantry.py')).read())
support()
for s in [-1,1]:
    x=3.7*s
    for j in range(17):
        y=4.36+j*.43
        box(x,y,.63,1.63,.389,.218,pick([rim,'675b4a','717060','656759']))
        box(x+s*.47,y,.76,.156,.404,.11,steel)
        if j%2:rod((x+s*.472,y,.811),(x+s*.472,y,.87),.065,'886043',n=6)
    for h in [7.6,8.32,10.67]:
        box(x,h,0,1.78,.11,1.58,rust)
        box(x,h+.07,0,1.91,.034,1.62,'936245')
    for dx in [-.36,.36]:box(x+dx,8.98,.94,.075,5.42,.081,iron)
    for k in range(19):box(x,6.54+k*.27,1,.836,.051,.05,steel)
    for j in range(8):
        a=x+r(-.89,.61)
        b=r(1.,3.3)
        stem_pt=V((a,11.97,.92))
        cord([stem_pt,(a+s,11.34,.97),(a-.53*s,10.51,.89),(a,11.97-b,.93)],[.052,.043,.018,.002],stem,5,9)
        for k in range(16):
            leaf(stem_pt+V((.19*sin(k),-b*k/16,.07)),(r(-.39,.34),-.34,.12),r(.085,.211),pick(leaves))
    for off in range(3):
        cable((x,11.72,.83),(s*2.31,10.96,.61-off*.09),.16+.093*off,.036,black)
        cable((x,8.43,.47),(s*1.73,8.13,.41),.57+off*.18,.025,iron)
    for j in range(12):
        box(s*2.69,8.42+j*.19,.802,.33,.044,.018,ochre if j<3 else steel,s*.48)
    for h in [8.51,9.34,10.32]:
        rod((s*2.69,h,.81),(s*2.69,h,.896),.081,'c69964',n=6)
for j in range(12):
    box(j*.72-3.95,11.71,.791,.667,.46,.06,'393630')
    box(j*.72-3.95,11.71,.849,.538,.32,.04,steel)
    for s in [-1,1]:orb(j*.72-3.95+s*.21,11.7,.89,.05,.05,.042,'886043',6)
for row in [8.16,10.82]:
    for j in range(27):
        x=(j-13)*.218
        rod((x,row,.835),(x,row,.892),.038,pick(['886043','744532',steel]),n=6)
        box(x,row+.094,.841,.184,.034,.018,pick([rust,'536054','7a734f']))
for i in range(6):
    x=(i-2.5)*.716
    box(x,10.702,.833,.576,.029,.241,steel)
    for s in [-1,1]:box(x+s*.264,10.56,.83,.026,.247,.198,iron)
box(0,10.959,.64,6.22,.062,1.19,'445051')
box(0,10.916,1.21,6.22,.065,.04,rust)
finish('SignalBridge')
for i in range(4):
    drum(i,detail=True)
    finish('Drum'+str(i))
box(0,0,0,.435,.118,.062,'44ffba')
box(0,.023,.04,.395,.042,.012,'b4ffcd')
finish('LiveLamp')
