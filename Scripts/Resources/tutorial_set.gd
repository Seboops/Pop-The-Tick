extends Resource
class_name TutorialSet

enum TUTORIAL_IDS {LEMON_JUICE,GRAPEFRUITS,CHALLENGE,EARNING_LEMONS,SPECIAL_WEAPONS}
@export var tutorials : Dictionary[TUTORIAL_IDS,TutorialData]
