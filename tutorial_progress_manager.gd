extends Node

var tutorials_seen : Dictionary[TutorialSet.TUTORIAL_IDS,bool]:
	set(value):
		print("setting tutorials: "+str(value))
		
		var tutorials_seen_file = ConfigFile.new()
		tutorials_seen_file.load(tutorials_seen_path)
		
		
		tutorials_seen_file.set_value("main","tutorials_seen",value)
		tutorials_seen_file.save(tutorials_seen_path)
	get():
		var blank : Dictionary[TutorialSet.TUTORIAL_IDS,bool]
		
		var tutorials_seen_file = ConfigFile.new()
		tutorials_seen_file.load(tutorials_seen_path)
		
		
		var tutorials_seen_temp = tutorials_seen_file.get_value("main","tutorials_seen",blank)
		print("retrieved tutorials: "+str(tutorials_seen_temp))
		if tutorials_seen_temp is Dictionary[TutorialSet.TUTORIAL_IDS,bool]:
			return tutorials_seen_temp
		else:
			return blank
	

var tutorials_seen_path : String = "user://seen_tutorials.ini"
