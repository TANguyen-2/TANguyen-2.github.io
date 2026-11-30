extends Node
class_name ScreenEffectController


@export var dithering_toggle: Button:
    set(value):
        if dithering_toggle != value:
            if dithering_toggle:
                dithering_toggle.toggled.disconnect(on_toggled)
                pass
            dithering_toggle = value
            if dithering_toggle:
                dithering_toggle.toggled.connect(on_toggled)
                pass
            pass
        pass

@export var monochrome_toggle: Button:
    set(value):
        if monochrome_toggle != value:
            if monochrome_toggle:
                monochrome_toggle.toggled.disconnect(on_toggled)
                pass
            monochrome_toggle = value
            if monochrome_toggle:
                monochrome_toggle.toggled.connect(on_toggled)
                pass
            pass
        pass

@export var crt_toggle: Button:
    set(value):
        if crt_toggle != value:
            if crt_toggle:
                crt_toggle.toggled.disconnect(on_toggled)
                pass
            crt_toggle = value
            if crt_toggle:
                crt_toggle.toggled.connect(on_toggled)
                pass
            pass
        pass

@export var screen_effect_group: StringName = &"ScreenPostProcessingEffects"


var current_effect_id: int = 0


func on_toggled(_toggle_value: bool) -> void:
    update_screen_effect()
    pass


func update_screen_effect() -> void:
    var effect_id: int = 0
    if dithering_toggle and dithering_toggle.button_pressed:
        effect_id += 1
        pass
    if monochrome_toggle and monochrome_toggle.button_pressed:
        effect_id += 2
        pass
    if crt_toggle and crt_toggle.button_pressed:
        effect_id += 4
        pass
    
    var effects: Array[Node] = (
        get_tree().get_nodes_in_group(screen_effect_group)
    )
    # Hide the old effect.
    if effects.size() > current_effect_id:
        (effects[current_effect_id] as CanvasItem).hide()
        pass
    # Save the current effect_id.
    current_effect_id = effect_id
    # Show the new effect.
    if effects.size() > current_effect_id:
        (effects[current_effect_id] as CanvasItem).show()
        pass
    pass


func _ready() -> void:
    # Hide everything.
    for effect in (
        get_tree().
        get_nodes_in_group(screen_effect_group)
    ):
        var effect_canvas_item: = effect as CanvasItem
        effect_canvas_item.modulate.a = 1
        effect_canvas_item.hide()
        pass
    # Enable the correct one.
    update_screen_effect()
    pass
