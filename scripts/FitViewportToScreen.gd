@tool
extends SubViewport


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    get_window().size_changed.connect(update_size)
    update_size()
    pass # Replace with function body.


func update_size() -> void:
    size = get_window().size
    pass