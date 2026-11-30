@tool
extends Button
class_name ProjectPageButton


## The group name to report pressed, focused, and hovered events to.
@export var report_group: StringName = &"ProjectPageListeners"


func _pressed() -> void:
    get_tree().call_group(
        report_group, &"on_page_pressed", self
    )
    pass


func _notification(what: int) -> void:
    match what:
        NOTIFICATION_MOUSE_ENTER_SELF:
            get_tree().call_group(
                report_group, &"on_page_hovered", self
            )
            pass
        NOTIFICATION_FOCUS_ENTER:
            get_tree().call_group(
                report_group, &"on_page_focused", self
            )
            # Force render the focus stylebox.
            grab_focus()
            pass
        pass
    pass
