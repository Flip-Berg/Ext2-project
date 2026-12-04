extends GdUnitTestSuite

const PARTIDA := preload("res://game/GameScene.tscn")
var pontos_anteriores: int
var dificuldade_anterior: int
var tutorial_anterior: bool

func before_test() -> void:
	pontos_anteriores = PlayerData.current_score
	dificuldade_anterior = PlayerData.starting_difficulty
	tutorial_anterior = PlayerData.tutorial_done
	PlayerData.starting_difficulty = 1
	PlayerData.tutorial_done = true

func after_test() -> void:
	PlayerData.current_score = pontos_anteriores
	PlayerData.starting_difficulty = dificuldade_anterior
	PlayerData.tutorial_done = tutorial_anterior

func test_acerto_sql_atualiza_placar_e_hud() -> void:
	PlayerData.current_score = 999
	var jogo: Node = auto_free(PARTIDA.instantiate())
	add_child(jogo)
	var placar: Label = jogo.get_node("HUD/ScoreLabel")
	assert_str(placar.text).is_equal("0 pts")
	jogo.get_node("Node2D").emit_signal("resposta_correta", 40)
	assert_int(PlayerData.current_score).is_equal(40)
	assert_str(placar.text).is_equal("40 pts")

func test_pet_e_tempo_esgotado_descontam_vidas_no_hud() -> void:
	var jogo: Node = auto_free(PARTIDA.instantiate())
	add_child(jogo)
	var vidas: LifeManager = jogo.get_node("LifeManager")
	var coracoes := jogo.get_node("HUD/LivesContainer")
	jogo.get_node("Pet").emit_signal("feeding_missed")
	assert_int(vidas.current_lives).is_equal(2)
	assert_int(coracoes.get_child_count()).is_equal(2)
	jogo.get_node("Node2D").emit_signal("tempo_esgotado")
	assert_int(vidas.current_lives).is_equal(1)
	assert_int(coracoes.get_child_count()).is_equal(1)
	assert_int(PlayerData.current_score).is_zero()

func test_corrigir_resposta_errada_credita_pontos_uma_unica_vez() -> void:
	var jogo: Node = auto_free(PARTIDA.instantiate())
	add_child(jogo)
	var mini = jogo.get_node("Node2D")
	mini.automatico = false
	var pergunta: SqlQuestion = mini.pergunta_fixa("SELECT nome FROM funcionarios", "FROM")
	mini.perguntar(pergunta)
	var tempo_inicial: float = mini.tempo_restante
	mini.entrada_jogador.text = "WHERE"
	mini._enviar()
	assert_float(mini.tempo_restante).is_equal(tempo_inicial - 3.0)
	assert_int(PlayerData.current_score).is_zero()
	assert_bool(mini.entrada_jogador.editable).is_true()
	mini.entrada_jogador.text = "FROM"
	mini._enviar()
	mini._enviar()
	assert_int(PlayerData.current_score).is_equal(pergunta.points())
	assert_bool(mini.entrada_jogador.editable).is_false()
