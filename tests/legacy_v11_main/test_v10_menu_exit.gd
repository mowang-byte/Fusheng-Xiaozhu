# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
func _initialize()->void:call_deferred("_run")
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
func _run()->void:
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await create_timer(.2,true).timeout
    var b:=_button(main.menu_root,"退出")
    if b==null:quit(1);return
    print("TITLE EXIT BUTTON clicked")
    b.pressed.emit()
