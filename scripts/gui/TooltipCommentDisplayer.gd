extends Node
class_name TooltipCommentDisplayer


@export_multiline(&"monospace")
var default_text: String = (
"""As I have said before,

You can Explore my work by
Pressing any of the Buttons here.

And receive my unsolicited opinions on them, too, of course~"""
)


@export var default_portrait: Texture2D


## The label to display the tooltip/text
## associated with the relevant item.
@export var label: RichTextLabel
## Optional sprite to display the sprite
## associated with the relevant item.
@export var portrait: TextureRect


## The currently selected [ProjectCategoryInfo].
var selected_category: ProjectCategoryInfo:
    set(value):
        if selected_category != value:
            selected_category = value
            update_display()
            pass
        pass

## The currently selected [ProjectItemInfo].
var selected_project: ProjectItemInfo:
    set(value):
        if selected_project != value:
            selected_project = value
            update_display()
            pass
        pass


## The currently focused
## [ProjectCategoryInfo] or
## [ProjectItemInfo] or
## [GizmoInfo].
var focused_item: Resource:
    set(value):
        if focused_item != value:
            focused_item = value
            if not hovered_item:
                update_display()
                pass
            pass
        pass

## The [Control] associated
## with the [member focused_item].
var focused_item_control: Control


## The currently hovered
## [ProjectCategoryInfo] or
## [ProjectItemInfo] or
## [GizmoInfo].
var hovered_item: Resource:
    set(value):
        if hovered_item != value:
            hovered_item = value
            update_display()
            pass
        pass

## The [Control] associated
## with the [member hovered_item].
var hovered_item_control: Control

## The number of seconds to wait before clearing the
## [member hovered_item] once
## the [member hovered_item_control] is no longer hovered.
@export var hovered_item_clear_delay: float = 0.25
var hovered_item_unhovered_time: float = 0


@export var text_fade_start_offset_ratio: = Vector2(0, -1)
@export var text_fade_in_duration: float = 0.25
var text_fade_in_tween: Tween = null


func update_display() -> void:
    var old_text: String = label.text
    if hovered_item:
        label.text = hovered_item.tooltip
        portrait.texture = hovered_item.tooltip_texture
        pass
    elif focused_item:
        label.text = focused_item.tooltip
        portrait.texture = focused_item.tooltip_texture
        pass
    elif selected_project:
        label.text = selected_project.comment
        portrait.texture = selected_project.comment_texture
        pass
    elif selected_category:
        label.text = selected_category.comment
        portrait.texture = selected_category.comment_texture
        pass
    else:
        label.text = default_text
        portrait.texture = default_portrait
        pass
    
    if old_text != label.text:
        if text_fade_in_tween:
            text_fade_in_tween.kill()
            pass
        label.offset_transform_position_ratio = (
            text_fade_start_offset_ratio
        )
        text_fade_in_tween = create_tween()
        text_fade_in_tween.tween_property(
            label, "offset_transform_position_ratio",
            Vector2.ZERO, text_fade_in_duration
        ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
        text_fade_in_tween.play()
        pass
    pass



func on_category_hovered(
    category_button: ProjectCategoryButton,
    category_info: ProjectCategoryInfo
) -> void:
    # Remove the focused gizmo if a Category button is hovered.
    if focused_item is GizmoInfo:
        focused_item = null
        focused_item_control = null
        pass
    if (
        selected_category == null or
        category_info != selected_category
    ):
        hovered_item = category_info
        hovered_item_control = category_button
        hovered_item_unhovered_time = 0
        pass
    else:
        hovered_item = null
        hovered_item_control = null
        pass
    pass


func on_category_focused(
    category_button: ProjectCategoryButton,
    category_info: ProjectCategoryInfo
) -> void:
    # Remove the hovered gizmo if a Category button is focused.
    if hovered_item is GizmoInfo:
        hovered_item = null
        hovered_item_control = null
        pass
    if (
        selected_category == null or
        category_info != selected_category
    ):
        focused_item = category_info
        focused_item_control = category_button
        pass
    else:
        focused_item = null
        focused_item_control = null
        pass
    pass


func on_category_pressed(
    _category_button: ProjectCategoryButton,
    category_info: ProjectCategoryInfo
) -> void:
    focused_item = null
    focused_item_control = null
    hovered_item = null
    hovered_item_control = null
    selected_category = category_info
    pass


func on_project_hovered(
    project_button: ProjectItemButton,
    project_info: ProjectItemInfo
) -> void:
    # Remove the focused gizmo if a Project button is hovered.
    if focused_item is GizmoInfo:
        focused_item = null
        focused_item_control = null
        pass
    if (
        selected_project == null or
        project_info != selected_project
    ):
        hovered_item = project_info
        hovered_item_control = project_button
        hovered_item_unhovered_time = 0
        pass
    else:
        hovered_item = null
        hovered_item_control = null
        pass
    pass


func on_project_focused(
    project_button: ProjectItemButton,
    project_info: ProjectItemInfo
) -> void:
    # Remove the hovered gizmo if a Project button is focused.
    if hovered_item is GizmoInfo:
        hovered_item = null
        hovered_item_control = null
        pass
    if (
        selected_project == null or
        project_info != selected_project
    ):
        focused_item = project_info
        focused_item_control = project_button
        pass
    else:
        focused_item = null
        focused_item_control = null
        pass
    pass


func on_project_pressed(
    _project_button: ProjectItemButton,
    project_info: ProjectItemInfo
) -> void:
    focused_item = null
    focused_item_control = null
    hovered_item = null
    hovered_item_control = null
    selected_project = project_info
    pass


func on_gizmo_hovered(
    gizmo_button: GizmoButton,
    gizmo_info: GizmoInfo
) -> void:
    hovered_item = gizmo_info
    hovered_item_control = gizmo_button
    hovered_item_unhovered_time = 0
    pass


func on_gizmo_focused(
    gizmo_button: GizmoButton,
    gizmo_info: GizmoInfo
) -> void:
    focused_item = gizmo_info
    focused_item_control = gizmo_button
    pass


func clear_selected_category() -> void:
    selected_category = null
    pass

func clear_selected_project() -> void:
    selected_project = null
    pass


func _process(delta: float) -> void:
    # Clear the focused item if it no longer has focus.
    if focused_item and not focused_item_control.has_focus():
        focused_item = null
        focused_item_control = null
        pass
    # Clear the hovered item if it is no longer hovered by mouse
    # for a certain period of time.
    if hovered_item:
        if (
            not Rect2(
                Vector2.ZERO, hovered_item_control.size
            ).has_point(
                hovered_item_control.
                get_local_mouse_position()
            )
        ):
            hovered_item_unhovered_time += delta
            if (
                hovered_item_unhovered_time >=
                hovered_item_clear_delay
            ):
                hovered_item = null
                hovered_item_control = null
                pass
            pass
        else:
            hovered_item_unhovered_time = 0
            pass
        pass
    pass
