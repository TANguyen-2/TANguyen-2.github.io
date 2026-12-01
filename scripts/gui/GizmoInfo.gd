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
