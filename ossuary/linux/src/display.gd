extends Control
const TITLE=preload("res://media/anton.ttf")
const COND=preload("res://media/barlow-condensed.ttf")
const CODE=preload("res://media/ibm-plex-mono.ttf")
const INK=Color("080e0f")
const PAPER=Color("f3ecda")
const PATINA=Color("aad9c3")
const AMBER=Color("ffae68")
const SOFT=Color("c0c6b9")
const SMOKE=Color("111d1fcc")
const SIGNAL=Color("ff724e")
const SHADE=Color("030909ce")
const CLUES=[
	"Open valves totalling exactly 9 bar.",
	"Turn all gears upright. Each turn moves the next gear to its right.",
	"Advance each wheel to find row 09, drawer 3. The wheels wrap after 9.",
	"Call the beds in the order on the night chart.",
	"Light all four pods. Each switch also flips the adjacent pods.",
	"Move heat to the next chamber until all four hold two bars."
]
const PINS=[["1 bar","3 bar","4 bar","6 bar"],["I","II","III"],["Row ×10","Row ×1","Drawer"],["Bed 1","Bed 2","Bed 3","Bed 4"],["I","II","III","IV"],["I","II","III","IV"]]
const SETTINGS=["master","radio","sensitivity","invert","quality","motion","arrivals","captions","fullscreen"]
const OPTIONS=["Master volume","Radio volume","Look sensitivity","Invert vertical look","Graphics","Camera effects","Station arrivals","Radio subtitles","Fullscreen"]
var g
var state={}
var items=[]
var pins=[]
var selection=0
var fade=0.
var location=0.
var transition=0.
var time=0.
var menu_time=0.
var pointer=Vector2.ZERO
var film=ColorRect.new()
var canvas=ShaderMaterial.new()
var panorama=false

func setup(game):
	g=game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	film.show_behind_parent=true
	add_child(film)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.shader=preload("res://film.gdshader")
	canvas.set_shader_parameter("mask",preload("res://frame.svg"))
	film.material=canvas
	set_plate(true)

func set_plate(title):
	panorama=title
	for i in 4:
		canvas.set_shader_parameter("abcd"[i],load("res://media/ref%d-%d.webp"%[3 if title else 1,i]))
	canvas.set_shader_parameter("title",title)

func tick(dt):
	time+=dt
	menu_time+=dt
	var title=g.phase=="title"
	if title!=panorama:set_plate(title)
	var live=g.mode=="play" and not g.arrival.active
	if live:
		fade=maxf(0.,fade-dt*.72)
		location=maxf(0.,location-dt)
		transition=maxf(0.,transition-dt)
	var offset=(get_local_mouse_position()/size-Vector2(.5,.5)).limit_length(.58) if title else Vector2(g.yaw*.013,g.pitch*.012+sin(g.elapsed*19.)*g.speed*.000063)
	pointer=pointer.lerp(offset if g.prefs.motion else Vector2.ZERO,1.-exp(-dt*3.))
	var fx=g.prefs.motion
	var params={"playing":live,"motion":fx,"cab":not g.walking and g.mode!="reel" and not g.arrival.active,"clock":time,"offset":pointer,"wound":g.hit,"fever":float(g.fumes),"impact":g.kick if fx else 0.,"storm":g.mix.gust if fx else 0.,"lamp":float(g.aux),"speed":g.speed}
	for param in params:
		canvas.set_shader_parameter(param,params[param])
	queue_redraw()

func text(t,x,y,sz,col=PAPER,font=CODE,align=0,shadow=true):
	var s=str(t)
	var pos=Vector2(x,y)
	if align:pos.x-=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*align*.5
	pos=pos.round()
	if shadow:draw_string(font,pos+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(.003,.016,.014,col.a*.74))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func line(x,y,u,v,c,w=1.):
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func gauge(x,y,w,f,c,h=4.):
	rect(x-1,y-1,w+2,h+2,Color("03090aae"))
	rect(x,y,w,h,Color("50625bb0"))
	rect(x,y,w*clampf(f,0.,1.),h,c)

func diamond(p,r,c,solid=false):
	var pts=PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p-Vector2(r,0),p+Vector2(0,-r)])
	if solid:draw_colored_polygon(pts,c)
	else:draw_polyline(pts,c,1.65,true)

func keycap(key,x,y,col=PAPER):
	if g.pad.enabled:key="RB" if key=="F" else "X"
	rect(x,y-18,24,24,SHADE)
	draw_rect(Rect2(x,y-18,24,24),Color(col,.62),false,1)
	text(key,x+12,y,16,col,CODE,1)

func weather():
	var t=time if g.prefs.motion else 0.
	for i in 200:
		var y=fposmod(i*87.316+t*(560.+i%7*46.),762.)-20.
		var x=fposmod(sin(i*3.14)*12791.+i*811.-y*.254,1290.)
		line(x,y,x-3.,y+13.,Color(.82,.93,.95,.035+(i%4)*.014))
	for i in 88:
		var x=fposmod(i*653.+cos(i*8.)*531.+t*(i%7+4.),1320.)
		var y=fposmod(i*249.+sin(t*.62+i*4.)*9.-t*(i%4+4.),760.)
		draw_circle(Vector2(x,y),.42+i%4*.45,Color(.99,.8,.54,.12+.19*abs(sin(t*.72+i))))

func _draw():
	if not g:return
	items.clear()
	if g.arrival.active:
		g.arrival.draw_on(self)
		return
	if g.mode=="reel":
		g.reel.draw_on(self)
		return
	if panorama:weather()
	if g.mode=="play" and not state.is_empty():
		if state.panel:panel()
		else:hud()
		if fade>0. or transition>0.:rect(0,0,1280,720,Color(INK,maxf(fade,transition*1.9)))
	else:menu()
	if g.archive.error!="":text(g.archive.error,640,27,15,SIGNAL,CODE,1)

func emblem(x,y):
	for s in [-1,1]:
		line(x+s*17,y-11,x+s*5,y,AMBER,2.)
		line(x+s*5,y,x+s*17,y+11,AMBER,2.)
		line(x+s*10,y-12,x,y-2,AMBER)
		line(x,y+2,x+s*10,y+12,AMBER)
	diamond(Vector2(x,y),3,AMBER,true)

func title_type():
	var x=82.
	var y=105.
	var dy=15.*exp(-menu_time*4.) if g.prefs.motion else 0.
	emblem(x+18,y-8)
	text("T  H  E",x+53,y,20,AMBER,CODE)
	line(x+155,y-7,x+362,y-7,Color(AMBER,.56))
	text("OSSUARY",x-3,237+dy,137,PAPER,TITLE)
	text("LINE",x-3,358+dy,137,PAPER,TITLE)
	# Patinated impression in the display type.
	for i in 530:
		var q=Vector2(83+fposmod(sin(i*31.7)*1191.,431.),122+fposmod(cos(i*27.1)*972.,239.))
		line(q.x,q.y,q.x+1.+i%4,q.y-.7,Color(.06,.09,.08,.21),1.+(i%3)*.43)
	text("W E S T   B A N K    /    1 3 4 4   M",84,672,13,SOFT)
	text("D-PAD   SELECT      A   ACCEPT" if g.pad.enabled else "F11   FULLSCREEN",1220,672,13,SOFT,CODE,2)

func row(label,action,x,y,w=355.,value="",height=43.):
	var index=items.size()
	items.append([Rect2(x-16,y-31,w+28,height),action])
	var on=index==selection
	var col=AMBER if on else PAPER
	if on:
		var dx=3.*sin(time*3.) if g.prefs.motion else 0.
		diamond(Vector2(x-7+dx,y-9),5,col,true)
		line(x-37,y-9,x-19+dx,y-9,col,1.5)
	text(label.to_upper(),x+(13 if on else 3),y,28,col,COND)
	if value!="":text(value,x+w,y-3,16,col if on else SOFT,CODE,2)

func menu():
	var mode=g.mode
	var saved=g.archive.journey
	if mode=="title":
		title_type()
		var y=407
		if saved!=null:
			row("Continue","continue",86,y)
			text("%s    /    %d HP"%[g.NAMES[int(saved.stage)].to_upper(),saved.hp],261,y-5,14,SOFT)
			y+=47
		row("New journey" if saved!=null else "Begin journey","new",86,y)
		row("Transmission","reel",86,y+45)
		row("Field manual","guide",86,y+90)
		row("Settings","settings",86,y+135)
		row("Quit","exit",86,y+180)
		return
	rect(0,0,1280,720,Color("060d0ede") if mode!="pause" else Color("060d0eac"))
	if mode=="pause":
		rect(0,0,514,720,Color("0a1114be"))
		text("0%d   /   %s"%[g.stage+1,g.NAMES[g.stage].to_upper()],82,107,15,AMBER)
		text("LINE HELD",80,210,92,PAPER,TITLE)
		row("Resume","play",86,307)
		row("Crew ledger","log",86,360)
		row("Field manual","guide",86,413)
		row("Settings","settings",86,466)
		row("Save to title","save",86,519)
		row("Save and quit","exit",86,572)
		text("START   RESUME" if g.pad.enabled else "ESC   RESUME",85,664,14,SOFT)
		return
	if mode in ["won","dead"]:
		var won=mode=="won"
		text("0%d   /   %s"%[g.stage+1,g.NAMES[g.stage].to_upper()],103,166,16,AMBER)
		text("WEST BANK" if won else "LINE SEVERED",99,285,108,PAPER,TITLE)
		text(g.note,103,338,23,SOFT,COND)
		text("%d DOWN     /     %d OF 6 CREW TAGS"%[g.kills,g.tags.size()],104,390,16,PATINA)
		if won and g.prefs.captions and g.mix.radio_text!="":text("VALE   /   "+g.mix.radio_text,103,442,22,PAPER,COND)
		row("New journey" if won else "Retry intake" if g.retry_boss else "Retry leg","start" if won else "retry",105,504)
		row("Title screen","title",105,559)
		return
	if mode in ["confirm","failed"]:
		text("REPLACE JOURNEY?" if mode=="confirm" else "SAVE FAILED",100,260,74,PAPER,TITLE)
		text("The current journey will be erased." if mode=="confirm" else "Your last changes could not be written to disk.",103,322,24,SOFT,COND)
		row("Go back","back",105,425)
		row("Replace and begin" if mode=="confirm" else "Quit without saving","start" if mode=="confirm" else "force",105,481)
		return
	var head={"guide":"FIELD MANUAL","settings":"SETTINGS","log":"CREW LEDGER"}.get(mode,"")
	text(head,105,123,68,PAPER,TITLE)
	line(107,151,1172,151,Color(SOFT,.46))
	text("WEST BANK   /   RAIL DIVISION",1172,116,15,AMBER,CODE,2)
	if mode=="settings":
		for i in SETTINGS.size():
			var key=SETTINGS[i]
			var v=g.prefs[key]
			var value=str(v)+"%"
			if key=="quality":value=["Performance","Balanced","High","Auto"][v]
			elif v is bool:value="On" if v else "Off"
			row(OPTIONS[i],key,112,204+i*48,732,"<  "+value.to_upper()+"  >")
		text("D-PAD LEFT  /  RIGHT    ADJUST" if g.pad.enabled else "LEFT  /  RIGHT    ADJUST",1172,661,14,SOFT,CODE,2)
	elif mode=="guide":
		var sections=[
			["01    DRAISINE","E     Drive, brake, leave or board","F     Switch battery and coal","R     Repair with scrap","Loud engines draw the Cantor.","Use coal briefly to recharge.","Drive to outrun the rising Tide."],
			["02    ON FOOT","WASD    Move      SHIFT    Run","SPACE    Jump      C    Crouch","E     Interact      F    Lamp","P     Throw a noise lure","G     Collect medicine","H     Heal      J    Crew ledger"],
			["03    CONTACT","LMB     Strike or fire","RMB     Focus      R    Reload","Q     Cycle      B    Fire mode","1     Shard      2    Ember","3     Choir after the Mill","ESC    Pause      F11    Screen"]]
		if g.pad.enabled:
			sections=[
				["01    DRAISINE","X    Drive, brake, leave or board","RB    Switch battery and coal","D-pad up    Repair with scrap","Loud engines draw the Cantor.","Use coal briefly to recharge.","Drive to outrun the rising Tide."],
				["02    ON FOOT","LS    Move      Click LS    Run","A    Jump      B    Crouch","X    Interact      RB    Lamp","LB    Throw a noise lure","D-pad left    Collect medicine","Right    Heal      Down    Crew ledger"],
				["03    CONTACT","RS    Look      Click RS    Fire mode","RT    Strike or fire      LT    Focus","Y    Cycle      D-pad up    Reload","A B X Y    Terminal switches","LB    Reset      RB    Continue","START    Pause      BACK    Manual"]]
		for i in 3:
			var x=109+i*364
			text(sections[i][0],x,211,17,AMBER)
			for j in 6:text(sections[i][j+1],x,259+j*37,22,PAPER,COND)
		text("AT EACH STOP",109,515,16,PATINA)
		text("Follow the diamond to the fuse, restore the relay, then solve the terminal inside the service wing.",109,556,24,PAPER,COND)
		text("Light briefly stuns the Fold. Leave the wall bodies alone. Carry six crew tags home for a different ending.",109,588,24,PAPER,COND)
	elif mode=="log":
		for i in 6:
			var y=202+i*66
			var recovered=i in g.tags
			text("0%d    %s"%[i+1,g.NAMES[i].to_upper()],110,y,16,PATINA if recovered else SOFT)
			text(g.TAGS[i] if recovered else "Missing",360,y,22,PAPER if recovered else SOFT,COND)
			if recovered:text(g.RECORDS[i],608,y,21,AMBER,COND)
		text("%d / 6 RECOVERED"%g.tags.size(),1172,659,15,PATINA,CODE,2)
	row("B    Back" if g.pad.enabled else "Back","back",110,663)

func change(key,dir):
	var v=g.prefs[key]
	if v is bool:g.prefs[key]=not v
	elif key=="quality":g.prefs[key]=wrapi(v+dir,0,4)
	else:g.prefs[key]=clampi(v+dir*5,0,100)
	g.configure()

func choose(action,dir=1):
	g.mix.sound("click",.36)
	match action:
		"reel":g.reel.start(g)
		"continue","start","retry":g.launch(action)
		"new":
			if g.archive.journey!=null or g.archive.error!="":
				g.back="title"
				g.open_menu("confirm")
			else:g.launch("start")
		"play","title":g.open_menu(action)
		"settings","guide","log":
			g.back=g.mode
			g.open_menu(action)
		"exit","save":g.save_stop(action=="exit")
		"force":g.shutdown()
		"back":g.open_menu("pause" if g.mode=="failed" else g.back)
		_:if action in SETTINGS:change(action,dir)

func menu_input(e,key):
	if key in [KEY_ESCAPE,KEY_TAB,KEY_J,KEY_F1]:
		if g.mode=="pause":choose("play")
		elif g.mode in ["dead","won"]:choose("title")
		elif g.mode!="title":choose("back")
		return
	if items.is_empty():return
	if key in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		selection=wrapi(selection+(-1 if key in [KEY_UP,KEY_W] else 1),0,items.size())
		g.mix.sound("click",.18,1.3)
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]:choose(items[selection][1])
	elif key in [KEY_LEFT,KEY_RIGHT] and items[selection][1] in SETTINGS:choose(items[selection][1],-1 if key==KEY_LEFT else 1)
	elif e is InputEventMouse:
		for i in items.size():
			if not items[i][0].has_point(e.position):continue
			if selection!=i:g.mix.sound("click",.15,1.22)
			selection=i
			if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
				choose(items[i][1],-1 if e.position.x>590 and e.position.x<770 else 1)
			break

func panel_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for pin in pins:
			if pin[0].has_point(e.position):
				g.actions.append(pin[1])
				break

func panel():
	pins.clear()
	var s=state
	var i=int(s.station)
	var v=s.values
	var ok=s.cleared
	rect(0,0,1280,720,Color("03080be6"))
	rect(219,104,842,513,Color("142122eb"))
	rect(220,104,840,3,PATINA if ok else AMBER)
	text("0%d   /   %s   •   INTERLOCK"%[i+1,s.room.to_upper()],640,156,16,AMBER,CODE,1)
	text(("Intake Hall open" if i==5 else "Line restored") if ok else s.goal,640,234,64,PAPER,COND,1)
	var clue=CLUES[i].replace("Press R ","Press LB " if g.pad.enabled else "Press R ")
	if ok:clue="The Kiln Host guards the track. Enter the intake hall when ready." if i==5 else "The cab is unlocked. Search the side rooms or follow the diamond back."
	text(clue,640,275,21,SOFT,COND,1)
	var count=PINS[i].size()
	for n in count:
		var x=640+(n-(count-1)*.5)*155
		var area=Rect2(x-68,309,136,142)
		var val=v[n] if v.size()>n else 0
		var lit=[val==1,val==0,val==s.file_number[n] if i==2 else false,n in v,val==1,val==2][i]
		var col=PATINA if lit else AMBER if area.has_point(get_local_mouse_position()) and not ok else SOFT
		draw_rect(area,Color(col,.16 if lit else .04))
		draw_rect(area,Color(col,.87 if lit else .42),false,1.3)
		if not ok:pins.append([area,"pin"+str(n)])
		text("ABXY"[n] if g.pad.enabled else n+1,x-57,332,14,col)
		var center=Vector2(x,367)
		if i==5:
			for j in 4:rect(x-22,385-j*13,44,9,AMBER if j<val else Color("3d524e"))
		elif i==1:
			draw_arc(center,28,0,TAU,32,col,2.,true)
			var u=Vector2.UP.rotated(val*PI*.5)
			var p=center+u*20
			draw_line(center-u*13,p,col,3.,true)
			for k in [-1,1]:draw_line(p,p-u*11+u.orthogonal()*k*9,col,3.,true)
		elif i==0:
			for rad in [8,24,28]:draw_arc(center,rad,0,TAU,36,col,2.,true)
			for j in 5:
				var vec=Vector2.UP.rotated(j*TAU/5+float(lit)*.4)
				draw_line(center+vec*8,center+vec*24,col,3.,true)
		elif i==2:
			rect(x-29,337,58,64,Color(INK,.93))
			text(str(val),x,392,54,col,TITLE,1)
			line(x-29,369,x+29,369,Color(INK,.6))
			for k in [-1,1]:rect(x+24*k-2,366,4,7,col)
		elif i==3:
			rect(x-19,361,38,11,col)
			rect(x-5,348,10,38,col)
		else:
			for k in 6:
				var vec=Vector2.UP.rotated(k*PI/3)
				diamond(center+vec*19,8,col,lit)
			draw_circle(center,5,col)
		text(PINS[i][n],x,432,23,col,COND,1)
	var status=s.feedback
	if not ok:
		match i:
			0:status="PRESSURE    %d / 9 BAR"%(v[0]+3*v[1]+4*v[2]+6*v[3])
			1:status="ALIGNED    %d / 3"%v.count(0)
			2:status="ROW    %d%d      /      DRAWER    %d"%v
			3:
				var sequence=s.chart
				status="RETRY   " if status!="" else "CHART   "
				for j in len(sequence):
					var token=str(sequence[j])
					status+=("[ "+token+" ]" if j==v.size() else token)+"  "
			4:status="LIT    %d / 4"%v.count(1)
			5:if status=="":status="FLOW    I > II > III > IV > I"
	text(status.to_upper(),640,501,18,PATINA if ok else PAPER,CODE,1)
	line(267,532,1013,532,Color(SOFT,.3))
	if not ok:
		pins.append([Rect2(254,545,229,60),"reset"])
		text(("[LB]" if g.pad.enabled else "[R]")+"  RESET",268,581,16,SOFT)
	pins.append([Rect2(782,545,244,60),"ok" if ok else "leave"])
	text(("[RB]  CONTINUE" if ok else "[START]  DISCONNECT") if g.pad.enabled else ("[E]  CONTINUE" if ok else "[ESC]  DISCONNECT"),1013,581,16,AMBER,CODE,2)

func wayfinding(s):
	if s.boss or s.action!="" or (s.target>0. and (s.aim or s.alert)):return
	var p=Vector2(s.x*1280,s.y*720)
	var at=p.clamp(Vector2(53,161),Vector2(1227,541))
	if s.has("map") and at.x>1057 and at.y<292:at.y=292
	if absf(at.x-640.)<87. and absf(at.y-360.)<96.:at.y=259
	var col=Color(AMBER,.91)
	var delta=p-at
	if delta.length()>6.:
		var dir=delta.normalized()
		for k in [-1,1]:draw_line(at+dir*15,at+dir*9+dir.orthogonal()*k*5,col,2.,true)
	diamond(at,10.,SHADE,true)
	diamond(at,9.,col)
	diamond(at,2.5,col,true)
	text("%d m"%ceili(s.distance),at.x,at.y+30,14,PAPER,CODE,1)

func survey(s):
	var origin=Vector2(1108,112)
	rect(1100,104,142,142,Color("05111199"))
	for cell in s.map:
		var p=origin+Vector2(cell[0],6-cell[1])*18.
		draw_rect(Rect2(p,Vector2(17,17)),Color("467672b3"))
		var token=cell[2]
		var name={"A":"+","T":"T","S":"S","P":"O","K":"#","X":"X","F":"F"}.get(token,"")
		if token=="P" and s.cleared:continue
		text(name,p.x+8,p.y+14,13,AMBER if token==s.token else PAPER,CODE,1)
	var v=origin+Vector2(s.local[0],7.-s.local[1])*18.
	var d=Vector2.UP.rotated(-s.local[2])
	draw_colored_polygon(PackedVector2Array([v+d*8,v-d*5+d.orthogonal()*5,v-d*3,v-d*5-d.orthogonal()*5]),AMBER)
	text("%d/3 FINDS   %d/6 TAGS"%[s.found,s.tags],1240,266,13,PATINA,CODE,2)

func center_note(t,y,col=PAPER,sz=21):
	if t=="":return
	var w=COND.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	rect(626-w*.5,y-sz-2,w+28,sz+11,Color("050911ad"))
	text(t,640,y,sz,col,COND,1)

func hud():
	var s=state
	var cab=not s.walk
	var tide_color=SIGNAL if s.tide>.77 else PATINA
	rect(41,38,3,49,AMBER)
	var place=s.room if s.interior else s.name
	text("0%d   /   %s"%[s.station+1,place.to_upper()],56,52,15,AMBER)
	text(s.goal.to_upper(),55,85,29,PAPER,COND)
	if cab:
		text("%d m"%ceili(s.distance),380,52,15,SOFT)
		gauge(56,101,342,1.-s.distance/192.,AMBER,2.)
		for i in 7:diamond(Vector2(56+i*57,102),4.,PATINA if i<s.station else AMBER if i==s.station else SOFT,i<=s.station)
	else:
		keycap("F",43,122,PATINA if s.lamp else SOFT)
		text("LAMP  %d%%"%s.light,79,121,14,SIGNAL if s.light<18 else PATINA if s.lamp else SOFT)
		gauge(79,129,85,s.light/100.,PATINA if s.lamp else SOFT,2.)
	text("HULL  %d"%roundi(s.hull),1095,52,15,SIGNAL if s.hull<40 else PAPER,CODE,2)
	gauge(1005,63,90,s.hull/100.,AMBER)
	text("TIDE  %d%%"%roundi(s.tide*100.),1240,52,15,tide_color,CODE,2)
	gauge(1140,63,100,s.tide,tide_color)
	if s.boss:
		text("KILN HOST     /     %s"%["I","II","III"][s.cycle-1],640,48,16,PAPER,CODE,1)
		gauge(473,60,334,float(s.bossHP)/s.maxBoss,SIGNAL,6.)
		var cue="Eye exposed" if s.open else "Shell closed"
		if s.warn and s.impactIn>0.:
			if s.attack=="Pulse":cue="Pulse   /   Get ready" if s.impactIn>.64 else "JUMP NOW"
			else:cue="Spores   /   Clear" if s.safe else "SPORES   /   MOVE AWAY"
		center_note(cue,108,AMBER if s.warn else PAPER,25)
	elif s.walk:
		if s.has("map"):survey(s)
		var cue="%d HOSTILE%s"%[s.alive,"S" if s.alive!=1 else ""]
		if s.warden:cue+="   /   %d WARDEN%s"%[s.warden,"S" if s.warden!=1 else ""]
		if s.contact:cue="ROOTS  -%d HP/s   MOVE"%s.contact
		elif s.tearing:cue="WALL BREAKING"
		elif s.danger:cue="EVADE"
		elif s.rush>0:cue="NEST STIRRED" if s.interior else "MORE INCOMING"
		elif s.fumes:cue="SPORES   /   MOVE"
		elif s.interior and s.alert:cue="THEY HEARD YOU"
		elif s.interior and s.guards>0:cue="ROOT DAMAGE  -%d"%s.guards
		if not s.inArena:text(cue,1241,94,14,SIGNAL if s.danger or s.contact or s.alert or s.tearing or s.fumes else SOFT,CODE,2)
	if location>0. and s.phase=="dock" and cab:
		var f=minf(1.,minf(3.8-location,location)*2.)
		text("P L A T F O R M    0%d"%(s.station+1),640,164,14,Color(AMBER,f),CODE,1)
		text(s.name.to_upper(),640,220,52,Color(PAPER,f),TITLE,1)
	elif not s.boss:center_note(s.note,148)
	if s.memo!="":center_note(s.memo,189,PATINA)
	if g.prefs.captions and g.mix.radio_text!="":center_note(g.mix.radio_text,555,PAPER,21)
	if cab:cab_hud(s)
	else:combat_hud(s)
	if s.job!="":
		var msg={"heal":"Healing","collect":"Taking syringe","reload":"Reloading"}[s.job]
		center_note(msg+"   %d%%"%roundi(s.progress*100.),479,PAPER)
		gauge(555,492,170,s.progress,PATINA,4.)

func cab_hud(s):
	text("%02d"%roundi(s.speed*3.6),41,621,47,PAPER,TITLE)
	text("KM/H",117,620,16,PAPER)
	text("COAL   %.1f"%s.fuel,205,619,15,AMBER)
	text("CELL   %d%%"%s.charge,44,651,15,PATINA)
	gauge(44,663,121,s.charge*.01,PATINA,5)
	text("NOISE  %d%%"%s.noise,205,651,15,SIGNAL if s.noise>56 else SOFT)
	gauge(205,663,121,s.noise*.01,SIGNAL if s.noise>56 else AMBER,5)
	if s.phase=="ride":
		keycap("F",855,652)
		text("BATTERY" if s.aux else "FIRE COAL",891,653,23,PAPER,COND)
	rect(1028,612,212,59,SHADE)
	draw_rect(Rect2(1028,612,212,59),Color(AMBER,.78),false,1.)
	keycap("E",1047,648,AMBER)
	text(s.action.to_upper(),1085,650,24,AMBER,COND)
	if s.hull<100 and s.scrap>0:text(("[UP]" if g.pad.enabled else "[R]")+"  REPAIR   /   %d SCRAP"%s.scrap,1236,596,15,PATINA,CODE,2)
	if s.hp<100:text("%d HP   /   [%s] MEDS %d"%[s.hp,"RIGHT" if g.pad.enabled else "H",s.small+s.large],640,658,15,PAPER,CODE,1)
	if s.hp==100 and s.station==0 and g.distance< -178 and not g.throttle:text("BACK   FIELD MANUAL" if g.pad.enabled else "F1   FIELD MANUAL",640,658,14,PAPER,CODE,1)

func combat_hud(s):
	wayfinding(s)
	var health=SIGNAL if s.hp<36 else PATINA
	text(s.hp,43,647,36,health,TITLE)
	for i in 10:gauge(121+i*14,634,12,(s.hp-10*i)*.1,health,7)
	text("HUNTED" if s.alert else "CROUCHED" if s.crouch else "RUNNING" if s.running else "QUIET",44,676,14,SIGNAL if s.alert else SOFT)
	text("%d DOWN"%s.kills,258,676,14,SOFT,CODE,2)
	if not s.inArena:text(("[LB]" if g.pad.enabled else "[P]")+" LURE  %d"%s.cans,459,665,15,SOFT)
	text(("[RIGHT]" if g.pad.enabled else "[H]")+" MEDS  %d"%(s.small+s.large),636,665,15,PATINA if s.large else SOFT)
	var choir=s.weapon==3
	var knife=s.weapon==1
	var count=s.rounds if choir else s.mag
	var number=[2,1,0,3][s.weapon]
	text("%s    /    %s"%["Y" if g.pad.enabled else str(number),["EMBER","SHARD","","CHOIR"][s.weapon]],1235,608,15,AMBER,CODE,2)
	if not knife:
		text("%02d"%count,1160,664,50,PAPER if count else SIGNAL,TITLE,2)
		text("/ %02d"%(s.stockpile if choir else s.reserve),1236,660,21,SOFT,CODE,2)
		text("AUTO" if choir else ("[RS]" if g.pad.enabled else "[B]")+(" BURST" if s.pair else " SINGLE"),1073,656,15,AMBER,CODE,2)
		if count<(2 if s.pair and not choir else 1) and s.job=="":text("[UP] RELOAD" if g.pad.enabled else "[R] RELOAD",1073,629,14,SIGNAL,CODE,2)
	else:text("QUIET CUT",1235,655,31,PAPER,COND,2)
	if s.action!="" and s.job=="":center_note(("[X]   " if g.pad.enabled else "[E]   ")+s.action.to_upper(),471,AMBER,25)
	if s.near and s.job=="":center_note(("[LEFT]" if g.pad.enabled else "[G]")+"   COLLECT SYRINGE    /    %d"%s.stock,510,PATINA)
	if s.job!="":return
	var tint=SIGNAL if s.target>0. else PAPER
	var p=Vector2(640,360)
	var gap=7.+s.kick*12.+s.jump*2.+s.slash*8.
	draw_circle(p,2.7,SHADE)
	draw_circle(p,1.65,tint)
	for i in 4:
		var dir=Vector2.UP.rotated(PI*.5*i)
		if s.focus<.95:
			draw_line(p+dir*gap,p+dir*(gap+6.),Color(tint,.85-s.focus*.85),1.7,true)
		if s.mark>0.:
			var m=dir.rotated(PI*.25)
			draw_line(p+m*10.,p+m*(15.+17.*s.mark),SIGNAL if s.fatal else AMBER if s.critical else PAPER,2.,true)
	if s.mark>0.:text(("CROWN  " if s.critical else "")+str(s.power),672,336,14,AMBER if s.critical else PAPER)
	if s.target>0. and not s.boss:gauge(608,316,64,s.target,SIGNAL if s.big else AMBER,3.)
