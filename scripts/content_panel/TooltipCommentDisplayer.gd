extends Node
class_name TooltipCommentDisplayer


@export_multiline(&"monospace")
var default_text: String = (
"""As I have said before,

You can Explore my work by
Pressing any of the Buttons here.

And receive my unsolicited opinions on them, too, of course~"""
)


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
            if not (
                selected_project or
                focused_item or hovered_item
            ):
                update_display()
            pass
        pass

## The currently selected [ProjectItemInfo].
var selected_project: ProjectItemInfo:
    set(value):
        if selected_project != value:
            selected_project = value
            if not (
                focused_item or hovered_item
            ):
                update_display()
                pass
            pass
        pass


## The currently focused
## [ProjectCategoryInfo] or [ProjectItemInfo].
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
## [ProjectCategoryInfo] or [ProjectItemInfo].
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



func update_display() -> void:
    if hovered_item:
        label.text = hovered_item.tooltip
        pass
    elif focused_item:
        label.text = focused_item.tooltip
        pass
    elif selected_project:
        label.text = selected_project.comment
        pass
    elif selected_category:
        label.text = selected_category.comment
        pass
    else:
        label.text = default_text
        pass
    pass



func on_category_hovered(
    category_button: ProjectCategoryButton,
    category_info: ProjectCategoryInfo
) -> void:
    if (
        selected_category == null or
        category_info != selected_category
    ):
        hovered_item = category_info
        hovered_item_control = category_button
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
    if (
        selected_project == null or
        focused_item != selected_project
    ):
        hovered_item = project_info
        hovered_item_control = project_button
        pass
    else:
        print('a')
        hovered_item = null
        hovered_item_control = null
        pass
    pass


func on_project_focused(
    project_button: ProjectItemButton,
    project_info: ProjectItemInfo
) -> void:
    if (
        selected_project == null or
        focused_item != selected_project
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


func clear_selected_project() -> void:
    selected_project = null
    pass

func clear_selected_category() -> void:
    selected_category = null
    pass


func _input(event: InputEvent) -> void:
    # Clear the hovered item if it is no longer hovered by mouse.
    if event is InputEventMouseMotion:
        if hovered_item:
            if (
                not Rect2(
                    Vector2.ZERO, hovered_item_control.size
                ).has_point(
                    hovered_item_control.
                    get_local_mouse_position()
                )
            ):
                hovered_item = null
                hovered_item_control = null
                pass
            pass
        pass
    pass


func _process(_delta: float) -> void:
    # Clear the focused item if it no longer has focus.
    if focused_item and not focused_item_control.has_focus():
        focused_item = null
        focused_item_control = null
        pass
    pass
