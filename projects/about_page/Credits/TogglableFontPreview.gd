extends RichTextLabel


@export_multiline(&"monospace") var preview_text: String = &""


@export var is_bold: bool:
    set(value):
        if is_bold != value:
            is_bold = value
            update_preview()
        pass

@export var is_italics: bool:
    set(value):
        if is_italics != value:
            is_italics = value
            update_preview()
            pass
        pass


func set_bold(bold: bool) -> void:
    is_bold = bold
    pass


func set_italics(italics: bool) -> void:
    is_italics = italics
    pass


func update_preview() -> void:
    text = preview_text
    if is_bold:
        if is_italics:
            text = &"[b][i]" + preview_text + &"[/i][/b]"
            pass
        else:
            text = &"[b]" + preview_text + &"[/b]"
            pass
        pass
    elif is_italics:
        text = &"[i]" + preview_text + &"[/i]"
        pass
    pass