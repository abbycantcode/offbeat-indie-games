extends RefCounted
# Maintain the UI at the window's native resolution. Keep 3D at or below a
# 900-line render, then respond to sustained misses, never individual stalls.
const SCALES=[1.,.925,.85,.775,.70,.625]
var step=0
var samples=0
var seconds=0.
var late=0
var clean=0
var wait=0.
var pixels=0

func start(g):
	step=0
	clean=0
	pixels=0
	resize(g)

func resize(g):
	pixels=maxi(1,DisplayServer.window_get_size().y)
	var resolution=minf(1.,900./float(pixels))
	g.get_viewport().scaling_3d_scale=clampf(resolution*SCALES[step],.25,1.)
	g.art.quality(0 if step>=4 else 1)
	samples=0
	late=0
	seconds=0.
	wait=.48

func sample(g,dt):
	if DisplayServer.window_get_size().y!=pixels:
		resize(g)
		return
	wait=maxf(0.,wait-dt)
	if wait>0. or dt<=0. or dt>.12:return
	seconds+=dt
	samples+=1
	if dt>.0193:late+=1
	if seconds<.82:return
	var mean=seconds/samples
	var previous=step
	if mean>.0188 or late*5>samples:
		step=mini(step+1,SCALES.size()-1)
		clean=0
	elif mean<.0173 and late*25<samples:
		clean+=1
		if clean>=9:
			step=maxi(step-1,0)
			clean=0
	else:clean=0
	samples=0
	seconds=0.
	late=0
	if previous!=step:resize(g)
