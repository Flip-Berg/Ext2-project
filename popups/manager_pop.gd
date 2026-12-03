extends CanvasLayer

signal popup_closed

@export var static_popup: PackedScene
@export var moving_popup: PackedScene
@export var multiplier_popup: PackedScene

@export var spawn_offset: float = 100.0
@export var popup_dimensions: Vector2 = Vector2(620, 241)

@export var initial_max_time: float = 15.0
@export var initial_min_time: float = 5.0

@export var max_min_time: float = 5.0
@export var regression: float = 0.03

var game: float = 0.0
## Desligado (tutorial), nenhum pop-up aparece sozinho; spawn_one() ainda funciona.
var active: bool = true

## Definido pela GameScene. Sem ele, usa o ritmo antigo baseado só no tempo.
var director: DifficultyDirector

@onready var life_manager: LifeManager = $"../LifeManager"
@onready var timer: Timer = $SpawnTimer
@onready var som_dano: AudioStreamPlayer = $DanoSom
@onready var som_abre: AudioStreamPlayer = $AbreSom

func _ready() -> void:
	timer.timeout.connect(_spawn_time)
	_reset_timer()


func _process(delta: float) -> void:
	game += delta


func set_active(value: bool) -> void:
	active = value
	if active:
		_reset_timer()
	else:
		timer.stop()


## Abre um pop-up agora (o tutorial usa para o jogador treinar).
func spawn_one() -> BasePop:
	return _spawn_popup(static_popup)


func _reset_timer() -> void:
	if not active:
		return
	if director != null:
		var interval := director.popup_interval_range()
		timer.wait_time = randf_range(interval.x, interval.y)
		timer.start()
		return

	var reduction := game * regression

	var new_max := maxf(initial_max_time - reduction, max_min_time)
	var new_min := maxf(max_min_time, initial_min_time - reduction)

	timer.wait_time = randf_range(new_min, new_max)
	timer.start()


func _spawn_time() -> void:
	_spawn_random()
	_reset_timer()


func _spawn_random() -> void:
	var pool := [
		static_popup,
		moving_popup,
		multiplier_popup
	]

	var choice: PackedScene = pool.pick_random()

	if choice != null:
		_spawn_popup(choice)


# Área onde o canto superior esquerdo do popup pode ficar:
# centro da tela ± spawn_offset, limitado às bordas da tela.
func _get_spawn_rect(popup_size: Vector2) -> Rect2:
	var screen := get_viewport().get_visible_rect().size

	var centered_pos := (screen - popup_size) / 2.0

	var screen_max := Vector2(
		maxf(0.0, screen.x - popup_size.x),
		maxf(0.0, screen.y - popup_size.y)
	)

	var min_pos := Vector2(
		clampf(centered_pos.x - spawn_offset, 0.0, screen_max.x),
		clampf(centered_pos.y - spawn_offset, 0.0, screen_max.y)
	)

	var max_pos := Vector2(
		clampf(centered_pos.x + spawn_offset, 0.0, screen_max.x),
		clampf(centered_pos.y + spawn_offset, 0.0, screen_max.y)
	)

	return Rect2(min_pos, max_pos - min_pos)


func _spawn_popup(
	scene: PackedScene,
	custom_pos: Vector2 = Vector2(-1, -1)
) -> BasePop:

	var popup: BasePop = scene.instantiate()
	# O tempo de vida é lido no _ready do pop-up, então ajusta antes de add_child.
	if director != null:
		popup.lifetime *= director.popup_lifetime_scale()
	add_child(popup)

	popup.set_anchors_preset(Control.PRESET_TOP_LEFT)

	var area := _get_spawn_rect(popup.size * popup.scale)


	var target_pos: Vector2

	if custom_pos == Vector2(-1, -1):
		target_pos = Vector2(
			randf_range(area.position.x, area.end.x),
			randf_range(area.position.y, area.end.y)
		)
	else:
		target_pos = custom_pos

	popup.position = Vector2(
		clampf(target_pos.x, area.position.x, area.end.x),
		clampf(target_pos.y, area.position.y, area.end.y)
	)

	popup.expired.connect(_on_popup_expired)
	popup.closed_by_player.connect(popup_closed.emit)

	if popup.has_signal("request"):
		if not popup.is_connected("request", _on_multiplier_triggered):
			popup.connect("request", _on_multiplier_triggered)
	som_abre.play()

	return popup


func _on_popup_expired() -> void:
	som_dano.play()
	life_manager.lose_life()


func _on_multiplier_triggered(pos: Vector2) -> void:
	for i in range(2):
		var offset := Vector2(
			randf_range(-20.0, 20.0),
			randf_range(-20.0, 20.0)
		)

		_spawn_popup(static_popup, pos + offset)
