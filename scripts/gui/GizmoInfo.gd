@tool
extends Resource
class_name GizmoInfo


## Text displayed when the item is hovered, or focused.
@export_multiline(&"monospace") var tooltip: String = &"":
    set(value):
        if tooltip != value:
            tooltip = value
            emit_changed()
            pass

@export var tooltip_texture: Texture:
    set(value):
        if tooltip_texture != value:
            tooltip_texture = value
            emit_changed()
            pass