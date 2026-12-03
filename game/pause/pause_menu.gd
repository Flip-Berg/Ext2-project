class_name PauseMenu
extends CanvasLayer
## Pausa da partida, só no fácil (a GameScene liga `enabled`). Esc ou o botão
## "Pausar" no canto de baixo param tudo: tempo, pop-ups, pet e música.
## Não pausa por cima de outra pausa (desafio 6-7, game over).

signal resumed

const LOGIN_SCENE: String = "res://login/LoginScene.tscn"

var enabled: bool = false:
	set(value):
		enabled = value
		if is_node_ready():
			_botao_pausa.visible = value

var _pausado: bool = false
var _botao_pausa: Button
var _tela: Control
var _continuar: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_criar_interface()
	_botao_pausa.visible = enabled
	_tela.hide()


func _unhandled_input(event: InputEvent) -> void:
	if enabled and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		alternar()


func alternar() -> void:
	if _pausado:
		continuar()
	else:
		pausar()


func pausar() -> void:
	if not enabled or _pausado or get_tree().paused:
		return
	_pausado = true
	get_tree().paused = true
	_tela.show()
	_continuar.grab_focus()


func continuar() -> void:
	if not _pausado:
		return
	_pausado = false
	_tela.hide()
	get_tree().paused = false
	resumed.emit()


func _voltar_ao_login() -> void:
	_pausado = false
	# A SceneTransition tira a pausa antes de trocar de cena.
	SceneTransition.change_scene_to_file(LOGIN_SCENE)


func _criar_interface() -> void:
	_botao_pausa = Button.new()
	_botao_pausa.text = "II  Pausar (Esc)"
	_botao_pausa.focus_mode = Control.FOCUS_NONE  # não tira o foco do campo de SQL
	_botao_pausa.add_theme_font_size_override("font_size", 20)
	_botao_pausa.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao_pausa.offset_left = -230.0
	_botao_pausa.offset_top = -112.0
	_botao_pausa.offset_right = -16.0
	_botao_pausa.offset_bottom = -68.0
	_botao_pausa.pressed.connect(alternar)
	add_child(_botao_pausa)

	_tela = Control.new()
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_tela)

	# Fundo quase opaco: a pausa não é para estudar a pergunta com calma.
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.85)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.add_child(centro)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 24)
	centro.add_child(coluna)

	var titulo := Label.new()
	titulo.text = "PAUSADO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 64)
	coluna.add_child(titulo)

	var dica := Label.new()
	dica.text = "Aperte Esc para continuar."
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.add_theme_font_size_override("font_size", 22)
	dica.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	coluna.add_child(dica)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 24)
	coluna.add_child(botoes)

	_continuar = _novo_botao("Continuar", continuar)
	botoes.add_child(_continuar)
	botoes.add_child(_novo_botao("Voltar ao login", _voltar_ao_login))


func _novo_botao(texto: String, ao_clicar: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = Vector2(220, 56)
	botao.add_theme_font_size_override("font_size", 24)
	botao.pressed.connect(ao_clicar)
	return botao
