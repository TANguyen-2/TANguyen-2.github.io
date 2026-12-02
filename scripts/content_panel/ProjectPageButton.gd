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
            # Ignore hover that is tied to other buttons.
            if Input.get_mouse_button_mask() == 0:
                get_tree().call_group(
                    report_group, &"on_page_hovered", self
                )
                pass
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
