extends RefCounted

# A single replace-on-success file. The payload is identical to the browser
# campaign's journal, with a separate integrity check and storage location.
const PATH="user://journey.dat"
var journey=null
var error=""
var options=ConfigFile.new()
var prefs={"master":74,"radio":92,"sensitivity":50,"captions":true,"fullscreen":false,"quality":3,"motion":true,"arrivals":true,"invert":false}

func _init():
	if options.load("user://settings.cfg")==OK:
		for key in prefs:
			var value=options.get_value("line",key,prefs[key])
			if typeof(value)==typeof(prefs[key]):
				prefs[key]=value if value is bool else clampi(value,0,3 if key=="quality" else 100)

func configure():
	for key in prefs:options.set_value("line",key,prefs[key])
	if options.save("user://settings.cfg")!=OK:error="Cannot save settings"

func read_save(game):
	journey=null
	if not FileAccess.file_exists(PATH):return
	var file=FileAccess.open(PATH,FileAccess.READ)
	if not file:
		error="Cannot open saved journey"
		return
	var digest=file.get_line()
	var raw=file.get_line()
	if file.get_position()==file.get_length() and raw.sha256_text()==digest:
		var data=JSON.parse_string(raw)
		if game.valid_journal(data):
			journey=data
			return
	invalidSave()

func invalidSave():
	error="Unreadable journey. Start over to replace it."
	journey=null

func record(raw):
	var file=FileAccess.open(PATH+".tmp",FileAccess.WRITE)
	if file:
		file.store_line(raw.sha256_text())
		file.store_string(raw)
		file.flush()
		var status=file.get_error()
		file.close()
		if status==OK and DirAccess.rename_absolute(PATH+".tmp",PATH)==OK:
			error=""
			journey=JSON.parse_string(raw)
			return
	error="Save failed. Check available disk space."

func finishRun():
	journey=null
	if FileAccess.file_exists(PATH) and DirAccess.remove_absolute(PATH)!=OK:error="Cannot clear completed journey"
