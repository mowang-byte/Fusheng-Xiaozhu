extends Node2D
## V0.6 independent indoor shop. Inventory, employee and customer visuals
## mirror actual business state; only Game owns simulated sales and production.
signal request_trade
signal request_sleep
signal request_craft(station:String)
signal request_travel(map_id:String)
signal request_npc(npc_id:String)
signal request_coop(id:String)
signal request_business(tab:String)

const TILE:=32
const SIZE:=Vector2i(20,12)
const START:=Vector2(80,289)
const EXIT_POS:=Vector2(80,315)
const COUNTER_POS:=Vector2(214,184)
const WORKTABLE_POS:=Vector2(467,184)
const STAFF_POS:=Vector2(348,245)
const REACH:=45.0
const SPEED:=98.0
const ART:="res://assets/v06_world/"
const OLD:="res://assets/world/"
const ACTORS:="res://assets/actors/"
const STAFF_ART:="res://assets/v06_actors/"
const UI:="res://assets/ui/"
const STAFF_IDS:Array[String]=["afu","aning"]
const STAFF_NAMES:={"afu":"阿福","aning":"阿宁"}
const SALES_POS:Array[Vector2]=[Vector2(123,165),Vector2(298,165)]
const PRODUCTION_POS:Array[Vector2]=[Vector2(404,166),Vector2(531,169)]
const IDLE_POS:Array[Vector2]=[Vector2(292,272),Vector2(410,272)]
const STOCK_DISPLAY:Array[Vector2]=[Vector2(85,95),Vector2(111,95),Vector2(137,95),Vector2(309,95),Vector2(335,95),Vector2(361,95)]
const WAREHOUSE_DISPLAY:Array[Vector2]=[Vector2(530,240),Vector2(559,240),Vector2(586,240)]

var tiles:TileMapLayer
var sorted:Node2D
var underfoot:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var direction:="down"
var hint:Label
var state_label:Label
var warehouse_label:Label
var target_id:=""
var employee_nodes:Dictionary={}
var employee_sprites:Dictionary={}
var employee_labels:Dictionary={}
var employee_visual_state:Dictionary={}
var customer_node:Node2D
var customer_sprite:AnimatedSprite2D
var sale_feedback:Label
var sale_remaining:=0.0
var last_sale_total:=0
var last_sale_item:=""
var last_sale_price:=0
var stock_sprites:Dictionary={}
var warehouse_sprites:Dictionary={}
var visible_stock_count:=0
var visible_product_count:=0
var obstacles:Array[Rect2]=[]
var _textures:Dictionary={}
var _stock_icons:Array[Sprite2D]=[]
var _product_icons:Array[Sprite2D]=[]
var _targets:Array[Dictionary]=[]
var _seen_stock_signature:=""
var _seen_product_signature:=""

func _ready()->void:
	name="Shop"
	_build_ground()
	_build_interior()
	_build_player()
	_build_employees()
	_build_feedback()
	last_sale_total=int(Game.business.get("total_sales",0))
	Game.changed.connect(_refresh_business)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	Game.business_sale.connect(_on_sale)
	_on_loaded()

func _texture(name:String,dir:String=ART)->Texture2D:
	var path:=dir+name+".png"
	if _textures.has(path):return _textures[path]
	if ResourceLoader.exists(path):
		var t:=load(path) as Texture2D
		_textures[path]=t
		return t
	# Editor-only interim fallback; release visual tests require real assets.
	var image:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	image.fill(Color("#a17b50"))
	var t:=ImageTexture.create_from_image(image)
	_textures[path]=t
	return t

func _image(name:String)->Image:
	var im:=_texture(name).get_image()
	im.convert(Image.FORMAT_RGBA8)
	if im.get_size()!=Vector2i(TILE,TILE):im.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	return im

func _build_ground()->void:
	var atlas:=Image.create(SIZE.x*TILE,SIZE.y*TILE,false,Image.FORMAT_RGBA8)
	var floors:Array[Image]=[_image("shop_floor")]
	for name in ["shop_floor_1","shop_floor_2","shop_floor_3"]:
		if ResourceLoader.exists(ART+name+".png"):floors.append(_image(name))
	var wall:=_image("shop_wall")
	for y in SIZE.y:
		for x in SIZE.x:
			var im:=wall if y<3 or x==0 or x==19 else floors[posmod(x*11+y*7+x*y,floors.size())]
			atlas.blit_rect(im,Rect2i(0,0,TILE,TILE),Vector2i(x*TILE,y*TILE))
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in SIZE.y:
		for x in SIZE.x:source.create_tile(Vector2i(x,y))
	var tile_set:=TileSet.new()
	tile_set.tile_size=Vector2i(TILE,TILE)
	tile_set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="ShopFloorAndWalls"
	tiles.tile_set=tile_set
	add_child(tiles)
	for y in SIZE.y:
		for x in SIZE.x:
			var cell:=Vector2i(x,y)
			tiles.set_cell(cell,0,cell)

func _sprite(name:String,foot:Vector2,parent:Node2D,scale_factor:Vector2=Vector2.ONE,dir:String=ART)->Sprite2D:
	var s:=Sprite2D.new()
	s.texture=_texture(name,dir)
	s.centered=false
	s.offset=Vector2(-s.texture.get_width()/2.0,-s.texture.get_height())
	s.position=foot
	s.scale=scale_factor
	parent.add_child(s)
	return s

func _block(rect:Rect2,save_check:bool=true)->void:
	var body:=StaticBody2D.new()
	body.position=rect.get_center()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	var col:=CollisionShape2D.new()
	col.shape=shape
	body.add_child(col)
	add_child(body)
	if save_check:obstacles.append(rect)

func _label(font_size:int=11)->Label:
	var l:=Label.new()
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",Color("#fff1d0"))
	l.add_theme_color_override("font_outline_color",Color("#493421"))
	l.add_theme_constant_override("outline_size",4)
	return l

func _build_interior()->void:
	underfoot=Node2D.new()
	underfoot.name="ShopUnderfoot"
	add_child(underfoot)
	sorted=Node2D.new()
	sorted.name="ShopFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)
	# Back wall and narrow room edges are physically solid.
	_block(Rect2(0,0,640,88),false)
	_block(Rect2(0,88,28,250),false)
	_block(Rect2(612,88,28,250),false)
	_block(Rect2(0,338,640,22),false)
	# Windows and warm lantern fixtures independent from the wall tile.
	for p in [Vector2(109,90),Vector2(292,90),Vector2(472,90),Vector2(580,90)]:
		_sprite("shop_window",p,underfoot,Vector2(1.08,1.08))
	for p in [Vector2(62,117),Vector2(274,114),Vector2(389,114),Vector2(592,115)]:
		_sprite("shop_lantern",p,sorted,Vector2(.80,.80))
	# Separate woven mats at the door and central aisles. Never collide.
	_sprite("shop_mat",Vector2(80,313),underfoot,Vector2(1.0,1.0))
	_sprite("shop_mat",Vector2(216,238),underfoot,Vector2(1.25,1.0))
	_sprite("shop_mat",Vector2(467,231),underfoot,Vector2(.95,.85))
	_sprite("shop_exit",Vector2(20,324),sorted,Vector2(.96,.96))
	_block(Rect2(46,311,9,12))
	_sprite("shop_sign",Vector2(120,315),sorted,Vector2(.74,.74))
	_targets.append({"id":"exit","pos":EXIT_POS,"label":"E  返回村庄"})
	# Shelves stand behind the two fixtures. Solid bases match footprint.
	for p in [Vector2(111,128),Vector2(335,128),Vector2(550,134)]:
		_sprite("shop_shelf",p,sorted)
		_block(Rect2(p-Vector2(39,22),Vector2(78,20)))
	# Counter has a broad customer-facing aisle; worker positions stay outside it.
	_sprite("shop_counter",Vector2(215,166),sorted)
	_block(Rect2(141,140,148,26))
	_sprite("shop_cashbox",Vector2(246,141),sorted,Vector2(.73,.73))
	_targets.append({"id":"counter","pos":COUNTER_POS,"tab":"shop","label":"E  营业与库存"})
	_sprite("shop_worktable",Vector2(469,166),sorted)
	_block(Rect2(425,139,90,27))
	_targets.append({"id":"worktable","pos":WORKTABLE_POS,"tab":"production","label":"E  工坊生产"})
	# Staff noticeboard and warehouse. Preserve a broad central passage.
	_sprite("shop_ledger",Vector2(348,245),sorted)
	_block(Rect2(335,237,26,8))
	_targets.append({"id":"staff","pos":STAFF_POS,"tab":"staff","label":"E  招工与派岗"})
	for p in [Vector2(526,270),Vector2(560,270),Vector2(590,270)]:
		_sprite("crate",p,sorted,Vector2(.86,.86),OLD)
		_block(Rect2(p-Vector2(14,18),Vector2(28,17)))
	for p in [Vector2(55,183),Vector2(586,177),Vector2(580,321)]:
		_sprite("barrel",p,sorted,Vector2(.68,.68),OLD)
		_block(Rect2(p-Vector2(8,11),Vector2(16,10)))
	_sprite("jar",Vector2(55,296),sorted,Vector2(.70,.70),OLD)
	_sprite("shop_goods",Vector2(519,134),sorted,Vector2(.83,.83))
	# Live item icons use independent existing inventory art; no baked phantom inventory.
	for p in STOCK_DISPLAY:
		var icon:=Sprite2D.new()
		icon.position=p
		icon.scale=Vector2(.52,.52)
		icon.z_index=2
		icon.hide()
		add_child(icon)
		_stock_icons.append(icon)
	for p in WAREHOUSE_DISPLAY:
		var icon:=Sprite2D.new()
		icon.position=p
		icon.scale=Vector2(.58,.58)
		icon.z_index=2
		icon.hide()
		add_child(icon)
		_product_icons.append(icon)

func _build_player()->void:
	player=CharacterBody2D.new()
	player.name="Player"
	player.position=START
	player.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	var col:=CollisionShape2D.new()
	var shape:=CapsuleShape2D.new()
	shape.radius=6
	shape.height=13
	col.shape=shape
	col.position=Vector2(0,-4)
	player.add_child(col)
	player_sprite=AnimatedSprite2D.new()
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	var sheet:=_texture("player",ACTORS)
	var rows:Array[String]=["down","left","right","up"]
	for y in rows.size():
		for action:String in ["idle","walk"]:
			var anim:=action+"_"+rows[y]
			frames.add_animation(anim)
			frames.set_animation_speed(anim,9.0 if action=="walk" else 3.0)
			var cols:Array=[0,1] if action=="idle" else [2,3,4,5]
			for x in cols:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(x*64,y*64,64,64)
				frames.add_frame(anim,tex)
	player_sprite.sprite_frames=frames
	player_sprite.centered=false
	player_sprite.offset=Vector2(-32,-59)
	player_sprite.play("idle_down")
	player.add_child(player_sprite)
	sorted.add_child(player)
	var cam:=Camera2D.new()
	cam.limit_left=0
	cam.limit_top=0
	cam.limit_right=640
	cam.limit_bottom=360
	cam.enabled=true
	player.add_child(cam)

func _actor(id:String,node:Node2D)->AnimatedSprite2D:
	var anim:=AnimatedSprite2D.new()
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle",2.7)
	var sheet:=_texture(id,STAFF_ART)
	for i in 2:
		var tex:=AtlasTexture.new()
		tex.atlas=sheet
		tex.region=Rect2(i*64,0,64,64)
		frames.add_frame("idle",tex)
	anim.sprite_frames=frames
	anim.centered=false
	anim.offset=Vector2(-32,-59)
	anim.play("idle")
	node.add_child(anim)
	return anim

func _build_employees()->void:
	for id:String in STAFF_IDS:
		var node:=Node2D.new()
		node.name="Employee_"+id
		var s:=_actor(id,node)
		var lbl:=_label(10)
		lbl.position=Vector2(-60,4)
		lbl.size=Vector2(120,14)
		lbl.z_index=3
		node.add_child(lbl)
		sorted.add_child(node)
		node.hide()
		employee_nodes[id]=node
		employee_sprites[id]=s
		employee_labels[id]=lbl
	customer_node=Node2D.new()
	customer_node.name="SaleCustomer"
	customer_node.position=Vector2(260,213)
	customer_sprite=_actor("customer",customer_node)
	sorted.add_child(customer_node)
	customer_node.hide()
	sale_feedback=_label(11)
	sale_feedback.position=Vector2(-75,-72)
	sale_feedback.size=Vector2(150,14)
	sale_feedback.add_theme_color_override("font_color",Color("#ffe7a4"))
	sale_feedback.z_index=4
	customer_node.add_child(sale_feedback)

func _build_feedback()->void:
	hint=_label()
	hint.z_index=6
	add_child(hint)
	state_label=_label(11)
	state_label.position=Vector2(137,174)
	state_label.size=Vector2(155,14)
	state_label.z_index=3
	add_child(state_label)
	warehouse_label=_label(10)
	warehouse_label.position=Vector2(495,276)
	warehouse_label.size=Vector2(110,14)
	warehouse_label.z_index=3
	add_child(warehouse_label)

func _refresh_icons(source:Dictionary,icons:Array[Sprite2D],dest:Dictionary)->int:
	dest.clear()
	var index:=0
	var total:=0
	for id:String in source:
		var count:=int(source[id])
		if count<=0:continue
		total+=count
		if index>=icons.size():continue
		var icon:=icons[index]
		icon.texture=_texture(id,UI)
		icon.show()
		dest[id]=icon
		index+=1
	for i in range(index,icons.size()):icons[i].hide()
	return total

func _refresh_business()->void:
	if not is_inside_tree() or Game.current_map!="shop":return
	var business:Dictionary=Game.business
	var owned:bool=business.get("owned",false)
	state_label.text="营业中" if owned and business.get("open",false) else ("已打烊" if owned else "未开业 · E 申领执照")
	var stock:Dictionary=business.get("stock",{})
	var warehouse:Dictionary=business.get("warehouse",{})
	var stock_signature:=JSON.stringify(stock)
	var product_signature:=JSON.stringify(warehouse)
	if stock_signature!=_seen_stock_signature:
		visible_stock_count=_refresh_icons(stock,_stock_icons,stock_sprites)
		_seen_stock_signature=stock_signature
	if product_signature!=_seen_product_signature:
		visible_product_count=_refresh_icons(warehouse,_product_icons,warehouse_sprites)
		_seen_product_signature=product_signature
	warehouse_label.text="仓储 · %d 件"%visible_product_count
	var workers:Dictionary=business.get("employees",{})
	var sales_index:=0
	var production_index:=0
	var idle_index:=0
	for id:String in STAFF_IDS:
		var node:Node2D=employee_nodes[id]
		var record:Dictionary=workers.get(id,{})
		var hired:bool=record.get("hired",false)
		node.visible=hired
		if not hired:
			employee_visual_state[id]="unhired"
			continue
		var role:String=record.get("role","idle")
		var paid:=int(record.get("paid_day",0))==Game.day
		var label_text:=str(STAFF_NAMES[id])
		if paid and role=="sales":
			node.position=SALES_POS[sales_index]
			sales_index+=1
			employee_visual_state[id]="sales"
			label_text+=" · 售货"
		elif paid and role=="production":
			node.position=PRODUCTION_POS[production_index]
			production_index+=1
			employee_visual_state[id]="production"
			label_text+=" · 生产"
		else:
			node.position=IDLE_POS[idle_index]
			idle_index+=1
			employee_visual_state[id]="idle" if role=="idle" else "unpaid"
			label_text+=" · 待命" if role=="idle" else " · 待付薪"
		employee_labels[id].text=label_text

func _on_sale(item_id:String,price:int)->void:
	# This signal is emitted ONLY by a committed Game sale. No timer creates
	# customer purchases; reentering an old sold state never fabricates a customer.
	if not is_inside_tree() or Game.current_map!="shop" or not Game.active_game:return
	last_sale_total=int(Game.business.get("total_sales",0))
	last_sale_item=item_id
	last_sale_price=price
	sale_feedback.text="%s  +%d 文"%[Game.item_name(item_id),price]
	customer_node.show()
	sale_remaining=3.0
	customer_sprite.play("idle")

func _on_day(_day:int)->void:
	_refresh_business()

func clamp_position(pos:Vector2)->Vector2:
	if pos.x<28 or pos.x>612 or pos.y<88 or pos.y>338:return START
	for rect in obstacles:
		if rect.has_point(pos):return START
	return pos

func _on_loaded()->void:
	if Game.current_map!="shop":return
	if player:
		player.position=clamp_position(Game.player_position)
		player.velocity=Vector2.ZERO
	last_sale_total=int(Game.business.get("total_sales",0))
	sale_remaining=0.0
	customer_node.hide()
	_refresh_business()

func _active()->bool:
	return Game.active_game and Game.current_map=="shop" and not Game.world_frozen

func _nearest()->Dictionary:
	var closest:Dictionary={}
	var distance:=REACH+.001
	for item in _targets:
		var d:=player.position.distance_to(item.pos)
		if d<=REACH and d<distance:
			closest=item
			distance=d
	return closest

func _update_hint()->void:
	var entry:=_nearest()
	if entry.is_empty():
		target_id=""
		hint.hide()
	else:
		target_id=entry.id
		hint.text=entry.label
		hint.reset_size()
		var p:=player.position+Vector2(-hint.size.x*.5,9)
		hint.position=Vector2(clampf(p.x,4,636-hint.size.x),clampf(p.y,75,309))
		hint.show()

func _interact(entry:Dictionary)->void:
	if not _active():return
	if entry.is_empty():
		Game.notice.emit("靠近柜台、工坊或招工牌后按 E。")
		return
	if player.position.distance_to(entry.pos)>REACH:
		Game.notice.emit("请走近一些。")
		return
	if entry.id=="exit":request_travel.emit("village")
	else:request_business.emit(str(entry.tab))

func _physics_process(delta:float)->void:
	if not Game.active_game or Game.current_map!="shop":return
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		for s:AnimatedSprite2D in employee_sprites.values():s.pause()
		customer_sprite.pause()
		hint.hide()
		return
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if absf(axis.x)>absf(axis.y):direction="right" if axis.x>0 else "left"
		else:direction="down" if axis.y>0 else "up"
	player.velocity=axis*SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"wood")
	player_sprite.position=player.position.round()-player.position
	Game.player_position=player.position
	player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	for s:AnimatedSprite2D in employee_sprites.values():s.play("idle")
	if sale_remaining>0.0:
		sale_remaining=maxf(0.0,sale_remaining-delta)
		customer_sprite.play("idle")
		if sale_remaining<=0.0:customer_node.hide()
	_update_hint()

func _unhandled_input(event:InputEvent)->void:
	if not _active():return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode==KEY_E:
			get_viewport().set_input_as_handled()
			_interact(_nearest())
		elif event.physical_keycode==KEY_F:
			get_viewport().set_input_as_handled()
			Game.notice.emit("店内暂无水井，返回家园补水。")
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		var p:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if player.position.distance_to(p)>REACH:
			Game.notice.emit("离得太远，走近一些。")
		elif Game.selected_item()=="bun":
			Game.eat_bun()
		elif Game.selected_item()=="fish":
			Game.notice.emit("生鱼不能直接吃，回家去灶台烹饪。")
		else:
			var entry:=_nearest()
			if not entry.is_empty() and p.distance_to(entry.pos)<24:_interact(entry)
			else:Game.notice.emit("靠近经营设施按 E。")
