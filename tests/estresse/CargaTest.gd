extends GdUnitTestSuite

func test_dez_mil_perdas_emitem_uma_unica_morte() -> void:
	var vidas: LifeManager = auto_free(LifeManager.new())
	add_child(vidas)
	var mortes := []
	vidas.dead.connect(func(): mortes.append(vidas.current_lives))
	for i in 10000:
		vidas.lose_life()
	assert_int(vidas.current_lives).is_zero()
	assert_array(mortes).is_equal([0])

func test_gerar_preencher_e_corrigir_256_perguntas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261201
	var tabelas := SqlTable.load_all()
	var gerador := SqlGenerator.new(tabelas, rng)
	var parser := SqlParser.new(tabelas)
	for i in 256:
		var arvore := gerador.generate(3 + i % 7)
		var pergunta := SqlQuestion.create(arvore, SqlQuestion.Mode.values()[i % 4], rng)
		var resposta := pergunta.full_answer(pergunta.answer_text())
		var resultado := SqlChecker.check(arvore, resposta, parser, rng)
		if not resultado.ok:
			fail("Pergunta %d: %s — %s" % [i, resposta, resultado.message])
			return

func test_parser_se_recupera_apos_entradas_invalidas() -> void:
	var parser := SqlParser.new(SqlTable.load_all())
	for entrada in ["", "   ", "SELECT", "SELECT * FROM funcionarios WHERE nome = 'Ana", "SELECT inexistente FROM funcionarios"]:
		var erro := parser.parse(entrada)
		assert_bool(erro.has("error")).override_failure_message(entrada).is_true()
	assert_bool(parser.parse("SELECT nome FROM funcionarios").has("tree")).is_true()

func test_recuperacao_para_exatamente_na_setima_vida() -> void:
	var vidas: LifeManager = auto_free(LifeManager.new())
	add_child(vidas)
	var ganhos := []
	vidas.life_gained.connect(func(total: int): ganhos.append(total))
	for i in 4:
		assert_bool(vidas.gain_life()).is_true()
	assert_bool(vidas.gain_life()).is_false()
	assert_int(vidas.current_lives).is_equal(7)
	assert_array(ganhos).is_equal([4, 5, 6, 7])
