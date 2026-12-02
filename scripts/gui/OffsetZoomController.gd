extends Node


class ScreenDragTouchData:
    extends RefCounted
    var viewport_position: Vector2 = Vector2.ZERO
    var time_since_last_drag: float = 0
    
    pass


@export var zoom_target: Control
@export var zoom_scroll_scale: float = 2
@export var move_scroll_scale: Vector2 = Vector2(-1000, 1000)

@export var stop_handled_input: bool = true


## Minimum change in the average distance
## from the touch gesture centroid required
## to be registered as a zoom gesture.
@export var min_drag_zoom_distance: float = 1
## Minimum change in the touch gesture centroid
## required to be registered as a move gesture.
@export var min_drag_move_distance: float = 2


## Clamp the position offset so that the zoomed rect
## caused by the offset transform values
## fully contain the original non-offsetted rect.
## [br]
## [b]Note:[/b] This method ignores offset rotations.
func clamp_zoomed_offset_position() -> void:
    # Get the offset transform pivot
    # in local space of the zoom_target.
    var true_pivot: Vector2 = (
        zoom_target.size * zoom_target.offset_transform_pivot_ratio +
        zoom_target.offset_transform_pivot
    )

    # Top Left
    # = Actual True Pivot Position + Actual Displacement from True Pivot to Top Left
    # = True Pivot + Offset Position + Actual Displacement from True Pivot to Top Left
    # = True Pivot + Offset Position + ((0, 0) - True Pivot) * Offset Scale
    # = Offset Position + True Pivot * (1 - Offset Scale)
    var top_left: Vector2 = (
        zoom_target.offset_transform_position +
        true_pivot * (Vector2(1, 1) - zoom_target.offset_transform_scale)
    )
    # Bottom Right
    # = Actual True Pivot Position + Actual Displacement from True Pivot to Bottom Right
    # = True Pivot + Offset Position + (Size - True Pivot) * Offset Scale
    var bottom_right: Vector2 = (
        zoom_target.offset_transform_position + true_pivot +
        (zoom_target.size - true_pivot) * zoom_target.offset_transform_scale
    )
    # Limit the Top Left to be no more than (0, 0),
    # then add the required fix to the Offset Position.
    zoom_target.offset_transform_position += top_left.min(Vector2.ZERO) - top_left
    # Limit the Bottom Right to be no more than Size,
    # then add the required fix to the Offset Position.
    zoom_target.offset_transform_position += bottom_right.max(zoom_target.size) - bottom_right
    pass

## Zoom the [member zoom_target] around a [param scale_pivot] point
## (expressed in local space, with offset transform).
## [br]
## The resulting scale operation should ensure that
## the [param scale_pivot] represents
## the same position in the parent's space.
func zoom_towards(scale_pivot: Vector2, scale_delta: float) -> void:
    var old_scale: float = zoom_target.offset_transform_scale.x
    var new_scale: float = max(1, old_scale * scale_delta)

    # Get the offset transform pivot
    # in local space of the zoom_target.
    var true_pivot: Vector2 = (
        zoom_target.size * zoom_target.offset_transform_pivot_ratio +
        zoom_target.offset_transform_pivot
    )
    # Represent the scale_pivot with respect to the true_pivot.
    scale_pivot -= true_pivot

    # Get the offset in the old local space
    # that would be caused by the scaling operation.
    var caused_offset: Vector2 = (
        scale_pivot *
        (new_scale / old_scale) -
        scale_pivot
    )

    # Move the offset position by
    # the opposite amount of the offset that would be caused
    # so that the scale_pivot in both local spaces align.
    # Since offset position is represented in the parent's local space,
    # the local transform must be applied to the offset vector.
    zoom_target.offset_transform_position = (
        zoom_target.offset_transform_position -
        zoom_target.get_transform().basis_xform(caused_offset)
    # Clamp the offset transform position
    # so that the full non-offsetted rect is
    # contained within the offsetted rect.
    )

    zoom_target.offset_transform_scale = Vector2(
        new_scale, new_scale
    )

    clamp_zoomed_offset_position()
    pass


func move_target(viewport_motion: Vector2) -> void:
    var zoom_target_parent_transform: = (
            zoom_target.get_parent() as CanvasItem
    )
    if zoom_target_parent_transform:
        zoom_target.offset_transform_position += (
            zoom_target_parent_transform.
            get_global_transform_with_canvas().
            basis_xform_inv(viewport_motion)
        )
        pass
    else:
        zoom_target.offset_transform_position += (
            viewport_motion
        )
        pass
    clamp_zoomed_offset_position()
    pass


var touch_viewport_positions: Dictionary[int, ScreenDragTouchData] = {}
var touch_centroid: Vector2 = Vector2.ZERO
var average_touch_centroid_distance: float = 0

var accumulated_scroll_zoom: float = 0
var accumulated_scroll_move: Vector2 = Vector2.ZERO


func calculate_touch_viewport_centroid() -> Vector2:
    if touch_viewport_positions.size() == 0:
        return Vector2.ZERO
    var centroid: Vector2 = Vector2.ZERO
    for touch_data in touch_viewport_positions.values():
        centroid += touch_data.viewport_position
        pass
    return centroid / touch_viewport_positions.size()

func calculate_average_touch_viewport_distance(
    from_viewport_point: Vector2
) -> float:
    if touch_viewport_positions.size() == 0: return 0
    var distance: float = 0
    for touch_data in touch_viewport_positions.values():
        distance += (
            from_viewport_point.distance_to(
                touch_data.viewport_position
            )
        )
        pass
    return distance / touch_viewport_positions.size()


func update_touch_data(touch_index: int, viewport_position) -> void:
    if touch_viewport_positions.has(touch_index):
        var touch_data: = touch_viewport_positions[touch_index]
        touch_data.time_since_last_drag = 0
        touch_data.viewport_position = viewport_position
        pass
    else:
        # Always ensure that there are only
        # at most 2 drags detected at all times.
        if touch_viewport_positions.size() >= 2:
            var touch_indices: = touch_viewport_positions.keys()
            # Attempt to remove the index that
            # has not been moved for the longest time,
            # since that may have been lifted without detection
            # (or kept there by mistake on the user's behalf).
            if (
                touch_viewport_positions[touch_indices[0]].
                time_since_last_drag >
                touch_viewport_positions[touch_indices[1]].
                time_since_last_drag
            ):
                touch_viewport_positions.erase(touch_indices[0])
                pass
            else:
                touch_viewport_positions.erase(
                    min(touch_indices[0], touch_indices[1])
                )
                pass
            pass
        var touch_data: = ScreenDragTouchData.new()
        touch_data.viewport_position = viewport_position
        touch_viewport_positions[touch_index] = touch_data
        # Immediately update
        # the touch_centroid and average_touch_centroid_distance
        # to avoid invalid values from being used during process calls.
        touch_centroid = calculate_touch_viewport_centroid()
        if (
            stop_handled_input and
            touch_viewport_positions.size() >= 2
        ):
            get_viewport().set_input_as_handled()
            pass
        average_touch_centroid_distance = (
            calculate_average_touch_viewport_distance(
                touch_centroid
            )
        )
        pass
    pass


func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        # Record touched positions.
        if event.is_pressed():
            update_touch_data(event.index, event.position)
            pass
        else:
            touch_viewport_positions.erase(event.index)
            # Immediately update
            # the touch_centroid and average_touch_centroid_distance
            # to avoid invalid values from being used during process calls.
            touch_centroid = calculate_touch_viewport_centroid()
            if (
                stop_handled_input and
                touch_viewport_positions.size() >= 2
            ):
                get_viewport().set_input_as_handled()
                pass
            average_touch_centroid_distance = (
                calculate_average_touch_viewport_distance(
                    touch_centroid
                )
            )
            pass
        pass
    if event is InputEventScreenDrag:
        # Update touched positions.
        # Since InputEventScreenDrag does not detect presses,
        # checking is_pressed() is not needed.
        update_touch_data(event.index, event.position)
        if (
            stop_handled_input and
            touch_viewport_positions.size() >= 2
        ):
            get_viewport().set_input_as_handled()
            pass
        pass
    elif event is InputEventMouseButton:
        if event.is_pressed():
            # Accumulate zoom inputs.
            if Input.is_key_pressed(KEY_CTRL):
                match (event.button_index):
                    MOUSE_BUTTON_WHEEL_UP:
                        accumulated_scroll_zoom += zoom_scroll_scale
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    MOUSE_BUTTON_WHEEL_DOWN:
                        accumulated_scroll_zoom -= zoom_scroll_scale
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    pass
                pass
            # Accumulate scroll inputs.
            if Input.is_key_pressed(KEY_SHIFT):
                match (event.button_index):
                    MOUSE_BUTTON_WHEEL_UP:
                        accumulated_scroll_move.y -= move_scroll_scale.y
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    MOUSE_BUTTON_WHEEL_DOWN:
                        accumulated_scroll_move.y += move_scroll_scale.y
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    MOUSE_BUTTON_WHEEL_LEFT:
                        accumulated_scroll_move.x -= move_scroll_scale.x
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    MOUSE_BUTTON_WHEEL_RIGHT:
                        accumulated_scroll_move.x += move_scroll_scale.x
                        if stop_handled_input:
                            get_viewport().set_input_as_handled()
                            pass
                        pass
                    pass
                pass
            
            # Prevent propagation caused by
            # touch inputs being re-interpreted as mouse.
            if (
                stop_handled_input and
                touch_viewport_positions.size() >= 2
            ):
                get_viewport().set_input_as_handled()
                pass
            pass
        pass
    elif event is InputEventMouseMotion:
        # Prevent propagation caused by
        # touch inputs being re-interpreted as mouse.
        if (
            stop_handled_input and
            touch_viewport_positions.size() >= 2
        ):
            get_viewport().set_input_as_handled()
            pass
        pass
    pass


func _process(delta: float) -> void:
    # Handle touch move and zoom.
    var new_centroid: Vector2 = (
        calculate_touch_viewport_centroid()
    )
    var new_average_distance: float = (
        calculate_average_touch_viewport_distance(
            new_centroid
        )
    )
    if touch_viewport_positions.size() >= 2:
        var motion: Vector2 = new_centroid - touch_centroid
        if motion.length_squared() >= (
            min_drag_move_distance * min_drag_move_distance
        ):
            move_target(motion)
            pass
        if average_touch_centroid_distance > 0:
            var distance_delta: float = abs(
                new_average_distance - average_touch_centroid_distance
            )
            if distance_delta >= min_drag_zoom_distance:
                var scale_delta: float = (
                    new_average_distance /
                    average_touch_centroid_distance
                )
                if !is_equal_approx(scale_delta, 1):
                    zoom_towards(
                        # Convert centroid position
                        # from viewport to local space.
                        zoom_target.
                        get_global_transform_with_canvas().
                        affine_inverse() * new_centroid,
                        scale_delta
                    )
                    pass
                pass
            pass
        pass
    touch_centroid = new_centroid
    average_touch_centroid_distance = new_average_distance
    
    # Handle scroll move and zoom.
    if !accumulated_scroll_move.is_equal_approx(Vector2.ZERO):
        move_target(accumulated_scroll_move * delta)
        accumulated_scroll_move = Vector2.ZERO
        pass
    if !is_equal_approx(accumulated_scroll_zoom, 0):
        zoom_towards(
            zoom_target.get_local_mouse_position(),
            1 + accumulated_scroll_zoom * delta
        )
        accumulated_scroll_zoom = 0
        pass

    # Update the amount of time that has elapsed since
    # each touch point has been dragged.
    for touch_data in touch_viewport_positions.values():
        touch_data.time_since_last_drag += delta
        pass
    pass