extends TextureRect
class_name TableTop
@onready var shaderMat : ShaderMaterial = material
var imageForTable : Image
var timeCount : float
var draw_thread : Thread
var stamp_mutex : Mutex

var stamp_tasks : Array[TableTopStampData]
var exit_thread = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draw_thread = Thread.new()
	stamp_mutex = Mutex.new()
	if !draw_thread.is_started():
		draw_thread.start(stamping_thread)
	init_image()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#shaderMat.set_shader_parameter("stainOffset",size / 2)
	if Vector2i(ceil(size)) != imageForTable.get_size():
		var originalImage : Image = Image.new()
		originalImage.copy_from(imageForTable)
		imageForTable = Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
		imageForTable.blit_rect(originalImage,Rect2i(Vector2i.ZERO,originalImage.get_size()), (imageForTable.get_size()*0.5) - (originalImage.get_size()*0.5))
		shaderMat.set_shader_parameter("stainTexture",ImageTexture.create_from_image(imageForTable))
	shaderMat.set_shader_parameter("transparent_background",SettingsManager.transparent_background)
	#imageForTable.fill(Color(0,0,0,0))
	#imageForTable.set_pixelv(get_global_mouse_position().clamp(Vector2.ZERO,size - Vector2.ONE),Color.RED)
	#timeCount += delta * PI
	#timeCount = fmod(timeCount,2*PI)
	#var rotatedPicture = rotate_image(stampPicture,timeCount)

func init_image():
	imageForTable = Image.create_empty(ceil(size.x),ceil(size.y),false,Image.FORMAT_RGBA8)
	#imageForTable.fill(Color(randf(),randf(),randf(),0.5))
	#var sourceTextureSize : Vector2i = sourceTileTexture.get_size()
	#for W in range(ceili(ceil(size.x) / sourceTileTexture.get_width())):
		#for H in range(ceili(ceil(size.y) / sourceTileTexture.get_height())):
			#imageForTable.blit_rect(sourceTileTexture,Rect2i(Vector2i.ZERO,sourceTileTexture.get_size()),sourceTextureSize * Vector2i(W,H))
	
	shaderMat.set_shader_parameter.call_deferred("stainTexture",ImageTexture.create_from_image(imageForTable))
func rotate_image(input_image : Image, rotate_amount_radians : float) -> Image:
	var working_rotation_amount_radians : float = fmod(-rotate_amount_radians,2*PI)
	var sqrt_of_eight = sqrt(8)
	var cloneImg = Image.new()
	cloneImg.copy_from(input_image)
	if working_rotation_amount_radians >= PI:
		working_rotation_amount_radians -= PI
		cloneImg.rotate_180()
	if working_rotation_amount_radians >= 0.5*PI:
		working_rotation_amount_radians -= 0.5*PI
		cloneImg.rotate_90(COUNTERCLOCKWISE)
	if working_rotation_amount_radians <= -PI:
		working_rotation_amount_radians += PI
		cloneImg.rotate_180()
	if working_rotation_amount_radians <= -0.5* PI:
		working_rotation_amount_radians += 0.5*PI
		cloneImg.rotate_90(CLOCKWISE)
	cloneImg = horizontalSkew(cloneImg,working_rotation_amount_radians/2)
	cloneImg = verticalSkew(cloneImg,-atan(sin(working_rotation_amount_radians)))
	cloneImg = horizontalSkew(cloneImg,working_rotation_amount_radians/2)
	return cloneImg

func horizontalSkew(image : Image, angle_radians : float) -> Image:
	var shearSlope = tan(angle_radians)
	var totalDistanceWillTravel : float = image.get_height() * abs(shearSlope)
	var cloneImg : Image = Image.create_empty(image.get_height() * abs(shearSlope) + image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8)
	var stripCopy : Image
	for row in cloneImg.get_height():
		stripCopy = image.get_region(Rect2i(Vector2i(0,row),Vector2i(cloneImg.get_width(),1)))
		cloneImg.blit_rect(stripCopy,Rect2i(Vector2i(0,0),Vector2i(stripCopy.get_width(),1)),Vector2i(((row - image.get_height()*0.5) * shearSlope) + totalDistanceWillTravel / 2,row))
	return cloneImg.get_region(cloneImg.get_used_rect())
func verticalSkew(image : Image, angle_radians : float) -> Image:
	var shearSlope = tan(angle_radians)
	var totalDistanceWillTravel : float = image.get_width() * abs(shearSlope)
	var cloneImg : Image = Image.create_empty(image.get_width(),totalDistanceWillTravel + image.get_height(),false,Image.FORMAT_RGBA8)
	var stripCopy : Image
	for column in cloneImg.get_width():
		stripCopy = image.get_region(Rect2i(Vector2i(column,0),Vector2i(1,image.get_height())))
		cloneImg.blit_rect(stripCopy,Rect2i(Vector2i(0,0),Vector2i(1,image.get_height())),Vector2i(column,((column - image.get_width()*0.5)  * shearSlope) + totalDistanceWillTravel))
	return cloneImg.get_region(cloneImg.get_used_rect())

func stampImage(inputImage : Image, inputGlobalPosition : Vector2, inputRotation : float, inputScale : Vector2):
	stamp_mutex.lock()
	stamp_tasks.append(TableTopStampData.new(inputImage,inputGlobalPosition,inputRotation,inputScale,true))
	stamp_mutex.unlock()
	#_actually_stamp_image(inputImage,inputGlobalPosition,inputRotation,inputScale)
func _actually_stamp_image(inputImage : Image, inputGlobalPosition : Vector2, inputRotation : float, inputScale : Vector2):
	var rotatedPicture = rotate_image(inputImage,inputRotation)
	var targetSize : Vector2 = Vector2(rotatedPicture.get_size()) * inputScale
	var inputCanvasPosition = (inputGlobalPosition + size/2) - global_position
	rotatedPicture.resize(targetSize.x,targetSize.y,Image.INTERPOLATE_NEAREST)
	
	imageForTable.blend_rect(rotatedPicture,Rect2i(Vector2.ZERO,rotatedPicture.get_size()),inputCanvasPosition - rotatedPicture.get_size()*0.5)
	shaderMat.set_shader_parameter("stainTexture",ImageTexture.create_from_image(imageForTable))

func stampImageWithoutRotation(inputImage : Image, inputGlobalPosition : Vector2, inputScale : Vector2):
	stamp_mutex.lock()
	stamp_tasks.append(TableTopStampData.new(inputImage,inputGlobalPosition,0,inputScale,false))
	stamp_mutex.unlock()
	#_actually_stamp_image_without_rotation(inputImage,inputGlobalPosition,inputScale)
func _actually_stamp_image_without_rotation(inputImage : Image, inputGlobalPosition : Vector2, inputScale : Vector2):
	var targetSize : Vector2 = Vector2(inputImage.get_size()) * inputScale
	var inputCanvasPosition = (inputGlobalPosition + size/2) - global_position
	var imageCopy = Image.new()
	imageCopy.copy_from(inputImage)
	imageCopy.resize(targetSize.x,targetSize.y,Image.INTERPOLATE_NEAREST)
	
	imageForTable.blend_rect(imageCopy,Rect2i(Vector2.ZERO,inputImage.get_size()),inputCanvasPosition - imageCopy.get_size()*0.5)
	shaderMat.set_shader_parameter("stainTexture",ImageTexture.create_from_image(imageForTable))

func stamping_thread():
	while true:
		stamp_mutex.lock()
		if exit_thread:
			stamp_mutex.unlock()
			return
		if stamp_tasks.size()>0:
			var current_stamp_task : TableTopStampData = stamp_tasks.pop_back()
			if current_stamp_task:
				if current_stamp_task.should_rotate:
					_actually_stamp_image.call_deferred(current_stamp_task.image,current_stamp_task.position,current_stamp_task.rotation,current_stamp_task.scale)
					print("stamping an image")
				else:
					_actually_stamp_image_without_rotation.call_deferred(current_stamp_task.image,current_stamp_task.position,current_stamp_task.scale)
					print("stamping an image without rotation")
		stamp_mutex.unlock()
func _exit_tree() -> void:
	exit_thread = true
	draw_thread.wait_to_finish()
