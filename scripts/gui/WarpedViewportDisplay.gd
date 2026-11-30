## Helper node to warp the position, relative, and velocity values
## of inputs based on the effects of a CRT shader,
## and propagate the change to a target viewport.
extends TextureRect
class_name WarpedViewportDisplay


@export var target_viewport: Viewport

@export_range(0, 90, 0.001, &"radians_as_degrees", &"degrees")
var curve_angle_span = deg_to_rad(30)


var has_mouse: bool = false:
    set(value):
        if has_mouse != value:
            has_mouse = value
            if has_mouse:
                target_viewport.notify_mouse_entered()
                pass
            else:
                target_viewport.notify_mouse_exited()
                pass
            set_process_unhandled_input(has_mouse)
            pass


## Helper method to warp the input based on a curvature angle
## [member curve_angle_span].
## This method assumes that
## the parent viewport and the [member target_viewport]
## shares the same rect on screen.
func warp_position(input_viewport_position: Vector2) -> Vector2:
    var viewport_rect: = get_viewport_rect()

    # Do not warp positions not in the viewport.
    if not viewport_rect.has_point(input_viewport_position):
        return input_viewport_position

    var viewport_size: = viewport_rect.size
    var viewport_norm_position: = (
        2 * input_viewport_position / viewport_size -
        Vector2(1, 1)
    )

    if (
        !is_equal_approx(viewport_norm_position.x, 0) or
        !is_equal_approx(viewport_norm_position.y, 0)
    ):
        viewport_norm_position = (
            viewport_norm_position.normalized() *
            asin(
                viewport_norm_position.length() *
                sin(curve_angle_span)
            ) / curve_angle_span
        );
        pass

    input_viewport_position = (
        (viewport_norm_position + Vector2(1, 1))
        * 0.5 * viewport_size
    )
    return input_viewport_position


## Handle mouse_enter and mouse_exited notifications
## for the [member target_viewport].
func _notification(what: int) -> void:
    match what:
        NOTIFICATION_MOUSE_ENTER_SELF:
            has_mouse = true
            pass
        NOTIFICATION_MOUSE_EXIT_SELF:
            has_mouse = false
            pass
        NOTIFICATION_VISIBILITY_CHANGED:
            has_mouse = (
                visible and
                get_rect().has_point(get_local_mouse_position())
            )
            pass
        pass
    pass


## Warp the input position and
## propagate the input to the [member target_viewport].
func _unhandled_input(event: InputEvent) -> void:
    # Only perform warping if the curve angle span is non-zero.
    if curve_angle_span != 0:
        if event is InputEventScreenDrag:
            var current_warped_position: = warp_position(
                event.position
            )
            # Warp relative by finding the warped previous position,
            # and subtracting it from the warped current position.
            event.relative = (
                current_warped_position -
                warp_position(event.position - event.relative)
            )
            event.position = current_warped_position
            pass
        elif event is InputEventScreenTouch:
            event.position = warp_position(event.position)
            pass
        elif event is InputEventMouse:
            if event is InputEventMouseMotion:
                var current_warped_position: = warp_position(
                    event.position
                )
                event.relative = (
                    current_warped_position -
                    warp_position(event.position - event.relative)
                )
                event.position = current_warped_position
                event.velocity = (
                    event.relative / get_process_delta_time()
                )
                pass
            else:
                event.position = warp_position(event.position)
                pass
            event.global_position = event.position
            pass
        elif event is InputEventGesture:
            event.position = warp_position(event.position)
            pass
        pass
    
    # Push to the target viewport.
    target_viewport.push_input(event, true)
    pass


## Set the shape of the cursor based on
## the [Control] it is hovering over
## in the [member target_viewport].
func _get_cursor_shape(_at_position: Vector2) -> int:
    if has_mouse:
        var hovered_control: Control = (
            target_viewport.gui_get_hovered_control()
        )
        if hovered_control:
            return hovered_control.get_cursor_shape(
                hovered_control.get_local_mouse_position()
            )
        pass 
    return mouse_default_cursor_shape


func _ready() -> void:
    set_process_unhandled_input(has_mouse)
    pass