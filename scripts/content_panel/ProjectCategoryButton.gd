extends Button
class_name ProjectCategoryButton


@export var info_res: ProjectCategoryInfo

## The group name to report pressed, focused, and hovered events to.
@export var report_group: StringName = &"ProjectCategoryListeners"


func _pressed() -> void:
    get_tree().call_group(
        report_group, &"on_category_pressed", self, info_res
    )
    pass


func _notification(what: int) -> void:
    match what:
        NOTIFICATION_MOUSE_ENTER_SELF:
            # Ignore hover that is tied to other buttons.
            if Input.get_mouse_button_mask() == 0:
                get_tree().call_group(
                    report_group, &"on_category_hovered", self, info_res
                )
                pass
            pass
        NOTIFICATION_FOCUS_ENTER:
            get_tree().call_group(
                report_group, &"on_category_focused", self, info_res
            )
            # Force render the focus stylebox.
            grab_focus()
            pass
        pass
    pass
