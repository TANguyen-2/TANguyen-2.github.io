extends Node


@export var zoom_target: Control
@export var zoom_scroll_scale: float = 2
@export var zoom_move_scale: Vector2 = Vector2(1000, 1000)

@export var stop_handled_input: bool = true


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



func to_local_position_in_zoom_target(
    viewport_position: Vector2
) -> Vector2:
    return (
        zoom_target.
        get_global_transform_with_canvas().
        affine_inverse() * viewport_position
    )


func _input(event: InputEvent) -> void:
    if event is InputEventPanGesture:
        var zoom_target_parent_transform: = (
            zoom_target.get_parent() as CanvasItem
        )
        if zoom_target_parent_transform:
            zoom_target.offset_transform_position += (
                zoom_target_parent_transform.
                get_global_transform_with_canvas().
                basis_xform_inv(event.delta)
            )
            pass
        else:
            zoom_target.offset_transform_position += (
                event.delta
            )
            pass
        clamp_zoomed_offset_position()
        if stop_handled_input:
            get_viewport().set_input_as_handled()
            pass
        pass
    elif event is InputEventMagnifyGesture:
        zoom_towards(
            to_local_position_in_zoom_target(event.position),
            event.factor
        )
        if stop_handled_input:
            get_viewport().set_input_as_handled()
            pass
        pass
    elif event is InputEventMouseButton:
        if event.is_pressed():
            if Input.is_key_pressed(KEY_CTRL):
                if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                    zoom_towards(
                        to_local_position_in_zoom_target(event.position),
                        1 + get_process_delta_time() * zoom_scroll_scale
                    )
                    if stop_handled_input:
                        get_viewport().set_input_as_handled()
                        pass
                    pass
                elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                    zoom_towards(
                        to_local_position_in_zoom_target(event.position),
                        1 - get_process_delta_time() * zoom_scroll_scale
                    )
                    if stop_handled_input:
                        get_viewport().set_input_as_handled()
                        pass
                    pass
                pass
            elif Input.is_key_pressed(KEY_SHIFT):
                var motion: Vector2 = Vector2.ZERO
                match event.button_index:
                    MOUSE_BUTTON_WHEEL_LEFT:
                        motion.x -= 1
                        pass
                    MOUSE_BUTTON_WHEEL_RIGHT:
                        motion.x += 1
                        pass
                    MOUSE_BUTTON_WHEEL_UP:
                        motion.y -= 1
                        pass
                    MOUSE_BUTTON_WHEEL_DOWN:
                        motion.y += 1
                        pass
                    pass
                if !motion.is_equal_approx(Vector2.ZERO):
                    var zoom_target_parent_transform: = (
                        zoom_target.get_parent() as CanvasItem
                    )
                    if zoom_target_parent_transform:
                        zoom_target.offset_transform_position += (
                            zoom_target_parent_transform.
                            get_global_transform_with_canvas().
                            basis_xform_inv(motion) *
                            get_process_delta_time() *
                            zoom_move_scale
                        )
                        pass
                    else:
                        zoom_target.offset_transform_position += (
                            motion * zoom_move_scale *
                            get_process_delta_time()
                        )
                        pass
                    clamp_zoomed_offset_position()
                    if stop_handled_input:
                        get_viewport().set_input_as_handled()
                        pass
                    pass
                pass
            pass
        pass
    pass