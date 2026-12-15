extends "res://city.gd"

var pair=false
var next_pulse=0.
var trigger_time=0.
var held_latch=false
var crit=false
var aim_head=false
var hit_power=0
var motion=Vector3.ZERO
var strafe=0.
var sprint=false
var released=false
var vent=0.
var fumes=false
var last_turn=0.
var roar=0.
var kick_vel=0.
var pitch_impulse=0.
var gait_mix=0.
var strike_side=1.
var combat_t=0.
var landing_t=0.
var pickup_tip=""

var web
var phase="title"
var stage=0
var distance=-192.
var speed=0.
var throttle=false
var aux=false
var fuel=2.
var charge=82.
var hull=100.
var noise=0.
var tide=0.
var cans=2
var scrap=0
var walking=false
var crouch=false
var pos=Vector3.ZERO
var yaw=0.
var pitch=0.
var gait=0.
var invuln=0.
var alert_cd=0.
var has_fuse=false
var online=false
var cooldown=0.
var step_cd=0.
var clack=0.
var note=""
var note_time=0.
var hit=0.
var checkpoint={}
var event_queue=[]
var hud_timer=0.
var move_speed=0.
var alerted=false
var ready_sent=false
const CLIP=6
const PACKS=[0,2,3,5,6,8,10]
const PATROLS=[2,3,5,6,7,8]
const STRENGTH=[78,112,142,160,180,198]
var hp=100
var weapon=0
var choir=false
var choir_mag=0
var choir_stock=0
var mag=CLIP
var reserve=18
var meds=[]
var pharmacy=[]
var stock=[]
var dose=0
var busy=""
var duration=0.
var job=0.
var kills=0
var arrivals=[]
var reinforcements=0
var altitude=0.
var vertical=0.
var eye_height=1.67
var landing=0.
var attack_cd=0.
var slash=0.
var kick=0.
var draw_time=0.
var sway=Vector2.ZERO
var marked=0.
var fatal=false
var pressed=false
var sighted=false
var focus=0.
var tactile=false
var aim_target=null
var reload_click=false
var rush_note=0.
var strain=0.
var breathing=0.


func setup():
	phase="ride"
	stage=0
	new_loadout()
	distance=-192.
	hull=100.
	charge=82.
	fuel=2.
	scrap=0
	cans=2
	reset_leg()
	save_leg()

func reset_leg():
	reset_station()
	tide=0.
	speed=0.
	throttle=false
	aux=false
	noise=0.
	hit=0.
	crouch=false
	walking=false
	online=false
	has_fuse=false
	cooldown=.25
	note_time=0.
	invuln=0.
	gait=0.
	move_speed=0.
	pos=Vector3(2.32,0,0)
	yaw=0.
	pitch=0.
	for f in foes:f.body.hide()
	for st in stations:st.cache.show()
	phase="ride"
	alerted=false
	alert_cd=0.
	clack=0.
	event_queue.clear()
	train.transform=rail(distance)

func save_leg():
	if stage>=2 and not choir:
		choir=true
		choir_mag=30
		choir_stock=30
	checkpoint={"choir":choir,"rounds":choir_mag,"stock":choir_stock,"station":stage,"at":distance,"hull":hull,"charge":charge,"coal":fuel,"cans":cans,"scrap":scrap,"hp":hp,"weapon":weapon,"mag":mag,"pair":pair,"reserve":reserve,"meds":meds.duplicate(),"kills":kills}

func retry():
	stage=checkpoint.station
	distance=checkpoint.at
	hull=maxf(62.,checkpoint.hull)
	charge=maxf(52.,checkpoint.charge)
	fuel=maxf(1.,checkpoint.coal)
	cans=maxi(2,checkpoint.cans)
	scrap=checkpoint.scrap
	hp=maxi(65,checkpoint.hp)
	weapon=checkpoint.weapon
	choir=checkpoint.choir
	choir_mag=checkpoint.rounds
	choir_stock=checkpoint.stock
	mag=checkpoint.mag
	pair=checkpoint.pair
	reserve=checkpoint.reserve
	meds=checkpoint.meds.duplicate()
	kills=checkpoint.kills
	reset_leg()

func say(s,seconds=3.):
	note=s
	note_time=seconds

func snd(s):
	event_queue.append(s)

func damage(v):
	if walking:
		hp=maxi(0,hp-int(v))
	else:hull=maxf(0.,hull-v)
	hit=1.
	snd("hurt")
	if hull<=0. or hp<=0:
		phase="dead"
		throttle=false
		aux=false
		speed=0.
		say("The Tide swallowed the line." if tide>=.96 else ("A Listener found you." if walking else "The Cantor tore the cab open."),500)

func handle(act):
	if phase not in ["ride","dock"]:return
	if act=="q":act="swap"
	if (slash>0. or next_pulse>0.) and act in ["e","g","h","r","1","2","3","swap","b"]:return
	if busy!="" and act in ["e","g","h","r","attack","swap","1","2","3","p","b","jump"]:
		if act==job_input():
			busy=""
			say("Cancelled",.7)
		return
	if act=="h":
		if hp==100:say("Health full",1.)
		elif meds.is_empty():say("No syringes",1.)
		else:
			dose=50 if 50 in meds and (hp>=50 or not 100 in meds) else 100
			start_job("heal",2.)
		return
	if walking and act in ["attack","swap","1","2","3","jump","g","r","b"]:
		station_action(act)
		return
	match act:
		"e":
			if cooldown>0.:return
			cooldown=.32
			if walking:
				if pos.distance_to(target())>2.24:
					say("Get closer to the marker",1.2)
					return
				if not has_fuse:
					has_fuse=true
					stations[stage].cache.hide()
					case_model.show()
					reserve+=6
					fuel+=2.
					cans+=2 if stage>=2 else 1
					scrap+=1
					charge=minf(100.,charge+19.)
					snd("lever")
					if stage in [0,1,5]:snd("vale"+str(2 if stage==5 else stage))
					else:snd("static")
					say("Fuse  ·  +6 ammo  ·  Medical case open")
					attract(6.5)
				elif needs_aux():
					released=true
					snd("relay")
					say("Airlock open" if stage==3 else "Furnace vented")
					attract(8.)
				elif not online:
					online=true
					snd("relay")
					say("Relay live. Get back to the cab.")
					attract(11.)
				else:
					walking=false
					reset_station()
					snd("lever")
					stage+=1
					phase="ride"
					yaw=0.
					pitch=0.
					move_speed=0.
					crouch=false
					noise=0.
					alerted=false
					for f in foes:f.body.hide()
					save_leg()
					say("Choir unlocked   /   Automatic rifle   /   Slot 3" if stage==2 else "Cab sealed. Engage drive.",4.)
			elif phase=="dock":
				walking=true
				snd("lever")
				pos=Vector3(2.33,0,0)
				yaw=-.48
				pitch=-.075
				if stage>=2:snd("warden")
				say(["Walk softly. They hunt by sound.","Hide behind the freight.","Warden ahead. Watch its crown.","Airlock offline. Find the fuse.","Avoid the glowing vents.","Two Wardens. Vent the furnace."][stage],2.45)
			elif phase=="ride":
				throttle=not throttle
				snd("lever")
				if throttle and charge<=.1 and fuel>0.:aux=true
				if throttle and charge<=.1 and fuel<=0.:say("Emergency crawl  /  No coal")
		"f":
			if walking or phase!="ride":return
			if fuel<=.01:
				say("Coal hopper empty")
				return
			aux=not aux
			snd("lever")
			say("Coal fired. Watch the noise." if aux else "Battery engaged",2.)
		"c":
			if walking and altitude<.05:
				crouch=not crouch
				snd("step")
		"p":
			if not walking:return
			if cans<=0:
				say("No lures left")
				return
			cans-=1
			snd("tin")
			var far=Vector3(WIDTH[stage]-2.1 if pos.x<WIDTH[stage]*.57 else 2.55,0,clampf(pos.z-5.7,-DEPTH[stage]+2.,3.))
			for f in foes:
				if not f.alive:continue
				f.lure=4.7 if f.big else 6.2
				f.wind=0.
				f.to=far
				f.alert=0.
			say("Lure rattling across the platform",2.1)
		"r","patch":
			if scrap<1 or hull>=99.9:
				say("Hull intact" if hull>=99.9 else "Find scrap in a supply case",1.7)
				return
			scrap-=1
			hull=minf(100.,hull+34)
			snd("relay")
			if walking:attract(8.)
			say("Patched  /  +34 hull",1.8)

func transit(dt):
	if aux:
		fuel=maxf(0.,fuel-dt*.115)
		charge=minf(100.,charge+dt*5.8)
		noise+=dt*9.5
		if fuel<=0.:
			aux=false
			say("Coal spent. Battery engaged")
	elif throttle:
		charge=maxf(0.,charge-dt*3.15)
		if charge<=.01 and fuel>0.:
			say("Battery flat. Fire auxiliary power.",1.7)
		noise=maxf(0.,noise-dt*6.7)
	else:noise=maxf(0.,noise-dt*9.)
	if noise>=63. and alert_cd<=0.:
		alert_cd=14.
		snd("cantor")
		say("Cantor above. Cut auxiliary power!",3.)
	if noise>=100.:
		damage(36.)
		noise=52.
		alert_cd=1.
		if phase=="dead":return
	var remaining=stage*192.-distance
	var goal=0.
	if throttle:
		goal=15.8 if aux else (11.4 if charge>.01 else 2.35)
		goal=minf(goal,sqrt(remaining*11.)+.36)
	speed=move_toward(speed,goal,dt*(3.7 if speed<goal else 7.))
	distance=minf(stage*192.,distance+dt*speed)
	train.transform=rail(distance)
	clack+=dt*speed
	if clack>6.:
		clack-=6.
		snd("clack")
	if distance>=stage*192.-.04:
		distance=stage*192.
		speed=0.
		throttle=false
		aux=false
		snd("lever")
		if stage==TERMINUS:
			phase="won"
			snd("interlock")
			say("Six relays live. Across the river a train begins to move.",500.)
		else:
			phase="dock"
			online=false
			has_fuse=false
			say("Platform 0"+str(stage+1)+"  /  "+NAMES[stage],3.)
			populate()
			noise=0.

func needs_aux():
	return stage in EXTRA and has_fuse and not released

func target():
	if not has_fuse:return stations[stage].cache.position
	if needs_aux():return stations[stage].secondary.position
	if not online:return stations[stage].switch.position
	return Vector3(1.7,0,.14)

func legal(p,enemy=false):
	p.x=clampf(p.x,1.69,WIDTH[stage]-(2.38 if stage==5 else 1.47))
	p.z=clampf(p.z,-DEPTH[stage]+.92,4.33)
	for wall in stations[stage].walls:
		if not enemy and wall.x>=4 and altitude>=1.56:continue
		var diff=p-wall
		var margin=Vector2(.82,.87) if wall.x<4 else Vector2(1.52,1.13)
		if absf(diff.x)<margin.x and absf(diff.z)<margin.y:
			if margin.x-absf(diff.x)<margin.y-absf(diff.z):
				p.x=wall.x+margin.x*(1 if diff.x>=0 else -1)
			else:p.z=wall.z+margin.y*(1 if diff.z>=0 else -1)
	if not enemy and altitude<1.08:
		for item in [stations[stage].cache,stations[stage].switch,stations[stage].secondary]:
			if item==null:continue
			if item.visible and p.distance_to(item.position)<.83:
				p=item.position+(p-item.position).normalized()*.83
	return p

func walk(stick,dt):
	var pace=1.95 if crouch else (5.94 if sprint and stick.y<-.35 and not sighted else 4.28)
	if busy=="collect":pace*=.3
	elif busy=="heal" or sighted:pace*=.62
	var vel=stick.limit_length()*pace
	var dir=Vector3(vel.x,0,vel.y).rotated(Vector3.UP,yaw)
	motion=motion.lerp(dir,1.-exp(-dt*(8. if altitude>.08 else (17. if stick.length()<.1 else 12.))))
	var previous=pos
	pos=legal(pos+motion*dt)
	move_speed=minf(motion.length(),pos.distance_to(previous)/maxf(.001,dt))
	gait_mix=lerpf(gait_mix,clampf(move_speed/4.28,0.,1.29) if altitude<.1 else 0.,1.-exp(-dt*11.))
	strafe=lerpf(strafe,vel.x/4.28,1.-exp(-dt*9.))
	gait+=move_speed*dt*2.22
	step_cd-=dt
	if move_speed>.3 and step_cd<=0. and altitude<.1:
		snd("step")
		attract(1.3 if crouch else (10. if move_speed>5. else 6.75))
		step_cd=.59 if crouch else (.286 if move_speed>5. else .37)

func attract(radius):
	for f in foes:
		if f.alive and f.at.distance_to(pos)<radius and f.lure<=0.:
			f.to=pos
			f.alert=3.7


func new_loadout():
	choir=false
	choir_mag=0
	choir_stock=0
	hp=100
	kills=0
	weapon=0
	mag=CLIP
	pair=false
	reserve=18
	meds=[]
	pharmacy=[50,50,50,50,50,50,50,100,100,100]
	pharmacy.shuffle()

func reset_station():
	stock=[]
	released=false
	next_pulse=0.
	trigger_time=0.
	held_latch=false
	crit=false
	aim_head=false
	motion=Vector3.ZERO
	gait_mix=0.
	strafe=0.
	vent=0.
	fumes=false
	roar=0.
	kick_vel=0.
	pitch_impulse=0.
	landing_t=0.
	arrivals=[]
	altitude=0.
	vertical=0.
	eye_height=1.67
	landing=0.
	slash=0.
	focus=0.
	attack_cd=0.
	kick=0.
	draw_time=.38
	marked=0.
	busy=""
	aim_target=null
	rush_note=0.
	strain=0.
	breathing=0.
	case_model.hide()
	hand.hide()
	update_burst(1.)
	for f in foes:
		f.alive=false
		f.body.hide()

func populate():
	stock=pharmacy.slice(PACKS[stage],PACKS[stage+1])
	case_model.transform=stations[stage].node.transform.translated_local(stations[stage].cache.position)
	case_model.hide()
	var w=WIDTH[stage]-2.7
	var d=DEPTH[stage]-3.
	var points=[Vector2(7.2,9.6),Vector2(w*.68,d*.67),Vector2(w-.8,d-1.),Vector2(5,d*.8),Vector2(w*.68,d*.43),Vector2(w-1.,6.),Vector2(5.4,d-1.4),Vector2(7.,14.)]
	for i in PATROLS[stage]:
		var big=(i==1 and stage>=2) or (i==6 and stage==5)
		spawn(foes[i],legal(place(points[i]),true),noise>45.,false,big)
	reinforcements=stage+3
	arrivals=[]

func spawn(f,where,rush,emerging,big=false):
	f.alive=true
	f.big=big
	f.size=1.54 if big else rng.randf_range(.966,1.044)
	f.body.mesh=parts["Goliath" if big else "Stalker"]
	for n in 2:
		f.joints[n*4].position.x=(.39 if big else .26)*(-1 if n==0 else 1)
		f.joints[n*4].scale=Vector3(1.49,1.07,1.49) if big else Vector3.ONE
	f.limit=(290+stage*42) if big else STRENGTH[stage]
	f.hp=f.limit
	f.at=where
	f.body.visible=true
	f.to=pos if rush else legal(Vector3(rng.randf_range(5.,WIDTH[stage]-2.),0.,-rng.randf_range(6.,DEPTH[stage]-2.)),true)
	f.lure=0.
	f.alert=5.3 if rush else 0.
	f.step=float(f.index)*1.76
	f.stun=0.
	f.wind=0.
	f.recover=.15
	f.rise=1. if emerging else 0.
	f.fall=0.
	f.turn=atan2(pos.x-where.x,pos.z-where.z)
	f.speed=0.
	f.direction=Vector3.ZERO
	f.route=where
	f.plan=0.
	f.stagger=0.
	f.patrol=0.
	f.pivot=Vector3.ZERO
	f.crown=where+Vector3.UP*1.77*f.size
	f.body.transform=stations[stage].node.transform.translated_local(where+Vector3.UP*((.99-1.88*f.rise)*f.size))
	f.body.scale=Vector3.ONE*f.size

func job_input():
	return {"reload":"r","heal":"h","collect":"g"}.get(busy,"")

func start_job(kind,seconds):
	busy=kind
	duration=seconds
	job=0.
	reload_click=false
	snd("slide" if kind=="reload" else "seal")

func job_tick(dt):
	if busy=="":return
	if busy=="collect" and not near_case():
		busy=""
		say("Stay near the medical case",1.25)
		return
	job+=dt
	if job>duration*.63 and busy=="reload" and not reload_click:
		snd("slide")
		reload_click=true
	if job+.000001<duration:return
	match busy:
		"reload":
			if weapon==3:
				var add=mini(30-choir_mag,choir_stock)
				choir_mag+=add
				choir_stock-=add
			else:
				var amount=mini(capacity()-mag,reserve)
				mag+=amount
				reserve-=amount
			snd("click")
		"heal":
			var before=hp
			hp=mini(100,hp+dose)
			meds.erase(dose)
			snd("mend")
			say("Health +"+str(hp-before),1.3)
		"collect":
			meds.append(stock.pop_front())
			snd("click")
			say("Syringe  +"+str(meds.back())+" HP",1.2)
			case_model.visible=not stock.is_empty()
	busy=""

func near_case():
	return walking and has_fuse and not stock.is_empty() and pos.distance_to(stations[stage].cache.position)<2.38 and altitude<.6

func capacity():
	return 2 if pair else CLIP

func station_action(act):
	match act:
		"1","2","3","swap":
			if slash>0.:return
			if act=="3" and not choir:
				say("Choir unlocks after station 2",1.65)
				return
			var next={"1":1,"2":0,"3":3,"swap":{0:1,1:3 if choir else 0,3:0}[weapon]}[act]
			if next==weapon:return
			weapon=next
			draw_time=.33
			attack_cd=.32
			snd("slide")
		"b":
			if weapon!=0:return
			pair=not pair
			var extra=maxi(0,mag-capacity())
			mag-=extra
			reserve+=extra
			snd("click")
			say("Burst  /  Reload after each pair" if pair else "Single fire",1.5)
		"r":
			if weapon==3:
				if choir_mag>=30:return
				if choir_stock<=0:say("Find a supply box",1.4)
				else:start_job("reload",2.62)
				return
			if weapon or mag==capacity():return
			if reserve==0:say("No reserve ammo",1.2)
			else:start_job("reload",1.65 if pair else 2.2)
		"jump":
			if vertical==0. and busy=="":
				crouch=false
				vertical=8.55
				snd("step")
		"g":
			if not near_case():return
			if meds.size()>=3:
				say("Syringe pouch full",1.)
				return
			start_job("collect",2.)
		"attack":trigger_time=.22

func floor_at():
	for w in stations[stage].walls:
		if w.x>4 and absf(pos.x-w.x)<1.52 and absf(pos.z-w.z)<1.13:return 1.59
	if stations[stage].cache.visible and pos.distance_to(stations[stage].cache.position)<.83:return 1.09
	return 0.

func platform_tick(dt):
	var floor_level=floor_at()
	if altitude>floor_level or vertical>0.:
		vertical-=19.*dt
		altitude+=vertical*dt
		if altitude<=floor_level:
			altitude=floor_level
			vertical=0.
			landing=-.147
			landing_t=.23
			attract(8.)
			snd("step")
	landing*=exp(-dt*13.)
	landing_t=maxf(0.,landing_t-dt)
	combat_t+=dt
	vent=fmod(combat_t,5.6)
	fumes=false
	if stage==4:
		for v in exhaust:
			var hot=vent>3.3
			v.scale=Vector3.ONE*(1.18 if hot else .42+.08*sin(vent*9.))
			if hot and altitude<.91 and pos.distance_to(v.position)<2.1:
				fumes=true
				if invuln<=0.:
					damage(9)
					invuln=1.31
					say("Spore vent  /  Move clear",1.1)
	eye_height=lerpf(eye_height,1.08 if crouch else 1.67,1.-exp(-dt*13.))
	rush_note=maxf(0.,rush_note-dt)
	marked=maxf(0.,marked-dt)
	attack_cd-=dt
	kick*=exp(-dt*15.)
	# Damped sight motion, independent of browser refresh rate.
	for n in ceili(dt*120.):
		var step=dt/ceili(dt*120.)
		kick_vel+=(-360.*pitch_impulse-32.*kick_vel)*step
		pitch_impulse+=kick_vel*step
	draw_time=maxf(0.,draw_time-dt)
	var before=slash
	slash=maxf(0.,slash-dt)
	var doing=busy!=""
	job_tick(dt)
	aim_target=target_in_view(weapon==1)
	if before>.43 and slash<=.43:
		snd("cut")
		if aim_target!=null:impact(aim_target,76,true)
	if next_pulse>0.:
		next_pulse=maxf(0.,next_pulse-dt)
		if next_pulse==0. and mag>0:discharge()
	if not pressed:held_latch=false
	if (pressed or trigger_time>0.) and not doing and attack_cd<=0. and draw_time<=0. and not held_latch:
		if weapon==1:
			strike_side=-strike_side
			slash=.78
			attack_cd=.81
		elif weapon==3:
			if choir_mag>0:
				sing()
				attack_cd=.119+attack_cd if pressed and attack_cd>=-dt else .119
			else:
				held_latch=true
				snd("click")
				say("Reload" if choir_stock>0 else "Choir empty  /  Find supplies",1.1)
		elif mag>0 and (not pair or mag>=2):
			discharge()
			if pair:
				next_pulse=.098
				held_latch=true
			attack_cd=.35 if pair else .305
		else:
			held_latch=true
			attack_cd=.29
			snd("click")
			say("Reload" if reserve>0 else ("Select single" if mag>0 else "Empty  ·  Switch to knife"),.95)
		trigger_time=0.
	trigger_time=maxf(0.,trigger_time-dt)
	if hp<=35:
		breathing-=dt
		if breathing<=0.:
			breathing=2.4
			snd("breath")

# A struck colony resonates into neighbouring creatures, once per hit.
# The hit marker, weak point multiplier and camera stay with the main target.
func sing():
	choir_mag-=1
	kick=.72
	kick_vel+=.44 if sighted else .91
	snd("choir")
	var lethal=false
	if aim_target!=null:
		var primary=aim_target
		var head=aim_head
		aim_head=false
		var linked=0
		for f in combatants():
			if f==primary or not f.alive or f.rise>.62:continue
			var spread=f.at-primary.at
			if spread.length_squared()>7.84:continue
			if blocked(primary.at+Vector3.UP*1.3,spread,1.):continue
			impact(f,19,false)
			lethal=lethal or fatal
			linked+=1
			if linked==3:break
		aim_head=head
		aim_target=primary
		impact(primary,67 if head else 38,false)
		lethal=lethal or fatal
	call_pack(lethal)

func discharge():
	mag-=1
	kick=1.
	kick_vel+=.69 if sighted else 1.53
	snd("report")
	var lethal=false
	if aim_target!=null:
		var reach=pos.distance_to(aim_target.at)
		var value=roundi(lerpf(108.,31.,smoothstep(2.75,16.,reach))) if pair else 48
		if aim_head:value=roundi(value*2.15)
		impact(aim_target,value,false)
		lethal=fatal
	call_pack(lethal)

# Test the sight line against the same column and freight layout used by movement.
func blocked(origin,direction,reach):
	for w in stations[stage].walls:
		var post=w.x<4
		var extent=Vector3(.41,2.52,.45) if post else Vector3(1.17,.79,.78)
		var bounds=AABB(w-Vector3(extent.x,0,extent.z),extent*2.)
		if bounds.intersects_segment(origin,origin+direction*reach)!=null:return true
	return false

func combatants():
	return foes

func target_in_view(close):
	var best=null
	var score=INF
	aim_head=false
	var eye=pos+Vector3.UP*(eye_height+altitude+landing+gait_mix*.023*sin(gait*2.))
	var angle=pitch+pitch_impulse
	var forward=Vector3(0,sin(angle),-cos(angle)).rotated(Vector3.UP,yaw)
	for f in combatants():
		if not f.alive or f.rise>.62:continue
		var center=f.at+Vector3.UP*((1.112-f.rise*1.82)*f.size-f.get("hiding",0.)*.38)
		var range_to=center.distance_to(eye)
		if close and range_to>2.51+.32*int(f.big):continue
		var head=f.crown-eye
		var dist=head.dot(forward)
		var assist=minf(.21,maxf(0.,dist)*(.023 if tactile else .006))
		var gap=(head-forward*dist).length()
		var head_hit=not close and dist>0. and gap<=.30*f.size+assist
		var delta=center-eye
		var along=delta.dot(forward)
		if along<.015:continue
		var off=delta-forward*along
		var width=Vector2(off.x,off.z).length()
		var radius=(.96 if close else (.48 if f.big else .353))*f.size+assist
		if not head_hit and (width>radius or absf(off.y)>((1.11 if close else .745)*f.size+assist)):continue
		var ray=head if head_hit else delta
		if blocked(eye,ray.normalized(),ray.length()-.18):continue
		var cost=along+minf(width,.39)*.61
		if cost<score:
			best=f
			score=cost
			aim_head=head_hit
	return best

func impact(f,power,silent):
	marked=.275
	crit=aim_head and not silent
	hit_power=power
	f.hp-=power
	fatal=f.hp<=0
	f.stun=(.59 if silent else (.35 if crit else .151))*(.46 if f.big else 1.)
	f.stagger=1.
	if not f.big or crit:f.wind=0.
	f.alert=3.4
	f.to=pos
	var source=f.crown if crit else f.at+Vector3.UP*(1.28*f.size)
	burst_at(stations[stage].node.transform*source)
	snd("crack" if fatal else "thud")
	if fatal:
		f.alive=false
		f.fall=.67
		kills+=1
		aim_target=null

func call_pack(lethal):
	for f in foes:
		if f.alive:
			f.lure=0.
			f.alert=6.2
			f.to=pos
	strain=1.
	if reinforcements>0 and (lethal or arrivals.is_empty() and reinforcements==stage+3):
		reinforcements-=1
		arrivals.append(1.55+arrivals.size()*.6)
		rush_note=2.5

# Steer around the closest obstacle blocking the route to the last sound.
func waypoint(f):
	var first=INF
	var wall=null
	var bounds
	for w in stations[stage].walls:
		var e=Vector3(.84,1.,.9) if w.x<4. else Vector3(1.54,1.,1.15)
		var path=AABB(w-e,e*2.)
		var p=path.intersects_segment(f.at,f.to)
		if p!=null and f.at.distance_squared_to(p)<first:
			wall=w
			first=f.at.distance_squared_to(p)
			bounds=e
	if wall==null:return f.to
	var offset=f.at-wall
	var cost=INF
	var best=f.to
	for x in [-1,1]:
		for z in [-1,1]:
			if offset.x*x<bounds.x-.035 and offset.z*z<bounds.z-.035:continue
			var c=wall+Vector3((bounds.x+.32)*x,0,(bounds.z+.32)*z)
			var score=c.distance_to(f.to)+f.at.distance_to(c)
			if c.distance_to(f.at)<.23:continue
			if score<cost:
				cost=score
				best=c
	return best

func animate_actor(f,dt,speed):
	var t=f.step
	var walk_mix=minf(speed/1.85,1.)
	var breath=sin(elapsed*2.64+f.index)
	var sway=sin(t)
	var load=f.wind/(.93 if f.big else .54)
	var lunge=clampf((f.recover-1.02)/.38,0.,1.)
	var high=.985+walk_mix*(.039*absf(sway)-.068)+.012*breath-.13*load
	var height=(high-f.rise*1.88)*f.size
	var basis=Basis(Vector3.UP,f.turn)
	var local=Transform3D(basis,f.at+Vector3.UP*height)
	var lean=.092+.112*walk_mix+.32*lunge-.24*f.stagger-.096*load
	local=local.rotated_local(Vector3.RIGHT,lean)
	local=local.rotated_local(Vector3.FORWARD,sway*.076*walk_mix+breath*.041)
	local=local.scaled_local(Vector3.ONE*f.size)
	f.body.transform=stations[stage].node.transform*local
	f.head.rotation=Vector3(-lean*.72-.14*load,.31*sin(elapsed*2.+f.index)*(.21 if f.alert>0. else 1.),.15*sin(elapsed*3.23+f.index)+f.stagger*.52)
	f.head.position=Vector3(0,.75+breath*.024,.161+.041*walk_mix)
	f.crown=local*f.head.position
	for j in 2:
		var offset=j*4
		var sign_x=1 if j==1 else -1
		var phase_offset=t+j*PI
		var swing=sin(phase_offset)
		var push=maxf(0.,cos(phase_offset))
		var thigh=f.joints[offset+2]
		var shin=f.joints[offset+3]
		var arm=f.joints[offset]
		var fore=f.joints[offset+1]
		thigh.rotation.x=-lean-.081-walk_mix*(.51*swing+.32*push)
		shin.rotation.x=.127+walk_mix*(.83*push+.16)
		arm.rotation.z=sign_x*(.14+walk_mix*.088+load*.72+breath*.065)
		arm.rotation.x=-.29+walk_mix*(swing*.64-.39)-load*1.92-lunge*1.22+.24*sin(t*.37+j)
		fore.rotation.x=-.246-.33*walk_mix*(1.+cos(phase_offset))-.41*load+.17*f.stagger
		fore.rotation.z=sign_x*(-.065-.117*sin(t+.92))

func pursuit(dt):
	alerted=false
	strain=maxf(0.,strain-dt*.29)
	roar=maxf(0.,roar-dt)
	for i in range(arrivals.size()-1,-1,-1):
		arrivals[i]-=dt
		if arrivals[i]<=0.:
			for f in foes:
				if not f.alive and not f.body.visible:
					var entrance=Vector3(WIDTH[stage]-3.,0,-DEPTH[stage]+2.4 if pos.z>-DEPTH[stage]*.48 else 1.9)
					spawn(f,legal(entrance,true),true,true)
					arrivals.remove_at(i)
					snd("breath")
					break
	for f in foes:
		if not f.body.visible:continue
		if not f.alive:
			f.fall=maxf(0.,f.fall-dt)
			f.body.rotate_object_local(Vector3.RIGHT,-dt*2.63)
			f.body.position.y-=dt*(.76+2.*(.67-f.fall))*f.size
			f.body.visible=f.fall>0.
			continue
		f.rise=maxf(0.,f.rise-dt*1.2)
		f.stun=maxf(0.,f.stun-dt)
		f.stagger*=exp(-dt*11.)
		f.recover=maxf(0.,f.recover-dt)
		f.lure-=dt
		f.alert-=dt
		var dist=f.at.distance_to(pos)
		var reach=2.07 if f.big else 1.43
		if walking and dist<reach+.44 and f.lure<=0. and f.recover<=0.:
			f.alert=2.3
			f.to=pos
		if f.wind>0.:
			f.wind=maxf(0.,f.wind-dt)
			if f.wind<=0.:
				if dist<reach+.29 and walking and invuln<=0. and altitude<1.08:
					damage((29+3*stage) if f.big else (16+2*stage))
					invuln=1.58
				f.recover=1.4
				f.to=f.at+(f.at-pos).normalized()*.69
				f.lure=.76
		elif walking and dist<reach and f.rise==0. and f.recover==0. and f.stun==0. and f.lure<=0.:
			f.wind=.93 if f.big else (.59-.036*stage)
			snd("warden" if f.big else "snarl")
		if f.alert>0.:
			alerted=true
			if f.big and roar<=0.:
				snd("warden")
				roar=10.
		f.patrol-=dt
		if (f.to-f.at).length()<.39 and f.lure<=0. and f.alert<=0.:
			f.to=legal(Vector3(rng.randf_range(2.1,WIDTH[stage]-2.3),0,rng.randf_range(-DEPTH[stage]+2.,2.)),true)
			f.patrol=rng.randf_range(.25,1.54)
		f.plan-=dt
		if f.plan<=0. or f.at.distance_to(f.route)<.19:
			f.plan=.26
			f.route=waypoint(f)
		var dir=f.route-f.at
		var hurry=f.alert>0. or f.lure>0.
		var pace=(2.96+.271*stage) if hurry else .81+stage*.061
		pace*=.79 if f.big else (1.+.075*sin(f.step*2.))
		if dir.length()<.09 or (f.patrol>0. and not hurry):pace=0.
		if f.wind>0. or f.stun>0. or f.rise>0.:pace=0.
		f.speed=lerpf(f.speed,pace,1.-exp(-dt*(7. if pace>0. else 21.)))
		f.direction=f.direction.lerp(dir.normalized(),1.-exp(-dt*(8. if f.big else 14.)))
		var delta=f.direction*f.speed*dt
		for other in foes:
			if other.alive and f.index!=other.index:
				var sep=f.at-other.at
				var gap=.36*(other.size+f.size)
				if sep.length()<gap:delta+=sep.normalized()*(gap-sep.length())*minf(dt*5.,.5)
		if walking and dist<reach*.69 and dist>.01:
			delta+=(f.at-pos).normalized()*(reach*.69-dist)*minf(dt*9.,1.)
		var next=legal(f.at+delta,true)
		var speed_now=next.distance_to(f.at)/maxf(.001,dt)
		f.at=next
		var face_dir=pos-f.at if (f.wind>0. or f.recover>.5) else f.direction
		if face_dir.length()>.06:
			f.turn=lerp_angle(f.turn,atan2(face_dir.x,face_dir.z),1.-exp(-dt*(5.8 if f.big else 9.5)))
		f.step+=speed_now*dt*3.93/f.size
		animate_actor(f,dt,speed_now)
	if alerted and alert_cd<=0.:
		snd("breath")
		alert_cd=5.6

# Camera-local first person animation. Keep the glove and held prop on one pivot.
func hand_tick(dt,turn,tilt):
	hand.visible=walking
	sleeve.visible=walking
	flash.visible=walking and kick>.37
	if not walking:return
	var item=2 if busy=="heal" or busy=="collect" else weapon
	for i in held.size():held[i].visible=item==i
	var progress=job/duration if busy!="" else 0.
	var reach=sin(PI*progress)
	var lift=sin(PI*smoothstep(.0,1.,progress))
	var zoom=sighted and weapon!=1 and busy==""
	focus=lerpf(focus,1. if zoom else 0.,1.-exp(-dt*17.))
	var idle=Vector3(1.17,-1.383,-3.54)
	var rot=Vector3(.097,.187,-.103)
	if item in [0,3]:
		flash.position.z=-4.1 if item==3 else -2.02
		if item==3:
			idle=Vector3(1.36,-1.49,-3.65)
			rot=Vector3(.12,.222,-.082)
		idle=idle.lerp(Vector3(0,-1.36,-3.52),focus)
		rot=rot.lerp(Vector3.ZERO,focus)
		var jerk=pitch_impulse*(1.-focus*.62)
		idle+=Vector3(.59,2.09,4.7)*jerk+Vector3(0,.031,.166)*kick
		rot+=Vector3(4.4,-.71,-1.94)*jerk
		if busy=="reload":
			idle+=Vector3(-.31,-.21,.114)*reach
			rot+=Vector3(.22,.45,-.76)*lift
			idle.y+=.103*sin(progress*PI*6.)*reach
	elif item==1:
		idle=Vector3(1.317,-1.16,-3.25)
		rot=Vector3(-.5,-.074,.446)
		if slash>0.:
			var u=1.-slash/.78
			var wind=smoothstep(.0,.26,u)
			var sweep=smoothstep(.27,.62,u)
			var recovery=smoothstep(.62,.99,u)
			var power=sin(PI*sweep)
			idle+=Vector3(.39,.19,.26)*(wind-recovery)
			idle+=Vector3(-2.48,-.31,-.42)*(sweep-recovery)
			idle+=Vector3(-.46,.63*strike_side,-.91)*power
			rot+=Vector3(-.62,.32,-.94)*(wind-recovery)+Vector3(.55,-.59,1.78+.39*strike_side)*(sweep-recovery)
	else:
		idle=Vector3(1.13,-1.46,-3.33)+Vector3(-.51,.73,.12)*reach
		rot=Vector3(.04,-.15,.4+reach*.68)
		if busy=="collect":idle.y-=.61*reach
		else:idle+=Vector3(-.75,-.92,.22)*smoothstep(.56,.94,progress)
	var stride=gait_mix
	sway=sway.lerp(Vector2(clampf(turn,-.095,.095),clampf(tilt,-.085,.085)),1.-exp(-dt*16.))
	var amount=1.-focus*.952
	idle.x+=amount*(sin(gait)*stride*.076+sin(elapsed*1.7)*.013-sway.x*.86)
	idle.y+=amount*(sin(gait*2.)*stride*.047+cos(elapsed*2.4)*.022+sway.y*.78-clampf(vertical*.019,-.1,.14))
	idle.y-=pow(draw_time/.38,2.)*1.6
	rot.z+=amount*(sway.x*.49-strafe*.089+sin(gait+.56)*stride*.036)
	idle.x-=amount*strafe*.08
	idle.y+=amount*landing*.57
	rot.x+=amount*(landing*.34+.024*sin(gait*2.-.39)*stride)
	rot.z-=.55*pow(draw_time/.38,2.)
	hand.position=idle*.062
	hand.scale=Vector3.ONE*.062
	hand.rotation=rot
	var wrist=hand.transform*Vector3(.151,-.12,.317)
	var elbow=Vector3(2.56,-2.56,-1.6)*.062
	var arm=elbow-wrist
	var frame=Basis.looking_at(-arm.normalized(),Vector3.UP)
	sleeve.transform=Transform3D(frame.scaled_local(Vector3(.062,.062,arm.length())),wrist)
	hand_finish.set_shader_parameter("fire",kick)
	hand_finish.set_shader_parameter("ammo_lights",ceilf(choir_mag/6.) if item==3 else -1.)
	hand_finish.set_shader_parameter("tonic",float(dose==100))

func add_combat_state(state):
	var count=0
	var poised=false
	var wardens=0
	for f in combatants():
		if f.alive:
			count+=1
			if f.big:wardens+=1
			poised=poised or f.wind>0.
	var target_hp=0.
	if walking and aim_target!=null and aim_target.alive:
		target_hp=float(aim_target.hp)/aim_target.limit
	state.merge({"hp":hp,"weapon":weapon,"mag":mag,"reserve":reserve,
		"choir":choir,"rounds":choir_mag,"stockpile":choir_stock,"job":busy,
		"progress":job/duration if busy!="" else 0.,"stock":stock.size(),"near":near_case(),
		"small":meds.count(50),"large":meds.count(100),"dose":dose,"kills":kills,
		"alive":count,"incoming":arrivals.size(),"danger":poised,"mark":marked,
		"warden":wardens,"big":aim_target!=null and aim_target.big,"critical":crit,
		"pair":pair,"focus":focus,"power":hit_power,"fumes":fumes,"running":sprint and move_speed>4.65,
		"fatal":fatal,"kick":kick,"slash":slash,"target":target_hp,
		"rush":rush_note,"strain":strain,"jump":altitude,"aim":sighted})
