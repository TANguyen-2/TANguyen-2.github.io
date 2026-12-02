@tool
extends Button
class_name ProjectItemButton


@export var info_res: ProjectItemInfo:
    set(value):
        if info_res != value:
            if info_res:
                info_res.changed.disconnect(update_display)
                pass
            info_res = value
            if info_res:
                info_res.changed.connect(update_display)
                pass
            update_display()
            pass
        pass


func bind(info: ProjectItemInfo) -> void:
    info_res = info
    pass


func update_display() -> void:
    if info_res:
        text = info_res.item_displayed_name
        if info_res is ProjectItemInfo:
            icon = load(info_res.icon_path)
            pass
        pass
    else:
        icon = null
        text = &""
        pass
    pass


## The group name to report pressed, focused, and hovered events to.
@export var report_group: StringName = &"ProjectItemListeners"


func _pressed() -> void:
    get_tree().call_group(
        report_group, &"on_project_pressed", self, info_res
    )
    pass


func _notification(what: int) -> void:
    match what:
        NOTIFICATION_MOUSE_ENTER_SELF:
            # Ignore hover that is tied to other buttons.
            if Input.get_mouse_button_mask() == 0:
                get_tree().call_group(
                    report_group, &"on_project_hovered", self, info_res
                )
                pass
            pass
        NOTIFICATION_FOCUS_ENTER:
            get_tree().call_group(
                report_group, &"on_project_focused", self, info_res
            )
            # Force render the focus stylebox.
            grab_focus()
            pass
        pass
    pass
