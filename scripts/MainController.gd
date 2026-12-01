extends Node
class_name MainController


@export var custom_boot_screen: Control
@export var boot_progress_bar: ProgressBar
@export var main_panel_path: StringName
@export var main_panel_container: Control

@export var boot_progress_bar_fade_in_duration: float = 1
@export var min_load_time_left: float = 2

@export_range(0, 1, 0.0001)
var progress_distance_shrink_factor: float = 0.0001

@export var main_panel_fade_in_duration: float = 1;
@export var main_panel_fade_in_start_relative_offset = Vector2(0, 1)


@export var main_panel_preferred_screen_area: Control


var main_panel_load_ended: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    ResourceLoader.load_threaded_request(main_panel_path)
    # Show custom boot screen and progress bar,
    # with fade-in (if applicable).
    custom_boot_screen.show()
    if (
        boot_progress_bar and
        boot_progress_bar_fade_in_duration > 0
    ):
        var tween: = create_tween()
        tween.tween_property(
            boot_progress_bar, "modulate:a", 1,
            boot_progress_bar_fade_in_duration
        ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
        tween.parallel()
        tween.tween_property(
            boot_progress_bar, "offset_transform_scale:x", 1,
            boot_progress_bar_fade_in_duration
        ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
        pass
    pass


func _process(delta: float) -> void:
    if !main_panel_load_ended:
        min_load_time_left -= delta
        var main_panel_load_progress: Array[float] = []
        var main_panel_load_status: = ResourceLoader.load_threaded_get_status(
            main_panel_path, main_panel_load_progress
        )
        if main_panel_load_status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
            if main_panel_load_status == ResourceLoader.THREAD_LOAD_LOADED:
                var main_panel: Control = ResourceLoader.load_threaded_get(
                    main_panel_path
                ).instantiate()
                main_panel_container.add_child(main_panel)
                main_panel.preferred_screen_area = (
                    main_panel_preferred_screen_area
                )

                # Animate the transition.
                main_panel.modulate.a = 0
                main_panel.offset_transform_position_ratio = (
                    main_panel_fade_in_start_relative_offset
                )
                var tween: = create_tween()

                # Wait until the loading screen has been on for at least
                # min_load_time_left seconds in total.
                if min_load_time_left > 0:
                    # Make the progress bar advance slowly to 1, if applicable.
                    if boot_progress_bar:
                        tween.tween_property(
                            boot_progress_bar, "value", 1, min_load_time_left
                        ).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
                        pass
                    else:
                        tween.tween_interval(min_load_time_left)
                        pass
                    pass
                
                # Fade out the boot screen while fading in the main panel.
                tween.chain()
                tween.tween_property(
                    custom_boot_screen, "modulate:a", 0, main_panel_fade_in_duration
                ).set_ease(Tween.EASE_OUT)
                tween.parallel()
                tween.tween_property(
                    main_panel, "modulate:a", 1, main_panel_fade_in_duration
                ).set_ease(Tween.EASE_OUT)
                tween.parallel()
                tween.tween_property(
                    main_panel, "offset_transform_position_ratio",
                    Vector2.ZERO, main_panel_fade_in_duration
                ).set_ease(Tween.EASE_OUT)

                # Hide the boot screen when done.
                tween.chain()
                tween.tween_callback(custom_boot_screen.hide)

                tween.play()
                pass
            else:
                push_error(&"Failed to load the portfolio's main panel.")
                if boot_progress_bar:
                    boot_progress_bar.value = 0
                    pass
                pass
            
            main_panel_load_ended = true
            set_process(false)
            pass
        
        elif boot_progress_bar:
            # Make the progress bar value approach the actual progress,
            # rather than directly setting it.
            # This allows for a smoother look of progression.
            boot_progress_bar.value = (
                boot_progress_bar.value +
                (
                    main_panel_load_progress[0] -
                    boot_progress_bar.value
                ) *
                pow(progress_distance_shrink_factor, delta)
            )
            pass
        pass
    pass
