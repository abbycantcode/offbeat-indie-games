extends Node
const MEMORIES=["platform","mill","bone","ward","glass","kiln","home"]
const LINES={
	"vale0":"This is Vale. The things on the platform are blind. I dropped a bolt… and every head turned.",
	"vale1":"I can hear my daughter in the vents. She’s been dead for nine years.",
	"vale2":"If the board at West Bank still says hold, keep driving. I’ll try the manual release.",
	"platform":"If the voice on the platform sounds like me, keep walking. I’m at West Bank.",
	"mill":"See those coats up there? Nobody came back to collect them. Not one.",
	"bone":"My brother’s in row nine. Third drawer from the door. I wrote his name on the back.",
	"ward":"Last night somebody asked for water. That ward’s been empty for twelve years.",
	"glass":"I left a peach tree under the broken pane. Tell me it’s still there.",
	"kiln":"If the floor starts to shake, get clear of the roots. I’ll keep this channel open.",
	"home":"There you are. I can see your headlights through the rain.",
	"clear":"That’s it. The line is open. Come inside.",
	"crew":"You brought all six tags back. Leave mine on the hook. I’m taking the morning shift."
}
const GAINS={"step":.29,"choir":.42,"report":.48,"warden":.77,"clack":.33,"lever":.56,"click":.29,"cantor":.85,"interlock":.71,"slide":.52}
var loops={}
var bank={}
var voice=AudioStreamPlayer.new()
var transmission=""
var clips=[]
var radio_text=""
var speaking=0.
var rumble=11.
var options
var memory_leg=-1
var gust=0.
var dry=0.

func setup(prefs):
	options=prefs
	add_child(voice)
	for folder in ["sound","media"]:
		for file in ResourceLoader.list_directory("res://"+folder):
			if file.ends_with(".mp3"):
				bank[file.get_basename()]=load("res://"+folder+"/"+file)
	for key in ["wind","rain","drive","engine","hymn","undertow"]:
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=bank[key]
		player.stream.loop=true
		player.volume_db=-80
		player.play()
		loops[key]=player
	set_levels()

func set_levels():
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,options.master*.009)))
	voice.volume_db=linear_to_db(maxf(.00001,options.radio*.01))

func sound(id,amount=.56,rate=1.,where=null):
	if not bank.has(id):
		push_warning("Missing sound "+id)
		return
	var player
	if where is Vector3:
		player=AudioStreamPlayer3D.new()
		player.unit_size=4.2
		player.max_distance=31.
		player.position=where
	else:
		player=AudioStreamPlayer.new()
	player.stream=bank[id]
	player.volume_db=linear_to_db(amount)
	player.pitch_scale=rate
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func hush():
	voice.stop()
	radio_text=""
	speaking=0.
	clips.clear()
	memory_leg=-1
	for c in get_children():
		if c!=voice and not c in loops.values():
			c.stop()
			c.queue_free()

func dispatch(event,g):
	if event in LINES:
		clips.push_back(event)
		return
	var loc=null
	if event in ["warden","snarl","skitter","split","rake","tear","matriarch"] and g.walking:
		var near=10000.
		for f in g.combatants():
			if not f.alive:continue
			var gap=f.at.distance_squared_to(g.pos)
			if gap<near:
				loc=f.head.global_position
				near=gap
		if g.boss_active:loc=g.mother.body.global_position
	var rate=randf_range(.88,1.09) if event in ["step","clack","tear","crack","snarl","thud","cut","report","choir"] else 1.
	sound(event,GAINS.get(event,.62),rate,loc)
	match event:
		"report":sound("strike",.37,randf_range(.91,1.09))
		"split","collapse":sound("shiver",.55,.89,loc)
		"snarl","warden":sound("howl",.45,.72 if event=="warden" else 1.11,loc)
		"matriarch":sound("pulse",.51,.84,loc)

func mix(g,dt,mode):
	var live=mode=="play"
	var indoors=g.walking and g.inside()
	var paused=mode in ["pause","guide","settings","log"] and g.phase in ["ride","dock"]
	for p in get_children():
		if not p in loops.values():p.stream_paused=paused
	if live and g.phase=="ride" and g.throttle and g.stage!=memory_leg and g.stage*192.-g.distance<175:
		memory_leg=g.stage
		clips.push_back(MEMORIES[g.stage])
	if not paused:
		speaking-=dt
		if speaking<0. and not voice.playing:
			radio_text=""
			if not clips.is_empty():
				transmission=clips.pop_front()
				sound("static",.29)
				voice.stream=bank[transmission]
				voice.play()
				radio_text=LINES[transmission]
				speaking=maxf(4.1,voice.stream.get_length()+.6)
		# Transmission has its own two thunder cues. Random weather must not
		# start another sound on top of them, especially during the exit fade.
		if mode!="reel":rumble-=dt
		gust=maxf(0.,gust-dt)
		if mode!="reel" and rumble<=0. and not indoors:
			gust=.52
			sound("storm",.43,randf_range(.87,1.03))
			rumble=randf_range(21.,44.)
	var pace=g.speed if live else 0.
	var levels={"rain":.027 if indoors else (.23 if live else .14),"wind":.055 if indoors else .17,
		"drive":pace/23.,"engine":.54 if live and g.aux else 0.,
		"hymn":(.5 if g.boss_active else .29 if g.alerted else .046) if live else .085,
		"undertow":.41 if indoors else .055}
	if mode=="reel":
		levels.hymn=.52 if g.reel.shot>=2 else .25
		levels.drive=.38 if g.reel.shot==0 else 0.
	loops.drive.pitch_scale=.56+pace/21.
	for key in loops:
		var level=levels[key]*(.53 if paused or voice.playing else 1.)
		var p=loops[key]
		p.volume_db=linear_to_db(maxf(.0001,lerpf(db_to_linear(p.volume_db),level,1.-exp(-dt*5.))))

func stop_all():
	for p in get_children():
		p.stream_paused=false
		p.stop()
