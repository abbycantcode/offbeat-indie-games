extends RefCounted
# Preserve the page's single Web Audio graph and first-gesture unlock.
var game
var gust=0.
var rumble=10.
var clips=[]
var last_leg=-1
const MEMORIES=["platform","mill","bone","ward","glass","kiln","home"]

func hush():
	clips.clear()
	last_leg=-1
	game.web.silence()

func sound(id,volume=.56,rate=1.,where=null):
	var pan=0.
	if where is Vector3:
		var local=game.camera.to_local(where)
		pan=clampf(local.x/maxf(.01,local.length()),-.95,.95)
		volume*=minf(1.,4.2/maxf(.1,local.length()))*(1.-smoothstep(24.,32.,local.length()))
	if volume>.001:game.web.effect(id,volume,rate,pan)

func dispatch(event,_game):
	# Scripted shots bypass the gameplay HUD's usual event list.
	game.web.cue(event)

func tick(dt):
	if game.mode=="play" and game.phase=="ride" and game.throttle and game.stage!=last_leg and game.stage*192.-game.distance<175.:
		last_leg=game.stage
		clips.push_back(MEMORIES[game.stage])
	for clip in clips:game.web.cue(clip)
	clips.clear()
	gust=maxf(0.,gust-dt)
	if game.mode=="play" and not game.inside():
		rumble-=dt
		if rumble<=0.:
			gust=.52
			sound("storm",.38,randf_range(.87,1.03))
			rumble=randf_range(21.,44.)
