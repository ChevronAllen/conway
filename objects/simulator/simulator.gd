class_name Simulator
extends Node2D

const UNDER_POP_LIMIT = 2
const OVER_POP_LIMIT = 3
const BIRTH_POP_LIMIT = 3

signal tick(board:Array[bool])

@onready var cell_type:PackedScene = preload("res://objects/cell/cell.tscn")
var _counter:float = 0
var board:Array[bool] = []
var cells:Array[Cell] = []

@export_category("Simulation Settings")
var size:Vector2i = Vector2i.ONE
@export var cell_size:int = 50
@export var sim_speed:float = 1

@export_category("Seed")
@export_range(0.0, 1.0, 0.1)
var seed_threshold: float = 0.5
@export var seed_image:Texture2D

func _init():
	pass

# Called when the node enters the scene tree for the first time.
func _ready():
	process_seed_image(seed_image) 
	create_cells()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	_counter += delta
	if _counter > sim_speed:
		on_tick()

func on_tick():
	conway()
	_counter = fmod(_counter, sim_speed)
	tick.emit(board)
	print("tick")

func conway():
	var next:Array[bool] = []
	next.resize(size.x * size.y)
	next.fill(false)
	for i in range(size.x * size.y):
		var x:int = floor(i / size.x)
		var y:int = i % size.x
		var count:int = count_neighbours(x,y)
		var state:bool = get_cell(x,y)
		
		if (state && count < UNDER_POP_LIMIT):
			state = false
		elif (state && count > OVER_POP_LIMIT):
			state = false
		elif (!state && count == BIRTH_POP_LIMIT):
			state = true
		next[i] = state
	board = next

# GPT's this function cus it was just api navigation 
func get_pixel_alpha(texture: Texture2D, coords: Vector2i) -> float:
	if texture == null:
		push_error("Texture is null.")
		return 0.0
	# Get the image from the texture
	var image: Image = texture.get_image()
	# Make sure the image is ready for reading
	if image == null:
		push_error("Failed to get image from texture.")
		return 0.0

	# Check bounds
	if coords.x < 0 or coords.y < 0 or coords.x >= image.get_width() or coords.y >= image.get_height():
		push_error("Coordinates out of bounds.")
		image.unlock()
		return 0.0
	# Get the color at the specified coordinates
	var color: Color = image.get_pixel(coords.x, coords.y)

	# Return the alpha channel (0.0 - 1.0)
	return color.a

func process_seed_image(seed:Texture2D):
	var width:int = seed.get_width()
	var height:int = seed.get_height()
	get_window().size = seed.get_size() * cell_size
	
	size = Vector2(width,height)
	board.clear()
	board.resize(width*height)
	board.fill(false)
	for i in width * height:
		var x:int = i / width
		var y:int = i % width	
		board[i] = get_pixel_alpha(seed, Vector2i(x,y)) >= seed_threshold
		

func create_cell(pos:Vector2):
	var cell = cell_type.instantiate()
	add_child(cell)
	cell.position = position + (pos * cell_size)
	cell.name = "Cell[ %d, %d]" % [pos.x, pos.y]
	cell.set_cell(self,int(pos.x),int(pos.y))
	return cell

func create_cells():
	for i in range(board.size()):
		var x = i / size.x
		var y = i % size.x
		cells.push_back( create_cell(Vector2(x,y)) )
	
func count_neighbours(x:int,y:int) -> int:
	var count:int = 0
	for x_offset in range(-1, 2):
		for y_offset in range(-1, 2):
			if (x_offset==0 && y_offset==0):
				continue
			if(get_cell(x + x_offset,y + y_offset)):
				count += 1
	return count
	
func _in_range(num:int) -> bool:
	return  num >= 0 && num < (size.x * size.y)
	
func get_cell(x:int,y:int):
	if ( x >= size.x || y >= size.y ):
		return false
	return board[ (x * size.x) + y]
