class_name Cell extends Sprite2D

var _sim: Simulator = null
var _x:int
var _y:int
var _state:bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

func on_tick(board:Array[bool]):
	#print("Update Cell [ %d, %d] = %s" % [_x,_y,_state])
	set_state(_sim.get_cell(_x,_y))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func set_state(value:bool):
	_state = value
	if(_state):
		modulate = Color.WHEAT
	else:
		modulate = Color.BLACK

func set_cell(sim:Simulator,x:int,y:int,state:bool = false):
	_sim = sim
	_x = x
	_y = y
	set_state(_sim.get_cell(_x,_y))
	scale = Vector2(_sim.cell_size/100.0,_sim.cell_size/100.0)
	_sim.tick.connect(on_tick)
