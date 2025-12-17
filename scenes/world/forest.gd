extends Node2D

@export var size:Vector2i = Vector2i(70,70)
@export var random_type:RandomType=RandomType.Perlin
@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var trees: TileMapLayer = $Trees
@onready var bridges: TileMapLayer = $Bridges
var ground_tiles={
	"ground":Vector2i(1,1)
}
enum RandomType{Random, Perlin}
var tree_tiles={
	"small_stree":Vector2i(0,0),
	"big_stree":Vector2i(1,0),
	"apple_stree":Vector2i(2,0),
}
var map:Array[Array]
var label_map:Array[Array]
var labels:Array[int]
func _ready() -> void:
	GameWorld.egg_found=true
	for x in range(-1, size.x+2,1):
		water.set_cell(Vector2i(x,1), 0, Vector2i(x%4,0))
		water.set_cell(Vector2i(x,size.y), 0, Vector2i(x%4,0))
	for y in range(-1, size.y+2,1):
		water.set_cell(Vector2i(0,y), 0, Vector2i(y%4,0))
		water.set_cell(Vector2i(size.x,y), 0, Vector2i(y%4,0))
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x]=0
	match random_type:
		RandomType.Random:
			_random()
		RandomType.Perlin:
			_perlin()
	label_all()
	delete_small()
	while labels.size()>1:
		build_bridge(labels[0], labels[1])
		label_all()
	for y in size.y:
		for x in size.x:
			if map[y][x]==1:
				ground.set_cell(Vector2i(x,y), 0, ground_tiles["ground"])
			elif map[y][x]==-1:
				bridges.set_cell(Vector2i(x,y), 2, Vector2i(0,1))
			else:
				water.set_cell(Vector2i(x,y), 0, Vector2i(x%4,0))

func _random():
	for x in range(1, size.x,1):
		for y in range(2, size.y,1):
			if randf()<0.8:
				map[y][x]=1
			else:
				map[y][x]=0

func _perlin():
	var noise = FastNoiseLite.new()
	noise.frequency=0.05
	noise.fractal_type=FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves=3
	noise.fractal_lacunarity=2
	noise.fractal_gain=1
	noise.noise_type=FastNoiseLite.TYPE_PERLIN
	noise.seed=30
	for x in size.x:
		for y in size.y:
			#var tile:Vector2i = Vector2i(-1,-1)
			#var tile_pos=Vector2i(x,y)
			var val = noise.get_noise_2d(x,y)
			if val >0:
				#tile = ground_tiles["ground"]
				map[y][x]=1
			else:
				map[y][x]=0

func _place_character(character:CharacterBody2D):
	while true:
		var x_rand = randi_range(0,size.x)
		var y_rand = randi_range(0,size.y)
		var tile = ground.get_cell_atlas_coords(Vector2i(x_rand,y_rand))
		if tile != Vector2i(-1,-1):
			character.global_position=ground.map_to_local(Vector2i(x_rand,y_rand))
			break

func is_edge(point):
	if point.x>0:
		if label_map[point.x-1][point.y]:
			return true
	if point.x<size.x-2:
		if label_map[point.x+1][point.y]:
			return true
	if point.y>0:
		if label_map[point.x][point.y-1]:
			return true
	if point.x<size.y-2:
		if label_map[point.x][point.y+1]:
			return true
	return false

func get_labels():
	labels=[]
	for x in range(0,size.x-1):
		for y in range(0,size.y-1):
			if label_map[y][x] not in labels and label_map[y][x]>0:
				labels.append(label_map[y][x])

func get_points(label):
	var points=[]
	for x in range(0,size.x-1):
		for y in range(0,size.y-1):
			var pos=Vector2i(x,y)
			if label_map[y][x]==label:
				points.append(pos)
	return points
	
func build_bridge(label1,label2):
	print(labels)
	var points1=get_points(label1)
	var points2=get_points(label2)
	var min_dist=10000000000
	var min_p1=null
	var min_p2=null
	for p1 in points1:
		for p2 in points2:
			var dist=p1.distance_to(p2)
			if dist<min_dist:
				min_dist=dist
				min_p1=p1
				min_p2=p2
	var bridge=Geometry2D.bresenham_line(min_p1,min_p2)
	var prev_point=bridge[0]
	for p in bridge:
		map[p.y][p.x]=-1
		if prev_point.x!=p.x and prev_point.y!=p.y:
			map[prev_point.y][p.x]=-1
		prev_point=p
		
		

func label(x,y,index):
	if label_map[y][x]==1 or label_map[y][x]==-1:
		label_map[y][x]=index
		if x<size.x-1:
			label(x+1,y,index)
		if x>0:
			label(x-1,y,index)
		if y<size.y-1:
			label(x,y+1,index)
		if y>0:
			label(x,y-1,index)
	return
	
func label_all():
	label_map=map.duplicate(true)
	var index=1
	var found=false
	while true:
		index+=1
		found=false
		for find_x in label_map.size():
			for find_y in label_map[find_x].size():
				if label_map[find_y][find_x]==1:
					label(find_x, find_y, index)
					found=true
					break
			if found:
				break
		if !found:
			get_labels()
			return
		
func delete_small():
	var count=0
	var new_labels:Array[int]=[]
	for label in labels:
		count=0
		for x in label_map.size():
			for y in label_map[0].size():
				if label_map[y][x]==label:
					count+=1
		if count<200:
			for x in range(0,label_map.size()):
				for y in range(0,label_map[0].size()):
					if label_map[y][x]==label:
						map[y][x]=0
						label_map[y][x]=0
		else:
			new_labels.append(label)
	labels=new_labels.duplicate()
		
		
