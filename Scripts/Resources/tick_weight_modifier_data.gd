extends Resource
class_name TickWeightModifierData
enum TICK_NAMES{NORMAL,TELEPORT,ARMORED,GIANT,SPLITTER}
@export_enum("Normal","Teleport","Armored","Giant","Splitter") var tick_id_to_modify : int
@export var weight : float
@export var setToInsteadOfModify : bool = true
