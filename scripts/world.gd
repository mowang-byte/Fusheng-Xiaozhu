extends Node2D
## A single courtyard, constructed from independent 32 px tiles and foot-anchored scenery.
## Tile positions are deterministic; object colliders use the same world coordinates as art.
signal request_trade
signal request_sleep
signal request_craft(station: String)
signal request_travel(map_id: String)
signal request_npc(npc_id: String)
signal request_progression

const OPENING_GUIDE:=preload("res://scripts/opening_v15.gd")
const OPENING_MARKER:=preload("res://scripts/opening_marker_v15.gd")
const EXPANSION:=preload("res://scripts/world_expansion.gd")
const TILE := 32
const SIZE := Vector2i(20, 12)
const FIELD_ORIGIN := Vector2i(1, 6)
const REACH := 45.0
const WALK_SPEED := 98.0
const START := Vector2(320, 214)
const ART := "res://assets/world/"
const ACTORS := "res://assets/actors/"
const V02_ART := "res://assets/v02_world/"
const V12_ART := "res://assets/v12_world/"
const V03_ART := "res://assets/v03_world/"
const YARD_SIGN_POS := Vector2(305,301)
const VILLAGE_SIGN_POS := Vector2(618,96)
const WELL_POS := Vector2(435,235)
## Stable interaction positions, independent from decorative sprite extents.
## Stone deliberately lives on the east bank, reachable via the existing bridge.
const V02_NODES := {
	"herb": {"pos":Vector2(196,272),"label":"草药","sprite":"herb","kind":"gather"},
	"fiber": {"pos":Vector2(419,119),"label":"竹纤维","sprite":"fiber","kind":"gather"},
	"berry": {"pos":Vector2(252,300),"label":"野莓","sprite":"berry","kind":"gather"},
	"stone": {"pos":Vector2(592,257),"label":"石材","sprite":"stone","kind":"gather"},
	"fishing": {"pos":Vector2(463,264),"label":"钓鱼","sprite":"fishing","kind":"gather"},
	"workbench": {"pos":Vector2(307,160),"label":"工坊制作","sprite":"workbench","kind":"station","station":"craft"},
	"stove": {"pos":Vector2(383,130),"label":"灶台烹饪","sprite":"stove","kind":"station","station":"cook"}
}

var expansion:Node2D
var camera:Camera2D
var tiles: TileMapLayer
var plots: TileMapLayer
var sorted: Node2D
var water_cells: Array[Vector2i] = []
var crop_sprites: Array[Sprite2D] = []
var crop_water_sprites:Array[Sprite2D]=[]
var crop_water_layer:Node2D
var gather_sprites: Dictionary = {}
var player: CharacterBody2D
var player_sprite: AnimatedSprite2D
var cat: Node2D
var cat_sprite: AnimatedSprite2D
var chickens: Array[Node2D] = []
var chicken_sprites: Array[AnimatedSprite2D] = []
var house_sprite:Sprite2D
var repair_decors:Dictionary={}
var reservoir_sprites:Dictionary={}
var stump: Sprite2D
var lamp_glows: Array[Sprite2D] = []
var petals: Array[Sprite2D] = []
var hint: Label
var field_hint:Label
var marker: Line2D
var opening_marker: Node2D
var night: CanvasModulate
var direction := "down"
var cat_follow := 0.0
var anim_time := 0.0
var tool_animation := 0.0
var last_water_frame := -1
var target_id := ""
var field_hover := -1
var frozen_before := false
var _textures: Dictionary = {}
var _tile_map: Dictionary = {}
var _detail_tiles: Dictionary = {}
var _interactables: Array[Dictionary] = []

func _ready() -> void:
	_build_ground()
	_build_sceneries()
	_build_v02_nodes()
	_build_village_sign()
	_build_yard_sign()
	_build_expansion()
	_build_player()
	_build_feedback()
	opening_marker=OPENING_MARKER.new()
	opening_marker.name="OpeningWaymark"
	opening_marker.z_index=7
	opening_marker.hide()
	add_child(opening_marker)
	night = CanvasModulate.new()
	add_child(night)
	Game.field_changed.connect(_refresh_field)
	Game.changed.connect(_refresh_world)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	_refresh_world()
	_on_loaded()

func _texture(name: String, area: String = ART) -> Texture2D:
	var path := area + name + ".png"
	if _textures.has(path):
		return _textures[path]
	if ResourceLoader.exists(path):
		var imported := load(path) as Texture2D
		_textures[path] = imported
		return imported
	# Only used before independent production assets have been imported.
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.38, 0.52, 0.31, 0.0))
	for y in range(7, 26):
		for x in range(5, 27):
			img.set_pixel(x,y,Color("#837653"))
	var fallback := ImageTexture.create_from_image(img)
	_textures[path] = fallback
	return fallback

func _build_ground() -> void:
	# A single atlas source assembled from the separately authored tiles.
	var names: Array[String] = ["grass_0","grass_1","grass_2","grass_3","path_0","path_1","path_2","path_3","water_0","water_1","water_2","water_3","bank_left","bank_right","soil_dry","soil_wet","rough_soil"]
	var atlas := Image.create(TILE * 20, TILE*13, false, Image.FORMAT_RGBA8)
	for i in names.size():
		var image := _texture(names[i]).get_image()
		image.convert(Image.FORMAT_RGBA8)
		if image.get_size() != Vector2i(TILE,TILE):
			image.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
		if names[i].begins_with("bank"):
			# Bank sprites are transparent overlays on grass.
			var under := _texture("grass_0").get_image()
			under.convert(Image.FORMAT_RGBA8)
			atlas.blit_rect(under, Rect2i(0,0,TILE,TILE), Vector2i(i*TILE,0))
			atlas.blend_rect(image,Rect2i(0,0,TILE,TILE),Vector2i(i*TILE,0))
		else:
			atlas.blit_rect(image,Rect2i(0,0,TILE,TILE),Vector2i(i*TILE,0))
		_tile_map[names[i]] = Vector2i(i,0)
	# Organic transition tiles: use the authored grass/path sprites, recombined at a
	# gently irregular dirt/grass boundary, never the reference image.
	for y in SIZE.y:
		for x in SIZE.x:
			if x>=14 and x<=18: continue
			var cell := Vector2i(x,y)
			var mixed := _make_ground_detail(cell)
			var coord := Vector2i(x,y+1)
			atlas.blit_rect(mixed,Rect2i(0,0,32,32),coord*32)
			_detail_tiles[cell]=coord
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(atlas)
	source.texture_region_size = Vector2i(TILE,TILE)
	for i in names.size():
		source.create_tile(Vector2i(i,0))
	for coord: Vector2i in _detail_tiles.values():
		source.create_tile(coord)
	var set := TileSet.new()
	set.tile_size = Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles = TileMapLayer.new()
	tiles.name = "GroundTiles"
	tiles.tile_set = set
	add_child(tiles)
	plots = TileMapLayer.new()
	plots.name = "FarmPlots"
	plots.tile_set = set
	add_child(plots)
	for y in SIZE.y:
		for x in SIZE.x:
			var p := Vector2i(x,y)
			var variation := posmod(x*19+y*7+x*y*3,4)
			var key := "grass_%s" % variation
			if x >= 15 and x <= 17:
				key = "water_%s" % variation
				water_cells.append(p)
			elif x == 14:
				key = "bank_left"
			elif x == 18:
				key = "bank_right"
			elif _path_at(p):
				key = "path_%s" % variation
			tiles.set_cell(p,0,_detail_tiles.get(p,_tile_map[key]))

func _path_at(p: Vector2i) -> bool:
	return _path_distance(Vector2(p*TILE)+Vector2(16,16)) < 0

func _path_distance(p: Vector2) -> float:
	# The courtyard opens around the front steps and follows a Y-shaped bend.
	var lines := [
		[Vector2(122,160),Vector2(202,179),26.0],
		[Vector2(202,179),Vector2(289,214),31.0],
		[Vector2(289,214),Vector2(330,221),31.0],
		[Vector2(330,221),Vector2(314,282),25.0],
		[Vector2(314,282),Vector2(335,372),22.0],
		[Vector2(330,221),Vector2(375,166),23.0],
		[Vector2(375,166),Vector2(480,124),21.0],
		[Vector2(375,166),Vector2(350,89),16.0],
		[Vector2(350,89),Vector2(294,49),15.0],
		[Vector2(294,49),Vector2(262,-20),14.0],
		[Vector2(576,121),Vector2(660,102),20.0],
	]
	var d := 10000.0
	for seg in lines:
		d = minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))-float(seg[2]))
	return d

func _make_ground_detail(cell: Vector2i) -> Image:
	var variant := posmod(cell.x*19+cell.y*7+cell.x*cell.y*3,4)
	var grass := _texture("grass_%s"%variant).get_image().duplicate() as Image
	var dirt := _texture("path_%s"%variant).get_image()
	grass.convert(Image.FORMAT_RGBA8)
	dirt.convert(Image.FORMAT_RGBA8)
	for y in TILE:
		for x in TILE:
			var p := Vector2(cell*TILE+Vector2i(x,y))
			var ragged := 3.0*sin(p.x*.22)+2.5*cos(p.y*.17)+1.5*sin((p.x+p.y)*.5)
			if _path_distance(p)+ragged<0:
				grass.set_pixel(x,y,dirt.get_pixel(x,y))
	return grass

func _sprite(name: String, foot: Vector2, parent: Node2D, resize: Vector2 = Vector2.ONE, area: String = ART) -> Sprite2D:
	var tex := _texture(name,area)
	var s := Sprite2D.new()
	s.texture = tex
	s.position = foot
	s.centered = false
	s.offset = Vector2(-tex.get_width()/2.0, -tex.get_height())
	s.scale = resize
	parent.add_child(s)
	return s

func _block(center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)

func _build_sceneries() -> void:
	sorted = Node2D.new()
	sorted.name = "FootSortedObjects"
	sorted.y_sort_enabled = true
	add_child(sorted)
	# Physical river boundaries, except where the bridge deck crosses.
	_block(Vector2(528,49),Vector2(96,98))
	_block(Vector2(528,262),Vector2(96,240))
	# Space between bridge rails: y=98..142. Decorative stairs bridge this same gap.
	_block(Vector2(528,100),Vector2(130,5))
	_block(Vector2(528,145),Vector2(130,5))
	_sprite("bridge", Vector2(528,150), self,Vector2(1.05,1.0))
	# Keep bridge visuals below foot-sorted player and props.
	move_child(sorted, get_child_count()-1)
	# Boundary walls are physics only and never obscure the screen.

	# Main house spans the top-left, with the doorway on the dirt path.
	house_sprite=_sprite("house",Vector2(130,163),sorted,Vector2(1.30,1.20))
	# Actual repair milestones reveal independent courtyard accessories. All
	# anchors stay clear of the legacy door, well, crops and workshop approaches.
	repair_decors[1]=[
		_sprite("deadwood",Vector2(25,162),sorted,Vector2(.68,.68)),
		_sprite("jar",Vector2(218,153),sorted,Vector2(.78,.78))
	]
	repair_decors[2]=[
		_sprite("yellow_flowers",Vector2(54,170),sorted,Vector2(.84,.84),"res://assets/decor/"),
		_sprite("yellow_flowers",Vector2(202,167),sorted,Vector2(.84,.84),"res://assets/decor/"),
		_sprite("lantern",Vector2(37,125),sorted,Vector2(.82,.82)),
		_sprite("lantern",Vector2(222,125),sorted,Vector2(.82,.82))
	]
	repair_decors[3]=[
		_sprite("festival_banner",Vector2(130,104),sorted,Vector2(.85,.85),"res://assets/v07_world/"),
		_sprite("village_flowerbed",Vector2(91,176),sorted,Vector2(.84,.84),V03_ART),
		_sprite("village_flowerbed",Vector2(164,176),sorted,Vector2(.84,.84),V03_ART)
	]
	repair_decors[2][2].z_index=1
	repair_decors[2][3].z_index=1
	repair_decors[3][0].z_index=1
	for group in repair_decors.values():
		for decoration in group:decoration.hide()
	_block(Vector2(127,104),Vector2(207,96))
	_interactables.append({"id":"door","pos":Vector2(130,174),"label":"E  入屋休息"})
	_sprite("peach_tree",Vector2(37,188),sorted,Vector2(1.13,1.13))
	_block(Vector2(34,182),Vector2(13,13))
	_sprite("peach_tree",Vector2(250,111),sorted,Vector2(0.93,0.93))
	_block(Vector2(250,108),Vector2(12,10))
	_sprite("crate",Vector2(214,176),sorted)
	_block(Vector2(214,169),Vector2(28,14))
	_interactables.append({"id":"trade","pos":Vector2(214,184),"label":"E  打开货箱"})
	_sprite("barrel",Vector2(63,167),sorted,Vector2(.75,.75))
	_sprite("jar",Vector2(172,178),sorted,Vector2(.8,.8))
	_sprite("barrel",Vector2(15,310),sorted,Vector2(.67,.67))
	stump = _sprite("deadwood",Vector2(274,134),sorted,Vector2(.75,.75))
	_interactables.append({"id":"stump","pos":Vector2(274,134),"label":"E  砍枯木"})
	_sprite("bamboo",Vector2(429,104),sorted)
	_block(Vector2(429,98),Vector2(48,10))
	_sprite("bamboo",Vector2(618,252),sorted,Vector2(.8,.8))
	_block(Vector2(618,246),Vector2(25,12))
	_sprite("bamboo",Vector2(598,345),sorted,Vector2(.75,.75))
	_sprite("well",Vector2(433,230),sorted,Vector2(1.15,1.14))
	reservoir_sprites[1]=_sprite("reservoir_tier1",Vector2(390,213),sorted,Vector2(.82,.82),"res://assets/v13_world/")
	reservoir_sprites[2]=_sprite("reservoir_tier2",Vector2(417,186),sorted,Vector2(.85,.85),"res://assets/v13_world/")
	for reservoir:Sprite2D in reservoir_sprites.values():reservoir.hide()
	_block(Vector2(433,218),Vector2(47,22))
	_interactables.append({"id":"well","pos":WELL_POS,"label":"E 打水 · F 喝水"})
	# Cultivated field has no blockage on the right; fences are decorative boundaries.
	# True watered paddy/lotus fields get a shallow-water overlay below plants.
	crop_water_layer=Node2D.new()
	crop_water_layer.name="CultivatedWaterOverlay"
	add_child(crop_water_layer)
	move_child(crop_water_layer,plots.get_index()+1)
	for i in 12:
		var cell := _field_cell(i)
		var point := Vector2(cell*TILE)+Vector2(16,30)
		var crop := _sprite("seed",point,sorted)
		crop_sprites.append(crop)
		var water_overlay:=_sprite("farm_rice_water",Vector2(cell*TILE)+Vector2(16,32),crop_water_layer,Vector2.ONE,V12_ART)
		water_overlay.hide()
		crop_water_sprites.append(water_overlay)
	for x in [57,121]:
		_sprite("fence_h",Vector2(x,191),sorted,Vector2(1.0,.75))
		_sprite("fence_h",Vector2(x,301),sorted,Vector2(1.0,.75))
	_sprite("fence_v",Vector2(29,258),sorted,Vector2(.65,.9))
	for x in [356,418,453]:
		_sprite("fence_h",Vector2(x,345),sorted)
	# Small stone clusters soften the paths; separate authored assets.
	for p in [Vector2(146,176),Vector2(182,183),Vector2(235,209),Vector2(264,202),Vector2(385,157),Vector2(405,141),Vector2(443,132),Vector2(345,100),Vector2(321,67),Vector2(300,45)]:
		_sprite("stepping_stones",p,sorted,Vector2(.72,.72))
	# Separate shelf and jar by the doorway.
	# Additional independent accent sprites if present in the asset pack.
	var decor := "res://assets/decor/"
	for entry in [
		["willow",Vector2(632,222),Vector2(.87,.87)],
		["shrub",Vector2(24,186),Vector2(.67,.67)],
		["shrub",Vector2(237,256),Vector2(.82,.82)],
		["shrub",Vector2(396,321),Vector2(.85,.85)],
		["shrub",Vector2(468,285),Vector2(.77,.77)],
		["shrub",Vector2(410,129),Vector2(.75,.75)],
		["yellow_flowers",Vector2(33,323),Vector2(.92,.92)],
		["yellow_flowers",Vector2(176,324),Vector2(.88,.88)],
		["yellow_flowers",Vector2(459,321),Vector2(.75,.75)],
		["yellow_flowers",Vector2(620,332),Vector2(.88,.88)],
		["drying_rack",Vector2(252,166),Vector2(.74,.74)],
		["clay_pot",Vector2(191,168),Vector2(.65,.65)],
	]:
		if ResourceLoader.exists(decor+entry[0]+".png"):
			_sprite(entry[0],entry[1],sorted,entry[2],decor)
	# River rocks give visible shoreline without impeding the bridge.
	for p in [Vector2(479,83),Vector2(473,178),Vector2(478,268),Vector2(480,333),Vector2(586,84),Vector2(579,254),Vector2(580,333)]:
		_sprite("rock",p,sorted,Vector2(.65,.65))
	for p in [Vector2(14,222),Vector2(15,277),Vector2(59,324),Vector2(109,328),Vector2(231,304),Vector2(216,194),Vector2(356,129),Vector2(454,172),Vector2(460,276),Vector2(461,324),Vector2(602,74),Vector2(612,296),Vector2(345,303),Vector2(238,68),Vector2(264,95),Vector2(369,65)]:
		_sprite("flowers",p,sorted,Vector2(.85,.85))
	for p in [Vector2(75,108),Vector2(180,108)]:
		var glow := Sprite2D.new()
		glow.texture = _glow_texture()
		glow.position = p - Vector2(0,11)
		glow.z_index = 2
		glow.modulate = Color(1.0,0.65,0.28,0.0)
		var add_material := CanvasItemMaterial.new()
		add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glow.material = add_material
		add_child(glow)
		lamp_glows.append(glow)
	var petal_image := Image.create(3,3,false,Image.FORMAT_RGBA8)
	petal_image.fill(Color.TRANSPARENT)
	petal_image.set_pixel(0,0,Color("#f3a7ae"))
	petal_image.set_pixel(1,0,Color("#f3a7ae"))
	petal_image.set_pixel(1,1,Color("#ffe1cb"))
	var petal_tex := ImageTexture.create_from_image(petal_image)
	for i in 11:
		var particle := Sprite2D.new()
		particle.texture=petal_tex
		particle.z_index=2
		add_child(particle)
		petals.append(particle)

func _build_yard_sign() -> void:
	_sprite("village_notice",Vector2(326,308),sorted,Vector2(.74,.74),V03_ART)
	_interactables.append({"id":"yard","pos":YARD_SIGN_POS,"label":"E  前往后院"})

func _build_village_sign() -> void:
	# Non-solid landmark keeps the existing bridge and east-bank movement intact.
	_sprite("village_notice",VILLAGE_SIGN_POS,sorted,Vector2(.79,.79),V03_ART)
	_interactables.append({"id":"village","pos":VILLAGE_SIGN_POS,"label":"E  前往村庄"})

func _build_v02_nodes() -> void:
	# All new props remain decorative/non-solid so no former valid V0.1 save
	# position lands inside a new collider. Resource and station interactions are
	# checked by their foot distance, rather than the whole visible art.
	for id: String in V02_NODES:
		var data: Dictionary = V02_NODES[id].duplicate()
		data["id"] = id
		data["label"] = "E  " + str(data.label)
		_interactables.append(data)
		var sprite := _sprite(data.sprite,data.pos,sorted,Vector2.ONE,V02_ART)
		sprite.name = "V02_" + id
		if data.kind == "gather":
			gather_sprites[id] = sprite

func _refresh_gather_nodes() -> void:
	for id: String in gather_sprites:
		var sprite: Sprite2D = gather_sprites[id]
		var spent: bool = Game.gathered.get(id,false)
		var depleted_name := "depleted_" + id
		var has_depleted := ResourceLoader.exists(V02_ART+depleted_name+".png")
		if spent and has_depleted:
			sprite.texture = _texture(depleted_name,V02_ART)
			sprite.modulate = Color.WHITE
		else:
			sprite.texture = _texture(id,V02_ART)
			# The fishing marker remains recognizable after the day's catch.
			sprite.modulate = Color(0.66,0.68,0.67,0.64) if spent else Color.WHITE
		sprite.offset = Vector2(-sprite.texture.get_width()/2.0,-sprite.texture.get_height())

func _node_prompt(entry: Dictionary) -> String:
	var id: String = entry.get("id","")
	if V02_NODES.has(id):
		var cfg: Dictionary = V02_NODES[id]
		if cfg.kind == "gather":
			var label: String = cfg.label
			if Game.gathered.get(id,false):
				return "E  "+label+"（今日已采）" if id!="fishing" else "E 钓鱼（今日已钓）"
			if id=="fishing":
				return "E 钓鱼" if Game.item_count("fishing_rod")>0 else "E 钓鱼（需钓竿）"
			return "E  采集"+label
	return entry.get("label","")

func _glow_texture() -> Texture2D:
	var img := Image.create(64,64,false,Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var a := maxf(0.0,1.0-Vector2(x-32,y-32).length()/31.0)
			img.set_pixel(x,y,Color(1,0.68,0.34,a*a*.7))
	return ImageTexture.create_from_image(img)

func _animated(sheet_name: String, size: Vector2i, rows: Array[String], groups: Dictionary, anchor: Vector2) -> AnimatedSprite2D:
	var sheet := _texture(sheet_name,ACTORS)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for r in rows.size():
		for action: String in groups:
			var key := action+"_"+rows[r]
			frames.add_animation(key)
			frames.set_animation_speed(key, 9.0 if action=="walk" else (10.0 if action=="tool" else 3.0))
			frames.set_animation_loop(key,action!="tool")
			for n: int in groups[action]:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(n*size.x,r*size.y,size.x,size.y)
				frames.add_frame(key,atlas)
	var s := AnimatedSprite2D.new()
	s.sprite_frames=frames
	s.centered=false
	s.offset=-anchor
	return s

func _build_expansion()->void:
	expansion=EXPANSION.new()
	add_child(expansion)
	move_child(expansion,tiles.get_index()+1)
	expansion.configure(self,"home")
	_interactables.append(EXPANSION.DISCOVERIES.home.duplicate())
	_sprite("village_notice",Vector2(251,151),sorted,Vector2(.70,.70),V03_ART)
	_interactables.append({"id":"progression","pos":Vector2(252,156),"label":"E  修缮小筑"})

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	player.position = START
	var col := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 6
	shape.height = 13
	col.shape = shape
	col.position = Vector2(0,-4)
	player.add_child(col)
	player_sprite = _animated("player",Vector2i(64,64),["down","left","right","up"],{"idle":[0,1],"walk":[2,3,4,5],"tool":[6,7,8]},Vector2(32,59))
	# Same-footprint independent tool action sheets, no incorrect hoe during water/axe.
	for action in ["axe","watering"]:
		var tex:=_texture("player_"+action,ACTORS)
		if tex.get_size()!=Vector2(576,256):continue
		for r in 4:
			var direction_name:String=["down","left","right","up"][r]
			var key:String="tool_"+action+"_"+direction_name
			player_sprite.sprite_frames.add_animation(key)
			player_sprite.sprite_frames.set_animation_speed(key,10.0)
			player_sprite.sprite_frames.set_animation_loop(key,false)
			for n in [6,7,8]:
				var atlas:=AtlasTexture.new()
				atlas.atlas=tex
				atlas.region=Rect2(n*64,r*64,64,64)
				player_sprite.sprite_frames.add_frame(key,atlas)
	player.add_child(player_sprite)
	player_sprite.play("idle_down")
	sorted.add_child(player)
	cat = Node2D.new()
	cat.position = Vector2(357,222)
	cat_sprite = _animated("cat",Vector2i(32,32),["right","left"],{"idle":[0,1],"walk":[2,3,4,5]},Vector2(16,29))
	cat.add_child(cat_sprite)
	cat_sprite.play("idle_left")
	sorted.add_child(cat)
	for p in [Vector2(398,276),Vector2(436,290),Vector2(380,304)]:
		var chicken := Node2D.new()
		chicken.position = p
		var sprite := _animated("chicken",Vector2i(32,32),["right","left"],{"idle":[0],"walk":[1,2],"peck":[3]},Vector2(16,29))
		chicken.add_child(sprite)
		sprite.play("idle_right")
		sorted.add_child(chicken)
		chickens.append(chicken)
		chicken_sprites.append(sprite)
	# Viewport follows the player but clamps to the single map.
	camera = Camera2D.new()
	expansion.camera_limits(camera)
	camera.position_smoothing_enabled=false
	camera.enabled=true
	player.add_child(camera)

func _build_feedback() -> void:
	marker = Line2D.new()
	marker.width=1.6
	marker.default_color=Color("#fff1a8")
	marker.closed=true
	marker.points=PackedVector2Array([Vector2.ZERO,Vector2(32,0),Vector2(32,32),Vector2(0,32)])
	marker.visible=false
	marker.z_index=3
	add_child(marker)
	hint=Label.new()
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color("#fff2cc"))
	hint.add_theme_color_override("font_outline_color",Color("#49382d"))
	hint.add_theme_constant_override("outline_size",4)
	# Main UI theme/font is inherited from parent; use the project theme if configured.
	hint.z_index=5
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	field_hint=Label.new()
	field_hint.name="FieldDetails"
	field_hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	field_hint.add_theme_font_size_override("font_size",10)
	field_hint.add_theme_color_override("font_color",Color("#fff3ce"))
	field_hint.add_theme_color_override("font_outline_color",Color("#463725"))
	field_hint.add_theme_constant_override("outline_size",4)
	field_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	field_hint.z_index=6
	field_hint.hide()
	add_child(field_hint)


func _field_cell(index: int) -> Vector2i:
	return FIELD_ORIGIN+Vector2i(index%4,index/4)

func _field_idx(local_pos: Vector2) -> int:
	var cell := Vector2i(floori(local_pos.x/TILE),floori(local_pos.y/TILE))-FIELD_ORIGIN
	if cell.x<0 or cell.x>=4 or cell.y<0 or cell.y>=3:
		return -1
	return cell.y*4+cell.x

func _refresh_field(index: int) -> void:
	if index<0 or index>=Game.fields.size() or index>=crop_sprites.size(): return
	var data: Dictionary=Game.fields[index]
	var info:Dictionary=Game.field_info(index) if Game.has_method("field_info") else data
	var stage: String=data.get("stage","wild")
	var crop := crop_sprites[index]
	plots.set_cell(_field_cell(index),0,_tile_map["rough_soil" if stage=="wild" else ("soil_wet" if data.get("watered",false) else "soil_dry")])
	crop.visible=stage in ["seed","seedling","mature"]
	if crop.visible:
		var crop_id:String=str(info.get("crop_id","cabbage"))
		if crop_id!="cabbage" and not crop_id.is_empty() and ResourceLoader.exists(V12_ART+"crop_"+crop_id+"_"+stage+".png"):
			crop.texture=_texture("crop_"+crop_id+"_"+stage,V12_ART)
		else:
			var name := "cabbage" if stage=="mature" else ("sapling" if stage=="seedling" else "seed")
			crop.texture=_texture(name)
		crop.offset=Vector2(-crop.texture.get_width()/2.0,-crop.texture.get_height())
		crop.modulate=Color(.87,.90,.91,1.0) if stage!="mature" and not bool(info.get("can_grow",true)) else Color.WHITE
	else:crop.modulate=Color.WHITE
	if index<crop_water_sprites.size():
		var overlay:=crop_water_sprites[index]
		var crop_id:String=str(info.get("crop_id",""))
		overlay.visible=crop.visible and bool(info.get("watered",false)) and crop_id in ["rice","lotus_root"]
		if overlay.visible:
			overlay.texture=_texture("farm_rice_water" if crop_id=="rice" else "farm_lotus_water",V12_ART)
			overlay.offset=Vector2(-overlay.texture.get_width()/2.0,-overlay.texture.get_height())

func _refresh_world() -> void:
	if is_instance_valid(house_sprite) and Game.has_method("progression_status") and Game.active_game and Game.current_map=="home":
		var level:int=int(Game.progression.get("home_level",3))
		var file:String=["house_ruined","house_repaired","house_improved","house"][clampi(level,0,3)]
		if level==3:house_sprite.texture=_texture("house")
		elif ResourceLoader.exists("res://assets/v11_world/"+file+".png"):
			var tex:=_texture(file,"res://assets/v11_world/")
			if tex.get_size()==house_sprite.texture.get_size():house_sprite.texture=tex
		for stage in repair_decors:
			for decoration in repair_decors[stage]:decoration.visible=level>=int(stage)
		var water_level:int=int(Game.homestead.get("reservoir",0))
		for tier in reservoir_sprites:reservoir_sprites[tier].visible=water_level==int(tier)

	for i in crop_sprites.size():
		_refresh_field(i)
	_refresh_gather_nodes()
	if stump:
		stump.modulate=Color(1,1,1,0.3) if Game.stump_chopped else Color.WHITE
	_update_opening_marker()
	if night:
		night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute if Game.active_game else 540)
		for glow in lamp_glows:
			glow.modulate.a=preload("res://scripts/world_lighting.gd").lantern_strength(Game.minute if Game.active_game else 540)

func _update_opening_marker() -> void:
	if not is_instance_valid(opening_marker):return
	var guide:Dictionary=OPENING_GUIDE.choose(Game)
	var target:String=str(guide.get("marker",""))
	opening_marker.hide()
	if target.is_empty() or Game.world_frozen:return
	var pos:=Vector2.ZERO
	var found:=false
	if target=="field":
		var index:int=int(guide.get("field",-1))
		if index>=0 and index<Game.fields.size():
			pos=Vector2(_field_cell(index)*TILE)+Vector2(16,16)
			found=true
	else:
		for entry in _interactables:
			if entry.id==target:
				pos=entry.pos
				found=true
				break
	if found:
		opening_marker.position=pos
		opening_marker.show()

func _on_day(_day: int) -> void:
	_refresh_world()

func _on_loaded() -> void:
	if player:
		player.position=clamp_position(Game.player_position) if Game.active_game else START
		player.velocity=Vector2.ZERO
		cat.position=player.position+Vector2(31,7)
	_refresh_world()

func clamp_position(pos: Vector2) -> Vector2:
	if expansion!=null and not expansion.valid_position(pos):
		return START
	if pos.x>=480 and pos.x<=576 and pos.y>=0 and pos.y<382 and (pos.y<108 or pos.y>140):
		return START
	if Rect2(24,56,207,96).has_point(pos):
		return START
	return pos

func _physics_process(delta: float) -> void:
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.play("idle_"+direction)
		marker.hide()
		if is_instance_valid(opening_marker):opening_marker.hide()
		hint.hide()
		field_hint.hide()
		frozen_before=true
		return
	if frozen_before:
		frozen_before=false
		_update_opening_marker()
		# Key from previous UI is processed only after a fresh event.
	var axis := Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if absf(axis.x)>absf(axis.y): direction="right" if axis.x>0 else "left"
		else: direction="down" if axis.y>0 else "up"
	player.velocity=axis*WALK_SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"ground")
	# Round only art to pixel positions, never physics (avoids diagonal drift).
	player_sprite.position=player.position.round()-player.position
	expansion.update_camera(player,camera)
	Game.player_position=player.position
	if tool_animation>0:
		tool_animation-=delta
	else:
		player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	_update_pets(delta)
	_update_hover()
	_update_hint()

func _process(delta: float) -> void:
	if Game.world_frozen: return
	anim_time+=delta
	var frame := int(anim_time*2.7)%4
	if frame!=last_water_frame:
		for p in water_cells:
			tiles.set_cell(p,0,_tile_map["water_%s"%((frame+posmod(p.x+p.y,4))%4)])
		last_water_frame=frame
	_update_petals()

func _update_pets(delta: float) -> void:
	if cat_follow>0:
		cat_follow-=delta
		var diff: Vector2=player.position+Vector2(28,10)-cat.position
		if diff.length()>5:
			var next: Vector2=cat.position+diff.normalized()*minf(diff.length(),62*delta)
			# Animals do not collide or block, but also do not swim through the creek.
			if clamp_position(next)==next:
				cat.position=next
				cat_sprite.play("walk_right" if diff.x>=0 else "walk_left")
		else:
			cat_sprite.play("idle_left")
	else:
		cat_sprite.play("idle_left")
	for i in chickens.size():
		var p := Vector2(398,276)+Vector2((i-1)*34,i*12)
		var t := anim_time*0.72+2*i
		var idle := sin(t*1.5)>0.25
		if idle:
			chicken_sprites[i].play("peck_right" if cos(t)>0 else "peck_left")
		else:
			var target := p+Vector2(sin(t)*15,cos(t)*9)
			var diff: Vector2=target-chickens[i].position
			chickens[i].position=chickens[i].position.move_toward(target,delta*25)
			chicken_sprites[i].play("walk_right" if diff.x>0 else "walk_left")

func _update_petals() -> void:
	# Independent sparse petals drifting from the peach trees.
	for i in petals.size():
		var t := fposmod(anim_time*7.0+i*29.0,138.0)
		var x := 7.0+fposmod(i*37+t*0.42,260.0)
		var y := 65.0+t
		petals[i].position=Vector2(round(x),round(y))
		petals[i].modulate.a=clampf(minf(t,138.0-t)/12.0,0.0,1.0)

func _update_hover() -> void:
	var pos := get_local_mouse_position()
	var cell := Vector2i(floori(pos.x/TILE),floori(pos.y/TILE))
	if not expansion.BOUNDS.has_point(pos):
		marker.hide()
		field_hint.hide()
		field_hover=-1
		return
	marker.position=Vector2(cell*TILE)
	var distance := player.position.distance_to(Vector2(cell*TILE)+Vector2(16,16))
	marker.visible=distance<=REACH
	field_hover=_field_idx(pos)
	marker.default_color=Color("#fff3a0") if field_hover>=0 else Color(1,1,.75,.5)
	_update_field_hint(field_hover,distance<=REACH)

func field_prompt(index:int)->String:
	if index<0 or index>=Game.fields.size():return ""
	var info:Dictionary=Game.field_info(index) if Game.has_method("field_info") else Game.fields[index]
	var stage:String=str(info.get("stage","wild"))
	match stage:
		"wild":return "荒地 · 锄头翻土"
		"tilled":return "已翻土 · 选择种子播种"
		"mature":return str(info.get("name","白菜"))+" · 已成熟 · E 收获"
	var status:="已浇水" if bool(info.get("watered",false)) else "待浇水"
	var seasonal:=" · 非生长季，暂停生长" if not bool(info.get("can_grow",true)) else ""
	return "%s · %s · %s · %d/%d 日%s"%[str(info.get("name","白菜")),"种子" if stage=="seed" else "幼苗",status,int(info.get("growth_days",0)),int(info.get("days_required",2)),seasonal]

func _update_field_hint(index:int,in_reach:bool)->void:
	if not in_reach or index<0:
		field_hint.hide()
		return
	field_hint.text=field_prompt(index)
	field_hint.reset_size()
	var point:=Vector2(_field_cell(index)*TILE)+Vector2(16,-16)
	var inv:=get_global_transform_with_canvas().affine_inverse()
	var lo:=inv*Vector2(5,65)
	var hi:=inv*Vector2(635,306)
	field_hint.position=Vector2(clampf(point.x-field_hint.size.x*.5,lo.x,hi.x-field_hint.size.x),clampf(point.y-field_hint.size.y*.5,lo.y,hi.y))
	field_hint.show()

func _nearest() -> Dictionary:
	var winner: Dictionary={}
	var distance := REACH+1.0
	for entry in _interactables:
		var d := player.position.distance_to(entry.pos)
		if d<=REACH and d<distance:
			winner=entry
			distance=d
	var cat_d := player.position.distance_to(cat.position)
	if cat_d<distance and cat_d<REACH:
		winner={"id":"cat","pos":cat.position,"label":"E  摸摸橘猫"}
		distance=cat_d
	for c in chickens:
		var d := player.position.distance_to(c.position)
		if d<distance and d<REACH:
			winner={"id":"chicken","pos":c.position,"label":"E  看看小鸡"}
			distance=d
	for i in 12:
		var p := Vector2(_field_cell(i)*TILE)+Vector2(16,16)
		var d := player.position.distance_to(p)
		if d<=REACH and d<distance:
			var stage: String=Game.fields[i].get("stage","wild")
			if stage=="mature":
				var info:Dictionary=Game.field_info(i) if Game.has_method("field_info") else {}
				winner={"id":"field","index":i,"pos":p,"label":"E  收获"+str(info.get("name","白菜"))}
				distance=d
	return winner

func _update_hint() -> void:
	var entry := _nearest()
	if entry.is_empty():
		hint.hide()
		target_id=""
	else:
		target_id=entry.id
		hint.text=_node_prompt(entry)
		hint.reset_size()
		var p: Vector2=player.position+Vector2(-hint.size.x/2.0,7)
		hint.position=expansion.hint_position(player,hint)
		hint.show()

func _animate_tool(action:String="") -> void:
	tool_animation=0.33
	var key:="tool_"+(action+"_" if not action.is_empty() else "")+direction
	player_sprite.play(key if player_sprite.sprite_frames.has_animation(key) else "tool_"+direction)

func _interact(entry: Dictionary) -> void:
	if Game.world_frozen: return
	if entry.has("pos") and player.position.distance_to(entry.pos)>REACH:
		Game.notice.emit("离得太远，走近一些。")
		return
	var id: String = entry.get("id","")
	if V02_NODES.has(id):
		var data: Dictionary = V02_NODES[id]
		if data.kind == "station":
			request_craft.emit(data.station)
		elif Game.gather(id):
			_animate_tool()
			_refresh_gather_nodes()
		return
	match entry.get("id",""):
		"progression": request_progression.emit()
		"home_blossom": Game.discover("home_blossom")
		"village": request_travel.emit("village")
		"yard": request_travel.emit("yard")
		"door": request_sleep.emit()
		"trade": request_trade.emit()
		"well":
			if Game.fill_water():_animate_tool("watering")
		"stump":
			if Game.chop_wood():_animate_tool("axe")
		"field": Game.harvest(entry.index); _animate_tool()
		"cat": cat_follow=8.0; Game.notice.emit("橘猫蹭蹭你的腿，跟在身后。")
		"chicken": Game.notice.emit("小鸡正在院子里啄食。")
		_: Game.notice.emit("附近没有可互动的物件。")

func _drink_at_well() -> void:
	if Game.world_frozen: return
	if player.position.distance_to(WELL_POS)>REACH:
		Game.notice.emit("请靠近水井后按 F 喝水。")
		return
	if Game.drink_water():
		_animate_tool()

func _unhandled_input(event: InputEvent) -> void:
	if Game.world_frozen: return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_F:
		get_viewport().set_input_as_handled()
		_drink_at_well()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_E:
		get_viewport().set_input_as_handled()
		_interact(_nearest())
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		var pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if player.position.distance_to(pos)>REACH:
			Game.notice.emit("离得太远，走近一些。")
			return
		var idx := _field_idx(pos)
		if idx>=0:
			if Game.use_field(idx):
				_animate_tool("watering" if Game.selected_item()=="watering_can" else "")
		elif Game.selected_item()=="bun":
			Game.eat_bun()
		elif Game.selected_item()=="fish":
			Game.notice.emit("生鱼不能直接吃，去灶台烹饪成烤鱼。")
		else:
			var entry := _nearest()
			if not entry.is_empty() and entry.id in ["well","stump","door","trade"] and pos.distance_to(entry.pos)<24:
				_interact(entry)
			else:
				Game.notice.emit("这里不能使用当前物品。")
