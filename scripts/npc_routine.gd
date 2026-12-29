extends Node2D
## Visible residents walk to data-driven time/weather schedule anchors. A
## conservative 16px navigation grid uses actual world solid rectangles; feet
## use CharacterBody2D collision_mask=1, but residents never block the player.
const ART:="res://assets/v13_actors/"
const STEP:=16.0
const SPEED:=44.0
var world:Node2D
var map_id:String
var actors:Dictionary={}
var sprites:Dictionary={}
var entries:Array[Dictionary]=[]
var blocks:Array[Rect2]=[]
var bounds:Rect2
var grid:AStarGrid2D
var schedules:Dictionary={}
var _minute:=-1
var _weather:=""
var _legacy_assets:Dictionary={"lin":"res://assets/v03_npcs/lin.png","lu":"res://assets/v03_npcs/lu.png","yue":"res://assets/v03_npcs/yue.png","storyteller":"res://assets/v09_actors/storyteller.png"}
func configure(owner_world:Node2D,id:String,ids:Array[String],fallback:Dictionary,obstacles:Array[Rect2],map_bounds:Rect2)->void:
	world=owner_world
	map_id=id
	blocks.assign(obstacles)
	bounds=map_bounds
	name="ResidentRoutine"
	for npc_id in ids:
		var status:Dictionary=Game.npc_schedule(npc_id) if Game.has_method("npc_schedule") else {}
		var point:Vector2=status.get("position",fallback.get(npc_id,Vector2(320,480)))
		var npc_name:String=str(status.get("name",npc_id))
		if not _safe(point):point=fallback.get(npc_id,Vector2(320,480))
		_make_actor(npc_id,npc_name,point)
		schedules[npc_id]=status
		var here:bool=str(status.get("map",map_id))==map_id
		actors[npc_id].body.visible=here
		actors[npc_id].entry.available=here
	_minute=Game.minute
	_weather=Game.weather_id

func _make_actor(id:String,npc_name:String,pos:Vector2)->void:
	var body:=CharacterBody2D.new()
	body.name="NPC_"+id
	body.position=pos
	body.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	body.collision_layer=0
	body.collision_mask=1
	var shape:=CapsuleShape2D.new()
	shape.radius=5
	shape.height=12
	var col:=CollisionShape2D.new()
	col.shape=shape
	col.position=Vector2(0,-4)
	body.add_child(col)
	var sprite:=AnimatedSprite2D.new()
	sprite.centered=false
	sprite.offset=Vector2(-32,-59)
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	var path:=ART+id+".png"
	var sheet:Texture2D=load(path) as Texture2D if ResourceLoader.exists(path) else load(_legacy_assets.get(id,"res://assets/actors/player.png")) as Texture2D
	var full:bool=sheet.get_width()>=384 and sheet.get_height()>=256
	var rows:Array[String]=["down","left","right","up"]
	for r in 4:
		for action in ["idle","walk"]:
			var key:String=action+"_"+rows[r]
			frames.add_animation(key)
			frames.set_animation_speed(key,7.0 if action=="walk" else 2.4)
			var cols:Array=[2,3,4,5] if action=="walk" and full else [0,1]
			for c in cols:
				var atlas:=AtlasTexture.new()
				atlas.atlas=sheet
				atlas.region=Rect2(c*64,(r if full else 0)*64,64,64)
				frames.add_frame(key,atlas)
	sprite.sprite_frames=frames
	sprite.play("idle_down")
	body.add_child(sprite)
	var label:=Label.new()
	label.text=npc_name
	label.add_theme_font_size_override("font_size",10)
	label.add_theme_color_override("font_color",Color("#fff0c5"))
	label.add_theme_color_override("font_outline_color",Color("#4d3724"))
	label.add_theme_constant_override("outline_size",3)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.position=Vector2(-40,4)
	label.size=Vector2(80,14)
	label.z_index=2
	body.add_child(label)
	world.sorted.add_child(body)
	var entry:Dictionary={"id":id,"pos":pos,"label":"E  听说书人讲故事" if id=="storyteller" else "E  与%s交谈"%npc_name,"reach":36.0 if id=="storyteller" else 45.0}
	entries.append(entry)
	actors[id]={"body":body,"sprite":sprite,"entry":entry,"target":pos,"route":[],"direction":"down","blocked":0.0}
	sprites[id]=sprite

func _safe(pos:Vector2)->bool:
	if not bounds.grow(-8).has_point(pos):return false
	for rect in blocks:
		if rect.grow(6).has_point(pos-Vector2(0,4)):return false
	return true
func _clear_line(a:Vector2,b:Vector2)->bool:
	var n:=maxi(1,ceili(a.distance_to(b)/7.0))
	for i in range(n+1):
		if not _safe(a.lerp(b,float(i)/float(n))):return false
	return true
func _build_grid()->void:
	if grid!=null:return
	grid=AStarGrid2D.new()
	var min_cell:=Vector2i(floori(bounds.position.x/STEP),floori(bounds.position.y/STEP))
	var extent:=Vector2i(ceili(bounds.size.x/STEP),ceili(bounds.size.y/STEP))
	grid.region=Rect2i(min_cell,extent)
	grid.cell_size=Vector2(STEP,STEP)
	grid.offset=Vector2(STEP*.5,STEP*.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for rect in blocks:
		var expanded:=rect.grow(10)
		var first:=Vector2i(floori(expanded.position.x/STEP),floori(expanded.position.y/STEP))
		var last:=Vector2i(floori(expanded.end.x/STEP),floori(expanded.end.y/STEP))
		for y in range(first.y,last.y+1):
			for x in range(first.x,last.x+1):
				var cell:=Vector2i(x,y)
				if grid.region.has_point(cell) and not _safe(Vector2(cell)*STEP+Vector2(8,8)):
					grid.set_point_solid(cell,true)

func _cell_near(pos:Vector2)->Vector2i:
	var center:=Vector2i(floori(pos.x/STEP),floori(pos.y/STEP))
	var best:=center
	var cost:=INF
	for y in range(-2,3):
		for x in range(-2,3):
			var cell:=center+Vector2i(x,y)
			if not grid.region.has_point(cell) or grid.is_point_solid(cell):continue
			var point:=grid.get_point_position(cell)
			var d:=pos.distance_to(point)
			if d<cost and _clear_line(pos,point):
				best=cell
				cost=d
	return best

func _route(a:Vector2,b:Vector2)->Array:
	if _clear_line(a,b):return [b]
	_build_grid()
	var from:=_cell_near(a)
	var to:=_cell_near(b)
	if not grid.region.has_point(from) or not grid.region.has_point(to) or grid.is_point_solid(from) or grid.is_point_solid(to):return []
	var raw:=grid.get_point_path(from,to)
	if raw.is_empty():return []
	var path:Array=[]
	var anchor:=a
	var i:=0
	while i<raw.size():
		var far:=i
		for j in range(i,raw.size()):
			if _clear_line(anchor,raw[j]):far=j
			else:break
		path.append(raw[far])
		anchor=raw[far]
		i=far+1
	if _clear_line(anchor,b):path.append(b)
	return path

func _refresh_targets()->void:
	if not Game.has_method("npc_schedule"):return
	for id:String in actors:
		var status:Dictionary=Game.npc_schedule(id)
		schedules[id]=status
		var rec:Dictionary=actors[id]
		var body:CharacterBody2D=rec.body
		var here:bool=str(status.get("map",map_id))==map_id
		var was_here:bool=body.visible
		body.visible=here
		rec.entry.available=here
		if not here:
			rec.route=[]
			rec.sprite.pause()
			continue
		var target:Vector2=status.get("position",rec.target)
		if target==rec.target and was_here:continue
		rec.target=target
		rec.route=_route(body.position,target)
		rec.blocked=0.0

func advance(delta:float)->void:
	if Game.world_frozen or not Game.active_game or Game.current_map!=map_id:
		for sprite:AnimatedSprite2D in sprites.values():sprite.pause()
		return
	if Game.minute!=_minute or Game.weather_id!=_weather:
		_minute=Game.minute
		_weather=Game.weather_id
		_refresh_targets()
	for id:String in actors:
		var rec:Dictionary=actors[id]
		var body:CharacterBody2D=rec.body
		var sprite:AnimatedSprite2D=rec.sprite
		if not body.visible:continue
		var route:Array=rec.route
		if not route.is_empty():
			var point:Vector2=route[0]
			if body.position.distance_to(point)<2.0:
				route.pop_front()
			else:
				var diff:=point-body.position
				var axis:=diff.normalized()
				if absf(axis.x)>absf(axis.y):rec.direction="right" if axis.x>0 else "left"
				else:rec.direction="down" if axis.y>0 else "up"
				body.velocity=axis*minf(SPEED,diff.length()/maxf(delta,.001))
				body.move_and_slide()
				if body.get_real_velocity().length()<2.0:rec.blocked=float(rec.blocked)+delta
				else:rec.blocked=0.0
				if float(rec.blocked)>1.0:
					rec.route=_route(body.position,rec.target)
					rec.blocked=0.0
		else:body.velocity=Vector2.ZERO
		sprite.position=body.position.round()-body.position
		sprite.play(("walk_" if not rec.route.is_empty() and body.get_real_velocity().length()>2.0 else "idle_")+str(rec.direction))
		rec.entry.pos=body.position

func live_positions()->Dictionary:
	var result:Dictionary={}
	for id:String in actors:result[id]=actors[id].body.position
	return result
