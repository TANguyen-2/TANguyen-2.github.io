@tool
extends Resource
class_name ProjectCategoryInfo


@export var category_name: StringName = &"":
    set(value):
        if category_name != value:
            category_name = value
            emit_changed()
            pass
        pass

@export var projects: Array[ProjectItemInfo] = []:
    set(value):
        if projects != value:
            projects = value
            emit_changed()
            pass
        pass

## Text displayed when the item is hovered, focused,
## or pressed down on (but not selected).
@export_multiline(&"monospace") var tooltip: String = &"":
    set(value):
        if tooltip != value:
            tooltip = value
            emit_changed()
            pass

## Text displayed when the item is selected.
@export_multiline(&"monospace") var comment: String = &"":
    set(value):
        if comment != value:
            comment = value
            emit_changed()
            pass