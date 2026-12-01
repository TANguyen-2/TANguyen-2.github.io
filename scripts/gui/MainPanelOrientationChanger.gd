extends PanelContainer


@export var orientation_toggle_targets: Array[BoxContainer] = []
@export var preferred_width: float = 1238
@export var preferred_screen_area: Control:
    set(value):
        if preferred_screen_area != value:
            if preferred_screen_area:
                preferred_screen_area.resized.disconnect(
                    on_preferred_screen_area_size_changed
                )
                pass
            preferred_screen_area = value
            if preferred_screen_area:
                preferred_screen_area.resized.connect(
                    on_preferred_screen_area_size_changed
                )
                on_preferred_screen_area_size_changed()
                pass
            pass
        pass

var is_horizontal: bool = true:
    set(value):
        if is_horizontal != value:
            is_horizontal = value
            for target in orientation_toggle_targets:
                target.vertical = !target.vertical
                pass
            pass
        pass


func on_preferred_screen_area_size_changed() -> void:
    is_horizontal = (
        preferred_screen_area.size.x >= preferred_width
    )
    pass