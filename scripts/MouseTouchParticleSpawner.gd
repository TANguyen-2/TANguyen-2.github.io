extends Control


class MouseTrailData:
    extends RefCounted
    var particle_emitter: GPUParticles2D
    var time_since_last_emission: float
    var has_moved_this_frame: bool

    func update_validity(delta: float) -> bool:
        # Check every frame to see if the particle had been moved.
        if has_moved_this_frame:
            has_moved_this_frame = false
            time_since_last_emission = 0
            return true
        # Turn the particle off as soon as it stops moving.
        elif particle_emitter.emitting:
            particle_emitter.emitting = false
            time_since_last_emission = 0
            return true

        # Tally time that has elapsed since the emitter was last active.
        time_since_last_emission += delta
        # If it has not emitted for the maximum particle lifetime,
        # then all particles must have already disappeared,
        # and the particle emitter can be removed.
        return time_since_last_emission < particle_emitter.lifetime
    pass

class TouchEffectData:
    extends RefCounted
    signal finished(effect: GPUParticles2D)
    var particle_emitter: GPUParticles2D:
        set(value):
            if particle_emitter:
                particle_emitter.finished.disconnect(
                    on_emitter_finished
                )
                pass
            particle_emitter = value
            if particle_emitter:
                particle_emitter.finished.connect(
                    on_emitter_finished
                )
                pass
            pass

    func on_emitter_finished() -> void:
        particle_emitter.finished.disconnect(
            on_emitter_finished
        )
        finished.emit(particle_emitter)
        pass



@export var mouse_trail: PackedScene
@export var mouse_trail_pool: NodePool = NodePool.new():
    set(value):
        assert(value != null)
        mouse_trail_pool = value
        mouse_trail_pool.creation_function = create_mouse_trail
        pass

@export var touch_effect: PackedScene
@export var touch_effect_pool: NodePool = NodePool.new():
    set(value):
        assert(value != null)
        touch_effect_pool = value
        touch_effect_pool.creation_function = create_touch_effect
        pass



func create_mouse_trail() -> GPUParticles2D:
    return mouse_trail.instantiate()

func new_mouse_trail() -> GPUParticles2D:
    return mouse_trail_pool.get_instance()

func remove_mouse_trail(effect: GPUParticles2D) -> void:
    remove_child(effect)
    mouse_trail_pool.pool_instance(effect)
    pass


func create_touch_effect() -> GPUParticles2D:
    return touch_effect.instantiate()

func new_touch_effect() -> GPUParticles2D:
    return touch_effect_pool.get_instance()

func remove_touch_effect(effect: GPUParticles2D) -> void:
    remove_child(effect)
    touch_effect_pool.pool_instance(effect)
    pass



var active_mouse_trails: Dictionary[int, MouseTrailData] = {}


func update_mouse_trail(
    event_index: int,
    event_viewport_position: Vector2
) -> void:
    var mouse_trail_data: MouseTrailData
    if active_mouse_trails.has(event_index):
        mouse_trail_data = active_mouse_trails[event_index]
        pass
    else:
        mouse_trail_data = MouseTrailData.new()
        mouse_trail_data.particle_emitter = new_mouse_trail()
        add_child(mouse_trail_data.particle_emitter)
        active_mouse_trails[event_index] = mouse_trail_data
        pass
    mouse_trail_data.particle_emitter.emitting = true
    mouse_trail_data.particle_emitter.position = (
        get_global_transform_with_canvas().affine_inverse() *
        event_viewport_position
    )
    mouse_trail_data.has_moved_this_frame = true
    pass


func spawn_touch_effect(viewport_position: Vector2) -> void:
    var effect: GPUParticles2D = new_touch_effect()
    effect.emitting = true
    add_child(effect)
    effect.position = (
        get_global_transform_with_canvas().
        affine_inverse() * viewport_position
    )
    var touch_effect_data: = TouchEffectData.new()
    touch_effect_data.particle_emitter = effect
    touch_effect_data.finished.connect(remove_touch_effect)
    pass


func _input(event: InputEvent) -> void:
    if event is InputEventScreenDrag:
        update_mouse_trail(event.index, event.position)
        pass
    elif event is InputEventMouseMotion:
        update_mouse_trail(-1, event.position)
        pass
    elif event is InputEventMouseButton:
        if (
            (
                event.button_mask &
                (
                    MOUSE_BUTTON_MASK_LEFT |
                    MOUSE_BUTTON_MASK_RIGHT |
                    MOUSE_BUTTON_MASK_MIDDLE
                )
            )
            and event.is_pressed()
        ):
            spawn_touch_effect(event.position)
            pass
        pass
    elif event is InputEventScreenTouch:
        if event.is_pressed():
            spawn_touch_effect(event.position)
            pass
        pass
    pass


func _process(delta: float) -> void:
    for touch_index in active_mouse_trails.keys():
        var mouse_trail_data: = active_mouse_trails[touch_index]
        if !mouse_trail_data.update_validity(delta):
            remove_mouse_trail(mouse_trail_data.particle_emitter)
            active_mouse_trails.erase(touch_index)
            pass
        pass
    pass