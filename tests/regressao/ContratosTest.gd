extends GdUnitTestSuite

# Exercita o algoritmo original de placar em memória, sem escrever no save.
class PerfilEmMemoria extends "res://autoload/PlayerData.gd":
	func save_data() -> void:
		pass

func test_empate_preserva_ordem_e_descarta_decimo_primeiro() -> void:
	var perfil: PerfilEmMemoria = auto_free(PerfilEmMemoria.new())
	for i in 11:
		perfil.player_name = "Pessoa%d" % i
		perfil.current_score = 500
		var entrada := perfil.submit_score()
		assert_bool(entrada.is_empty()).is_equal(i == 10)
	assert_int(perfil.leaderboard.size()).is_equal(10)
	for i in 10:
		assert_str(perfil.leaderboard[i].name).is_equal("Pessoa%d" % i)

func test_empate_com_placeholder_destaca_jogador_real() -> void:
	var perfil: PerfilEmMemoria = auto_free(PerfilEmMemoria.new())
	perfil.player_name = "Ana"
	perfil.current_score = 50
	var entrada := perfil.submit_score()
	var linhas := perfil.get_leaderboard_display(entrada)
	assert_int(linhas.size()).is_equal(10)
	assert_str(linhas[9].name).is_equal("Ana")
	assert_bool(linhas[9].highlight).is_true()
	assert_bool(linhas[9].placeholder).is_false()

func test_corretor_aceita_comparacao_invertida_e_rejeita_limite_inclusivo() -> void:
	var parser := SqlParser.new(SqlTable.load_all())
	var esperada: SqlStatement = parser.parse("SELECT nome FROM funcionarios WHERE salario > 3000").tree
	var rng := RandomNumberGenerator.new()
	rng.seed = 1201
	var equivalente := SqlChecker.check(esperada, "SELECT nome FROM funcionarios WHERE 3000 < salario", parser, rng)
	var diferente := SqlChecker.check(esperada, "SELECT nome FROM funcionarios WHERE salario >= 3000", parser, rng)
	assert_bool(equivalente.ok).is_true()
	assert_bool(diferente.ok).is_false()

func test_sem_where_lacuna_de_clausula_vira_lacuna_de_peca() -> void:
	var parser := SqlParser.new(SqlTable.load_all())
	var arvore: SqlStatement = parser.parse("SELECT nome FROM funcionarios").tree
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var pergunta := SqlQuestion.create(arvore, SqlQuestion.Mode.CLAUSE, rng)
	assert_int(pergunta.mode).is_equal(SqlQuestion.Mode.PIECE)
	assert_bool(pergunta.shown_sql().contains(SqlQuestion.BLANK)).is_true()
	assert_int(pergunta.points()).is_equal(15)
