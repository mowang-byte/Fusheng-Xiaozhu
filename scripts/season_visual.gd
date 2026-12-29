extends Node2D
## Shared season/weather layer for actual outdoor worlds. This node only owns
## visual state. The calendar, rainfall farming and day changes remain in Game.
## Independent transparent sprites and texture variants; no map flattening.
const ART:="res://assets/v07_world/"
const WINTER_ART:="res://assets/v10_world/"
const VIEW_SIZE:=Vector2(640,360)
const OUTDOOR:=["home","village","forest","yard","estate","shrine","tea_hills","creek_valley"]
const TREE_PREFIXES:={
	"peach_tree.png":"peach",
	"bamboo.png":"bamboo",
	"forest_pine.png":"forest_pine",
	"forest_bamboo.png":"forest_bamboo",
	"forest_shrub.png":"forest_shrub"
}
const SNOW_POINTS:={
	"home":[Vector2(15,234),Vector2(187,309),Vector2(228,252),Vector2(341,296),Vector2(388,109),Vector2(447,289),Vector2(608,289),Vector2(367,67),Vector2(243,89),Vector2(269,305),Vector2(213,181),Vector2(454,186)],
	"village":[Vector2(24,177),Vector2(244,119),Vector2(369,119),Vector2(582,285),Vector2(243,313),Vector2(548,304),Vector2(424,277),Vector2(33,260),Vector2(208,285),Vector2(606,305),Vector2(359,315)],
	"forest":[Vector2(31,210),Vector2(155,301),Vector2(232,252),Vector2(337,295),Vector2(430,278),Vector2(475,96),Vector2(258,96),Vector2(510,205),Vector2(121,133),Vector2(204,312),Vector2(407,118),Vector2(346,97)],
	"yard":[Vector2(30,176),Vector2(111,145),Vector2(106,275),Vector2(313,94),Vector2(399,130),Vector2(522,163),Vector2(229,267),Vector2(378,287),Vector2(494,267),Vector2(603,229),Vector2(581,305),Vector2(425,54)],
	"estate":[Vector2(25,165),Vector2(111,101),Vector2(208,114),Vector2(248,287),Vector2(364,294),Vector2(435,104),Vector2(543,201),Vector2(520,309),Vector2(27,275),Vector2(109,328),Vector2(565,277),Vector2(405,304)] ,
	"shrine":[Vector2(28,205),Vector2(114,117),Vector2(212,121),Vector2(249,272),Vector2(334,296),Vector2(426,106),Vector2(517,297),Vector2(605,294),Vector2(28,290),Vector2(119,328),Vector2(590,163),Vector2(299,317)],
	"tea_hills":[Vector2(52,180),Vector2(112,332),Vector2(204,305),Vector2(271,555),Vector2(372,120),Vector2(420,413),Vector2(585,354),Vector2(702,346),Vector2(799,583),Vector2(893,269),Vector2(77,609)],
	"creek_valley":[Vector2(52,190),Vector2(113,331),Vector2(195,396),Vector2(266,110),Vector2(350,555),Vector2(391,264),Vector2(610,110),Vector2(680,242),Vector2(820,579),Vector2(896,430),Vector2(81,613)]
}
var world:Node2D
var map_id:=""
var season_id:=""
var weather_id:=""
var screen_fx:CanvasLayer
var season_tint:ColorRect
var weather_tint:ColorRect
var ground_overlay:Node2D
# Preserve the exact original atlas reference. Winter swaps only opaque grass
# pixels inside the generated terrain texture, never tile coordinates/collision.
var ground_atlas_source:TileSetAtlasSource
var original_ground_texture:Texture2D
var winter_ground_texture:Texture2D
var winter_ground_active:=false
var winter_ground_pixels:=0
var extension_atlas:TileSetAtlasSource
var extension_original:Texture2D
var extension_winter:Texture2D
var particle_sprites:Array[Sprite2D]=[]
var particle_kinds:Array[String]=[]
var snow_patches:Array[Sprite2D]=[]
var original_textures:Dictionary={}
var replaced_trees:Dictionary={}
var _tree_prefix:Dictionary={}
var _legacy_petals:Array[Sprite2D]=[]
var _textures:Dictionary={}
var _velocities:Array[Vector2]=[]
var _phase:Array[float]=[]
var _clock:=0.0
var _initialized:=false
var _connected:=false

func configure(target:Node2D,id:String)->void:
	world=target
	map_id=id
	if is_inside_tree():_initialize_visuals()

func _ready()->void:
	if is_instance_valid(world):_initialize_visuals()

func _initialize_visuals()->void:
	if _initialized:return
	_initialized=true
	name="SeasonVisual"
	# Main inserts this sibling before HUD. Both tinted rectangles and particle
	# sprites ignore GUI input; scenery collisions/Camera remain untouched.
	if map_id in OUTDOOR:
		_collect_trees(world)
		for property in world.get_property_list():
			if property.name=="petals":
				var legacy:Variant=world.get("petals")
				if legacy is Array:
					for sprite in legacy:
						if sprite is Sprite2D:_legacy_petals.append(sprite)
				break
		ground_overlay=Node2D.new()
		ground_overlay.name="SeasonGroundPatches"
		world.add_child(ground_overlay)
		# Must sit above the base tiles and below every actual farm/building/player.
		for child in world.get_children():
			if child is TileMapLayer:
				if child.tile_set!=null and child.tile_set.has_source(0):
					ground_atlas_source=child.tile_set.get_source(0) as TileSetAtlasSource
					if ground_atlas_source!=null:original_ground_texture=ground_atlas_source.texture
				world.move_child(ground_overlay,child.get_index()+1)
				break
		var extension:=world.get_node_or_null("ExplorationExpansion")
		if extension!=null and extension.tiles!=null:
			extension_atlas=extension.tiles.tile_set.get_source(0) as TileSetAtlasSource
			extension_original=extension_atlas.texture
			world.move_child(ground_overlay,extension.get_index()+1)
		screen_fx=CanvasLayer.new()
		screen_fx.name="ScreenWeather"
		screen_fx.layer=8
		add_child(screen_fx)
		season_tint=_tint_rect("SeasonTint")
		weather_tint=_tint_rect("WeatherTint")
	Game.changed.connect(_refresh_calendar)
	Game.day_started.connect(_on_day)
	Game.loaded.connect(_refresh_calendar)
	_connected=true
	_refresh_calendar()

func _tint_rect(node_name:String)->ColorRect:
	var rect:=ColorRect.new()
	rect.name=node_name
	rect.position=Vector2.ZERO
	rect.size=VIEW_SIZE
	rect.color=Color.TRANSPARENT
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rect.z_index=3
	screen_fx.add_child(rect)
	return rect

func _texture(name:String)->Texture2D:
	var path:=ART+name+".png"
	if _textures.has(path):return _textures[path]
	if not ResourceLoader.exists(path):return null
	var t:=load(path) as Texture2D
	_textures[path]=t
	return t

func _collect_trees(node:Node)->void:
	if node is Sprite2D and node.texture!=null:
		var basename:String=node.texture.resource_path.get_file()
		if TREE_PREFIXES.has(basename):
			original_textures[node]=node.texture
			_tree_prefix[node]=TREE_PREFIXES[basename]
	for child in node.get_children():_collect_trees(child)

func _apply_tree_variants()->void:
	replaced_trees.clear()
	for sprite in original_textures:
		if not is_instance_valid(sprite):continue
		var old:Texture2D=original_textures[sprite]
		var variant:Texture2D=null
		if season_id!="spring":
			variant=_texture(str(_tree_prefix[sprite])+"_"+season_id)
		# Exact canvas dimensions keep the feet/offset, opacity and z-sort unchanged.
		if variant!=null and variant.get_size()==old.get_size():
			sprite.texture=variant
			replaced_trees[sprite]=variant
		else:sprite.texture=old
	for particle in _legacy_petals:
		if is_instance_valid(particle):particle.visible=season_id=="spring"

func _make_winter_ground(original:Texture2D,home_source:bool)->Texture2D:
	if original==null:return null
	var variants:Array[Image]=[]
	for n in 4:
		var path:=WINTER_ART+"winter_grass_%d.png"%n
		if not ResourceLoader.exists(path):continue
		var tex:=load(path) as Texture2D
		if tex!=null and tex.get_size()==Vector2(32,32):variants.append(tex.get_image())
	if variants.is_empty():return null
	var image:=original.get_image().duplicate() as Image
	if image==null or image.is_empty():return null
	image.convert(Image.FORMAT_RGBA8)
	if home_source or original==original_ground_texture:winter_ground_pixels=0
	# Existing independently authored grass has saturated yellow-green channels;
	# stone/dirt/boards/blue water do not. The threshold preserves their precise
	# boundaries, including irregular path edges, and lets a few green moss
	# flecks catch frost. Home plots share this atlas: skip their source cells.
	for y in image.get_height():
		for x in image.get_width():
			if home_source and y<32 and x>=14*32:continue
			var old:=image.get_pixel(x,y)
			if old.a<.98 or old.g-old.r<.067 or old.g-old.b<.118:continue
			var tx:=x>>5
			var ty:=y>>5
			var variant:=posmod(tx*19+ty*7+tx*ty*3,variants.size())
			var frost:Color=variants[variant].get_pixel(x%32,y%32)
			# The existing texture luminance remains faintly visible, so the land
			# retains believable shadow/moss detail under the pale frosty grass.
			var shift:=clampf((old.get_luminance()-.48)*.15,-.10,.07)
			var blend:=Color(clampf(frost.r+shift,0,1),clampf(frost.g+shift,0,1),clampf(frost.b+shift,0,1),old.a)
			image.set_pixel(x,y,blend)
			winter_ground_pixels+=1
	return ImageTexture.create_from_image(image)

func _apply_winter_ground()->void:
	if ground_atlas_source==null or original_ground_texture==null:return
	if season_id=="winter":
		if winter_ground_texture==null:winter_ground_texture=_make_winter_ground(original_ground_texture,map_id=="home")
		if winter_ground_texture!=null:
			ground_atlas_source.texture=winter_ground_texture
			winter_ground_active=true
		if extension_atlas!=null and extension_original!=null:
			if extension_winter==null:extension_winter=_make_winter_ground(extension_original,false)
			if extension_winter!=null:extension_atlas.texture=extension_winter
	else:
		ground_atlas_source.texture=original_ground_texture
		if extension_atlas!=null and extension_original!=null:extension_atlas.texture=extension_original
		winter_ground_active=false

func _clear_snow()->void:
	for patch in snow_patches:
		if is_instance_valid(patch):
			if is_instance_valid(patch.get_parent()):patch.get_parent().remove_child(patch)
			patch.queue_free()
	snow_patches.clear()

func _build_snow()->void:
	_clear_snow()
	if season_id!="winter" or not is_instance_valid(ground_overlay):return
	var tex:=_texture("snow_patch")
	if tex==null:return
	var variants:Array[Texture2D]=[tex]
	for id in ["snow_patch_1","snow_patch_2","snow_patch_3"]:
		var alternative:=_texture(id)
		if alternative!=null:variants.append(alternative)
	var points:Array=SNOW_POINTS.get(map_id,[])
	for i in points.size():
		# An asymmetric second small drift at alternate safe points gives the
		# winter ground more visible snow coverage without touching physics.
		var count:=2 if i%2==0 else 1
		for j in count:
			var s:=Sprite2D.new()
			s.name="SnowPatch_%d_%d"%[i,j]
			s.texture=variants[(i+j)%variants.size()]
			s.position=points[i]+(Vector2(11,-7) if j==1 else Vector2.ZERO)
			var scale_value:=.84+float(posmod(i*17,5))*.10
			if j==1:scale_value*=.65
			s.scale=Vector2(scale_value,scale_value)
			s.modulate=Color(.98,1.0,1.0,.92)
			s.flip_h=(i+j)%2==1
			ground_overlay.add_child(s)
			snow_patches.append(s)

func _clear_particles()->void:
	for particle in particle_sprites:
		if is_instance_valid(particle):
			if is_instance_valid(particle.get_parent()):particle.get_parent().remove_child(particle)
			particle.queue_free()
	particle_sprites.clear()
	particle_kinds.clear()
	_velocities.clear()
	_phase.clear()

func _append_particles(kind:String,count:int,velocity:Vector2,sprite_scale:float,opacity:float,salt:int)->void:
	var tex:=_texture(kind)
	if tex==null:return
	for i in count:
		var s:=Sprite2D.new()
		s.name="Weather_"+kind+"_%d"%i
		s.texture=tex
		s.position=Vector2(float(posmod(i*83+salt*67,640)),float(posmod(i*47+salt*53,360)))
		var factor:=sprite_scale*(.84+float(posmod(i*7,5))*.08)
		s.scale=Vector2(factor,factor)
		s.modulate=Color(1,1,1,opacity)
		s.z_index=4
		if kind=="rain_drop":s.rotation=-.13
		screen_fx.add_child(s)
		particle_sprites.append(s)
		particle_kinds.append(kind)
		_velocities.append(velocity*(.78+float(posmod(i*11,7))*.07))
		_phase.append(float(i)*1.49+salt)

func _build_particles()->void:
	_clear_particles()
	if season_id=="spring":_append_particles("spring_petal",9,Vector2(11,18),.52,.82,1)
	elif season_id=="autumn":_append_particles("autumn_leaf",17,Vector2(17,27),.60,.86,2)
	if weather_id=="rain":_append_particles("rain_drop",66,Vector2(-29,188),.82,.86,3)
	elif weather_id=="snow":_append_particles("snowflake",36,Vector2(9,23),.58,.86,4)

func _update_tints()->void:
	if not is_instance_valid(season_tint):return
	match season_id:
		"spring":season_tint.color=Color(1.0,.90,.95,.025)
		"summer":season_tint.color=Color(.29,.62,.27,.055)
		"autumn":season_tint.color=Color(1.0,.63,.27,.085)
		"winter":season_tint.color=Color(.75,.88,1.0,.105)
		_:season_tint.color=Color.TRANSPARENT
	match weather_id:
		"rain":weather_tint.color=Color(.33,.46,.67,.09)
		"cloud":weather_tint.color=Color(.45,.47,.54,.075)
		"snow":weather_tint.color=Color(.84,.91,1.0,.06)
		_:weather_tint.color=Color.TRANSPARENT

func _refresh_calendar()->void:
	if not _initialized or not is_inside_tree() or Game.current_map!=map_id:return
	var info:Dictionary=Game.calendar_info()
	var new_season:String=info.get("season","spring")
	var new_weather:String=info.get("weather",Game.weather_id)
	var season_changed:=new_season!=season_id
	var weather_changed:=new_weather!=weather_id
	season_id=new_season
	weather_id=new_weather
	if map_id not in OUTDOOR:return
	if season_changed:
		_apply_tree_variants()
		_apply_winter_ground()
		_build_snow()
	if season_changed or weather_changed:
		_build_particles()
		_update_tints()

func _on_day(_day:int)->void:
	_refresh_calendar()

func _process(delta:float)->void:
	if not _initialized or map_id not in OUTDOOR or Game.current_map!=map_id or not Game.active_game or Game.world_frozen:return
	_clock+=delta
	for i in particle_sprites.size():
		var s:=particle_sprites[i]
		var kind:=particle_kinds[i]
		var v:=_velocities[i]
		if kind!="rain_drop":
			v.x+=cos(_clock*1.5+_phase[i])*7.0
			s.rotation+=delta*.55 if kind=="autumn_leaf" else delta*.21
		var p:=s.position+v*delta
		# Wrap independently, retaining low-density movement even outside camera edges.
		p.x=fposmod(p.x+12,664)-12
		p.y=fposmod(p.y+16,392)-16
		s.position=p

func _exit_tree()->void:
	if _connected:
		if Game.changed.is_connected(_refresh_calendar):Game.changed.disconnect(_refresh_calendar)
		if Game.day_started.is_connected(_on_day):Game.day_started.disconnect(_on_day)
		if Game.loaded.is_connected(_refresh_calendar):Game.loaded.disconnect(_refresh_calendar)
		_connected=false
	# Ground patches are children of the world for proper occlusion. Remove them
	# if the parent survives; otherwise its own lifecycle safely frees them.
	for sprite in original_textures:
		if is_instance_valid(sprite):sprite.texture=original_textures[sprite]
	for sprite in _legacy_petals:
		if is_instance_valid(sprite):sprite.visible=true
	if ground_atlas_source!=null and original_ground_texture!=null:
		ground_atlas_source.texture=original_ground_texture
		if extension_atlas!=null and extension_original!=null:extension_atlas.texture=extension_original
		winter_ground_active=false
	if is_instance_valid(ground_overlay):
		if is_instance_valid(ground_overlay.get_parent()):
			ground_overlay.get_parent().remove_child(ground_overlay)
		ground_overlay.queue_free()
	ground_overlay=null
