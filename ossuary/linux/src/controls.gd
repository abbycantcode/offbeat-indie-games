extends RefCounted
# Pad events share the native command path. Keep state for one active device,
# clearing held axes on focus changes and disconnection.
const NAV={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,
	JOY_BUTTON_BACK:KEY_F1,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}
const GAME={JOY_BUTTON_A:KEY_SPACE,JOY_BUTTON_B:KEY_C,JOY_BUTTON_X:KEY_E,
	JOY_BUTTON_Y:KEY_Q,JOY_BUTTON_LEFT_SHOULDER:KEY_P,JOY_BUTTON_RIGHT_SHOULDER:KEY_F,
	JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_F1,JOY_BUTTON_RIGHT_STICK:KEY_B,
	JOY_BUTTON_DPAD_UP:KEY_R,JOY_BUTTON_DPAD_DOWN:KEY_J,JOY_BUTTON_DPAD_RIGHT:KEY_H,
	JOY_BUTTON_DPAD_LEFT:KEY_G}
const PANEL={JOY_BUTTON_A:KEY_1,JOY_BUTTON_B:KEY_2,JOY_BUTTON_X:KEY_3,JOY_BUTTON_Y:KEY_4,
	JOY_BUTTON_RIGHT_SHOULDER:KEY_E,JOY_BUTTON_LEFT_SHOULDER:KEY_R,JOY_BUTTON_START:KEY_ESCAPE}
var enabled=false
var device=-1
var axes=[0.,0.,0.,0.,0.,0.]
var running=false
var spent=false

func reset():
	axes.fill(0.)
	running=false
	spent=false

func axis(x,y):
	var raw=Vector2(axes[x],axes[y])
	var magnitude=clampf((raw.length()-.18)/.82,0.,1.)
	return raw.normalized()*magnitude

func read(e,g):
	if e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.screen_relative.length_squared()>4.):
		enabled=false
		return 0
	if e is InputEventJoypadMotion:
		if e.axis<0 or e.axis>=axes.size():return 0
		if absf(e.axis_value)<.18 and e.device!=device:return 0
	elif not e is InputEventJoypadButton:return 0
	if e.device!=device:
		reset()
		device=e.device
	if e is InputEventJoypadMotion:
		axes[e.axis]=e.axis_value
		if absf(e.axis_value)>.2:enabled=true
		if e.axis==JOY_AXIS_TRIGGER_RIGHT:
			if e.axis_value<.26:spent=false
			if not spent and e.axis_value>.52:
				spent=true
				if g.mode=="play" and not g.solving and not g.arrival.active:g.actions.append("attack")
		return 0
	if e.button_index==JOY_BUTTON_LEFT_STICK:running=e.pressed
	if not e.pressed:return 0
	enabled=true
	var bindings=NAV if g.mode!="play" else PANEL if g.solving else GAME
	return bindings.get(e.button_index,0)

func apply(packet,prefs,dt):
	if not enabled:return
	var move=axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	var aim=axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	aim*=lerpf(.85,5.2,prefs.sensitivity*.01)*dt*(.35+.65*aim.length())
	packet.x+=move.x
	packet.y-=move.y
	packet.dx+=aim.x
	packet.dy+=aim.y*(-.74 if prefs.invert else .74)
	packet.fire=packet.fire or spent
	packet.aim=packet.aim or axes[JOY_AXIS_TRIGGER_LEFT]>.4
	packet.run=packet.run or running
