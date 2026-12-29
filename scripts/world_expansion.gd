extends Node2D
## Independent terrain chunks around the original courtyard/town/forest.
## Original cells and coordinates remain untouched; this scene owns new ground,
## boundaries, scenery, physical obstacles and visual-only wind/water cycles.
const BOUNDS:=Rect2(-512,-288,1664,992)
const ART:="res://assets/v11_world/"
const OLD:="res://assets/world/"
const FOREST:="res://assets/v04_world/"
const VILLAGE:="res://assets/v03_world/"
const DECOR:="res://assets/decor/"
const TILE:=32
const MIN_CELL:=Vector2i(-16,-9)
const MAX_CELL:=Vector2i(36,22)
const DISCOVERIES:={
	"home":{"id":"home_blossom","pos":Vector2(-176,432),"label":"E  探访桃花溪畔"},
	"village":{"id":"village_market","pos":Vector2(808,414),"label":"E  探访旧集水井"},
	"forest":{"id":"forest_falls","pos":Vector2(-176,-64),"label":"E  探访飞泉遗迹"}
}
var world:Node2D
var map_id:String
var tiles:TileMapLayer
var obstacles:Array[Rect2]=[]
var wind_sprites:Array[Sprite2D]=[]
var water_cells:Array[Vector2i]=[]
var waterfall_sprite:Sprite2D
var waterfall_frames:Array[Texture2D]=[]
var _textures:Dictionary={}
var _clock:=0.0
var _water_frame:=-1
var _paths:Array=[]
# Cache immutable authored extension atlases per process. Each instance still
# gets a private TileSetAtlasSource so winter/season swaps never mutate another
# world (including the title preview).
static var _atlas_cache:Dictionary={}
static var _used_cache:Dictionary={}
static var _water_cache:Dictionary={}

func configure(owner_world:Node2D,id:String)->void:
	world=owner_world
	map_id=id
	name="ExplorationExpansion"
	_setup_paths()
	_build_tiles()
	_build_boundaries()
	_build_landscape()

func _texture(file:String,dir:String=ART)->Texture2D:
	var p:=dir+file+".png"
	if _textures.has(p):return _textures[p]
	if ResourceLoader.exists(p):
		var t:=load(p) as Texture2D
		_textures[p]=t
		return t
	return null

func _image(file:String,dir:String)->Image:
	var t:=_texture(file,dir)
	if t==null:return null
	var image:=t.get_image().duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	return image

func _setup_paths()->void:
	match map_id:
		"home":
			_paths=[
				[Vector2(-176,432),Vector2(80,420),27.0],[Vector2(80,420),Vector2(80,320),22.0],
				[Vector2(-176,432),Vector2(-196,180),21.0],[Vector2(-196,180),Vector2(20,205),19.0],
				[Vector2(80,420),Vector2(410,469),24.0],[Vector2(410,469),Vector2(770,469),25.0],
				[Vector2(770,469),Vector2(800,170),23.0],[Vector2(800,170),Vector2(610,130),20.0],
				[Vector2(800,170),Vector2(800,-80),18.0],[Vector2(-196,180),Vector2(-140,-82),19.0],
				[Vector2(-140,-82),Vector2(320,-85),21.0],[Vector2(320,-85),Vector2(320,10),18.0]
			]
		"village":
			_paths=[
				[Vector2(80,340),Vector2(80,432),24.0],[Vector2(80,432),Vector2(808,414),30.0],
				[Vector2(808,414),Vector2(822,239),23.0],[Vector2(822,239),Vector2(620,237),29.0],
				[Vector2(80,432),Vector2(-178,420),25.0],[Vector2(-178,420),Vector2(-184,208),21.0],
				[Vector2(-184,208),Vector2(25,215),23.0],[Vector2(-184,208),Vector2(-148,-84),22.0],
				[Vector2(-148,-84),Vector2(610,-85),20.0],[Vector2(610,-85),Vector2(610,0),20.0]
			]
		"forest":
			_paths=[
				[Vector2(80,340),Vector2(80,441),23.0],[Vector2(80,441),Vector2(-170,413),21.0],
				[Vector2(-170,413),Vector2(-176,-64),24.0],[Vector2(-176,-64),Vector2(208,-84),21.0],
				[Vector2(208,-84),Vector2(208,6),20.0],[Vector2(-176,225),Vector2(30,225),22.0],
				[Vector2(80,441),Vector2(455,469),23.0],[Vector2(455,469),Vector2(805,469),24.0],
				[Vector2(805,469),Vector2(819,160),22.0],[Vector2(819,160),Vector2(820,-84),23.0],
				[Vector2(820,-84),Vector2(208,-84),22.0]
			]

func _distance(p:Vector2)->float:
	var d:=1000.0
	for line in _paths:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,line[0],line[1]))-float(line[2]))
	return d

func _is_water(cell:Vector2i)->bool:
	if map_id=="home":return (cell.x>=15 and cell.x<=17) or (cell.x>=-9 and cell.x<=-8 and cell.y>=12 and cell.y<=14)
	if map_id=="village":return cell.x>=24 and cell.x<=28 and cell.y>=-5 and cell.y<=-2
	if map_id=="forest":
		return (cell.x>=17 and cell.x<=21) if cell.y<0 else (cell.x>=18 and cell.x<=21) if cell.y>=12 else (cell.x>=20 and cell.x<=21)
	return false

func _build_tiles()->void:
	if _atlas_cache.has(map_id):
		var cached_used:Array[Vector2i]=_used_cache[map_id]
		water_cells.assign(_water_cache[map_id])
		_install_tiles(_atlas_cache[map_id],cached_used)
		return
	var ground:Array[Image]=[]
	var paths:Array[Image]=[]
	var water:Array[Image]=[]
	for n in 4:
		var g_file:="grass_%d"%n
		var g_dir:=OLD
		if map_id=="forest":
			g_file="forest_ground"+("_%d"%n if n>0 and n<3 else "")
			g_dir=FOREST
		var im:=_image(g_file,g_dir)
		if im!=null:ground.append(im)
		var p_file:="ground_stone"+("_%d"%n if n>0 and n<3 else "") if map_id=="village" else "path_%d"%n
		var p_dir:=VILLAGE if map_id=="village" else OLD
		if map_id=="forest":
			p_file="forest_path"+("_%d"%n if n>0 and n<3 else "")
			p_dir=FOREST
		im=_image(p_file,p_dir)
		if im!=null:paths.append(im)
		im=_image("forest_water"+("_%d"%n if n>0 else ""),FOREST) if map_id=="forest" else _image("water_%d"%n,OLD)
		if im==null:im=_image("water_%d"%n,OLD)
		if im!=null:water.append(im)
	var atlas:=Image.create(1664,1024,false,Image.FORMAT_RGBA8)
	# Unique chunk tiles are assembled only at boundaries; uniform interiors use
	# original 32 px materials and deterministic variants.
	var used:Array[Vector2i]=[]
	for y in range(MIN_CELL.y,MAX_CELL.y):
		for x in range(MIN_CELL.x,MAX_CELL.x):
			if x>=0 and x<20 and y>=0 and y<12:continue
			var cell:=Vector2i(x,y)
			var coord:=cell-MIN_CELL
			var k:=posmod(x*17+y*11+x*y*3,4)
			var image:Image
			if _is_water(cell):
				image=water[k%water.size()]
				water_cells.append(cell)
			else:
				var center:=Vector2(cell*TILE)+Vector2(16,16)
				var d:=_distance(center)
				if d>25:image=ground[k%ground.size()]
				elif d< -25:image=paths[k%paths.size()]
				else:
					image=ground[k%ground.size()].duplicate() as Image
					var paving:=paths[k%paths.size()]
					for py in TILE:
						for px in TILE:
							var p:=Vector2(cell*TILE+Vector2i(px,py))
							if _distance(p)+2.5*sin(p.x*.23)+1.9*cos(p.y*.21)<0:image.set_pixel(px,py,paving.get_pixel(px,py))
			atlas.blit_rect(image,Rect2i(0,0,TILE,TILE),coord*TILE)
			used.append(cell)
	# Four actual water frames in the unused image row, without touching land.
	for n in 4:
		atlas.blit_rect(water[n%water.size()],Rect2i(0,0,TILE,TILE),Vector2i(n,31)*TILE)
	var texture:=ImageTexture.create_from_image(atlas)
	_atlas_cache[map_id]=texture
	_used_cache[map_id]=used.duplicate()
	_water_cache[map_id]=water_cells.duplicate()
	_install_tiles(texture,used)

func _install_tiles(texture:Texture2D,used:Array[Vector2i])->void:
	var source:=TileSetAtlasSource.new()
	source.texture=texture
	source.texture_region_size=Vector2i(TILE,TILE)
	for cell in used:source.create_tile(cell-MIN_CELL)
	for n in 4:source.create_tile(Vector2i(n,31))
	var set:=TileSet.new()
	set.tile_size=Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="ExplorationGround"
	tiles.tile_set=set
	add_child(tiles)
	for cell in used:tiles.set_cell(cell,0,cell-MIN_CELL)

func _block(rect:Rect2,validate:bool=true)->void:
	var b:=StaticBody2D.new()
	b.position=rect.get_center()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	var collision:=CollisionShape2D.new()
	collision.shape=shape
	b.add_child(collision)
	add_child(b)
	if validate:obstacles.append(rect)

func _sprite(file:String,pos:Vector2,dir:String=ART,factor:float=1.0,under:bool=false)->Sprite2D:
	var t:=_texture(file,dir)
	if t==null:return null
	var s:=Sprite2D.new()
	s.texture=t
	s.centered=false
	s.offset=Vector2(-t.get_width()/2.0,-t.get_height())
	s.position=pos
	s.scale=Vector2.ONE*factor
	if under:add_child(s)
	else:world.sorted.add_child(s)
	return s

func _build_boundaries()->void:
	_block(Rect2(-526,-288,14,992),false)
	_block(Rect2(1152,-288,14,992),false)
	_block(Rect2(-512,-302,1664,14),false)
	_block(Rect2(-512,704,1664,14),false)
	match map_id:
		"home":
			_block(Rect2(-288,384,64,96))
			_block(Rect2(480,-288,96,288))
			_block(Rect2(480,382,96,66))
			_block(Rect2(480,490,96,214))
			_bridge(Vector2(528,500),1.05)
		"forest":
			_block(Rect2(544,-288,160,178))
			_block(Rect2(544,-66,160,66))
			_block(Rect2(640,0,64,384))
			_block(Rect2(576,384,128,64))
			_block(Rect2(576,490,128,214))
			_bridge(Vector2(624,-56),1.50)
			_bridge(Vector2(640,500),1.25)
		"village":
			_block(Rect2(768,-160,160,128))

func _bridge(pos:Vector2,width_scale:float)->void:
	var bridge:=_sprite("bridge",pos,OLD,1.0,true)
	if bridge!=null:bridge.scale.x=width_scale
	var width:=128.0*width_scale
	_block(Rect2(pos.x-width*.5,pos.y-52,width,5))
	_block(Rect2(pos.x-width*.5,pos.y-12,width,5))

func _tree(file:String,p:Vector2,dir:String,factor:float=.85)->void:
	var s:=_sprite(file,p,dir,factor)
	if s!=null:wind_sprites.append(s)
	_block(Rect2(p-Vector2(9,12),Vector2(18,11)))

func _build_landscape()->void:
	# Deterministic hand-composed grove, meadow and northern/southern lanes.
	# Objects never spawn inside legacy cells or a traversal lane.
	var tree_file:="forest_pine" if map_id=="forest" else "peach_tree"
	var tree_dir:=FOREST if map_id=="forest" else OLD
	for y in range(-241,694,82):
		for x in range(-472,1145,89):
			var p:=Vector2(x+posmod(x*13+y*7,29)-14,y+posmod(x*7+y*11,23)-11)
			if Rect2(0,0,640,384).grow(20).has_point(p):continue
			if _is_water(Vector2i(floori(p.x/32),floori(p.y/32))) or _distance(p)<34:continue
			if p.distance_to(DISCOVERIES[map_id].pos)<85:continue
			var k:=posmod(x+y*3,5)
			if k==0:
				_sprite("meadow_rocks",p,ART,.7)
				_block(Rect2(p-Vector2(10,10),Vector2(20,9)))
			elif k<=2 and (map_id!="forest" or k==1):
				_tree("forest_bamboo" if map_id=="forest" else "bamboo",p,FOREST if map_id=="forest" else OLD,.67)
			else:_tree(tree_file,p,tree_dir,.72+float(k)*.035)
	for y in range(-272,690,39):
		for x in range(-496,1140,44):
			var p:=Vector2(x+posmod(x*17+y*13,19),y+posmod(x*7+y,21))
			if Rect2(0,0,640,384).grow(8).has_point(p):continue
			if _is_water(Vector2i(floori(p.x/32),floori(p.y/32))) or _distance(p)<13:continue
			if p.distance_to(DISCOVERIES[map_id].pos)<45:continue
			var plant:=posmod(x*7+y*13,9)
			if map_id=="forest":
				if plant==0:_sprite("yellow_flowers",p,DECOR,.48)
				elif plant<4:_sprite("shrine_fern",p,"res://assets/v09_world/",.64)
				else:_sprite("forest_shrub",p,FOREST,.57)
			elif map_id=="village":
				if plant<2:_sprite("flowers",p,OLD,.67)
				elif plant<4:_sprite("yellow_flowers",p,DECOR,.55)
				else:_sprite("shrub",p,DECOR,.54)
			else:
				if plant<3:_sprite("yellow_flowers",p,DECOR,.55)
				elif plant<6:_sprite("flowers",p,OLD,.65)
				else:_sprite("shrub",p,DECOR,.58)
	var p:Vector2=DISCOVERIES[map_id].pos
	match map_id:
		"home":
			_sprite("rustic_viewpoint",p-Vector2(0,16),ART)
			_block(Rect2(p-Vector2(32,44),Vector2(64,24)))
			_tree("peach_tree",p+Vector2(-58,-25),OLD,1.0)
			_tree("peach_tree",p+Vector2(55,-30),OLD,1.0)
		"village":
			_sprite("market_canopy",p+Vector2(60,-20),ART)
			_sprite("well",p-Vector2(0,18),OLD,.84)
			_block(Rect2(p-Vector2(25,43),Vector2(50,22)))
			_block(Rect2(p+Vector2(20,-48),Vector2(80,25)))
			_sprite("village_goods",p+Vector2(-60,-7),VILLAGE,.85)
			_sprite("village_goods",p+Vector2(61,-5),VILLAGE,.85)
			# Small rear market house and assorted authentic furnishings.
			_sprite("village_house",p+Vector2(136,-131),VILLAGE,.92)
			_block(Rect2(p+Vector2(91,-173),Vector2(90,41)))
			_sprite("village_notice",Vector2(741,382),VILLAGE,1.0)
			# Distinct commodity props are decorative market stock illustrations,
			# not a second inventory. Transactions remain exclusively Game-owned.
			_sprite("market_rice_sack",p+Vector2(105,-22),"res://assets/v12_world/",.85)
			_sprite("market_basket",p+Vector2(90,3),"res://assets/v12_world/",.90)
			_sprite("market_tea_crate",p+Vector2(137,-16),"res://assets/v12_world/",.80)
			_sprite("market_tea_drying",p+Vector2(148,-42),"res://assets/v12_world/",.75)
			_sprite("market_grain_mill",p+Vector2(-115,-24),"res://assets/v12_world/",.76)
			_sprite("market_pickle_crate",p+Vector2(104,-58),"res://assets/v12_world/",.75)
			_sprite("market_bamboo_sign",p+Vector2(-93,-59),"res://assets/v12_world/",.75)
			_sprite("barrel",p+Vector2(118,-85),OLD,.86)
			_sprite("crate",p+Vector2(147,-70),OLD,.85)
			_sprite("crate",p+Vector2(174,-70),OLD,.72)
			_sprite("build_bench_h",p+Vector2(-94,-18),"res://assets/v05_world/",1.0)
			for q in [Vector2(-120,-53),Vector2(123,-28),Vector2(169,-30)]:
				_sprite("clay_pot",p+q,DECOR,.74)
		"forest":
			_sprite("mossy_ruin",p-Vector2(0,22),ART)
			_block(Rect2(p-Vector2(39,55),Vector2(78,29)))
			waterfall_sprite=_sprite("waterfall_0",p+Vector2(-85,-14),ART)
			for n in 4:
				var tex:=_texture("waterfall_%d"%n,ART)
				if tex!=null:waterfall_frames.append(tex)
			_block(Rect2(p+Vector2(-123,-50),Vector2(78,40)))
			_tree("forest_pine",p+Vector2(68,-28),FOREST,.92)
			for q in [Vector2(-124,9),Vector2(-93,13),Vector2(49,-4),Vector2(102,-13)]:
				_sprite("shrine_fern",p+q,"res://assets/v09_world/",.78)
			_sprite("forest_rock",p+Vector2(-136,-3),FOREST,.62)
			_sprite("forest_rock",p+Vector2(105,-5),FOREST,.70)
	# Water reeds and bank props safely outside water and bridge crossings.
	if map_id in ["home","forest"]:
		var edge:=480.0 if map_id=="home" else 576.0
		for yy:float in [-151.0,-13.0,396.0,539.0]:
			var reed:=_sprite("reed_water",Vector2(edge-10,yy),ART,.80)
			if reed!=null:wind_sprites.append(reed)
			_sprite("rock",Vector2(edge+100 if map_id=="home" else edge+135,yy),OLD,.65)

	# Authored shore sprites soften tile-aligned waterways and keep collisions
	# identical to the underlying actual water cells.
	if map_id=="home":
		for yy:int in range(-288,704,32):
			if yy>=0 and yy<384 or yy>=416 and yy<512:continue
			_sprite("bank_left",Vector2(464,yy+32),OLD,1.0,true)
			_sprite("bank_right",Vector2(592,yy+32),OLD,1.0,true)
		for yy:int in range(384,480,32):
			_sprite("bank_left",Vector2(-304,yy+32),OLD,1.0,true)
			_sprite("bank_right",Vector2(-208,yy+32),OLD,1.0,true)
		for pp in [Vector2(-280,386),Vector2(-249,385),Vector2(-278,482),Vector2(-229,480)]:
			_sprite("meadow_rocks",pp,ART,.54)
		_sprite("reed_water",Vector2(-286,446),ART,.75)
		_sprite("shrine_lotus",Vector2(-251,450),"res://assets/v09_world/",.75,true)
	elif map_id=="village":
		for yy:int in range(-160,-32,32):
			_sprite("bank_left",Vector2(752,yy+32),OLD,1.0,true)
			_sprite("bank_right",Vector2(944,yy+32),OLD,1.0,true)
		for pp in [Vector2(788,-155),Vector2(920,-152),Vector2(795,-31),Vector2(903,-31)]:
			_sprite("reed_water",pp,ART,.80)
	elif map_id=="forest":
		for yy:int in range(-288,704,32):
			if yy>=-128 and yy<-32 or yy>=416 and yy<512:continue
			if yy<0:_sprite("forest_bank_left",Vector2(528,yy+32),FOREST,1.0,true)
			elif yy>=384:_sprite("forest_bank_left",Vector2(560,yy+32),FOREST,1.0,true)
			_sprite("forest_bank_right",Vector2(720,yy+32),FOREST,1.0,true)

func valid_position(pos:Vector2)->bool:
	if not BOUNDS.grow(-8).has_point(pos):return false
	for rect in obstacles:
		if rect.has_point(pos):return false
	return true

func camera_limits(camera:Camera2D)->void:
	camera.limit_left=int(BOUNDS.position.x)
	camera.limit_top=int(BOUNDS.position.y)
	camera.limit_right=int(BOUNDS.end.x)
	camera.limit_bottom=int(BOUNDS.end.y)
	camera.position_smoothing_enabled=false

func update_camera(player:CharacterBody2D,camera:Camera2D)->void:
	camera.position=player.position.round()-player.position

func hint_position(player:CharacterBody2D,hint:Label)->Vector2:
	var inv:=world.get_global_transform_with_canvas().affine_inverse()
	var lo:Vector2=inv*Vector2(5,55)
	var hi:Vector2=inv*Vector2(635,310)
	return Vector2(clampf(player.position.x-hint.size.x*.5,lo.x,hi.x-hint.size.x),clampf(player.position.y+8,lo.y,hi.y))

func _process(delta:float)->void:
	if not Game.active_game or Game.current_map!=map_id or Game.world_frozen:return
	_clock+=delta
	# RenderServer already culls off-camera drawing. Avoid CPU-side updates on
	# distant decorative wind/water too; generous margins prevent visible pops.
	var center:Vector2=world.camera.get_screen_center_position() if is_instance_valid(world.camera) else world.player.position
	var animated_area:=Rect2(center-Vector2(448,308),Vector2(896,616))
	var frame:=int(_clock*2.5)%4
	if frame!=_water_frame:
		_water_frame=frame
		for cell in water_cells:
			if animated_area.has_point(Vector2(cell*TILE)+Vector2(16,16)):
				tiles.set_cell(cell,0,Vector2i(posmod(frame+cell.x+cell.y,4),31))
		if waterfall_sprite!=null and waterfall_frames.size()==4 and animated_area.has_point(waterfall_sprite.position):
			waterfall_sprite.texture=waterfall_frames[frame]
	for n in wind_sprites.size():
		var s:=wind_sprites[n]
		if is_instance_valid(s) and animated_area.has_point(s.position):s.rotation=sin(_clock*1.2+n*1.7)*.016
