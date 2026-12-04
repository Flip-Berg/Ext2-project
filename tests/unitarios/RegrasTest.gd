extends GdUnitTestSuite

func test_literal_com_apostrofo() -> void:
	assert_str(SqlLit.to_sql("D'Avila")).is_equal("'D''Avila'")

func test_comparacao_de_texto_ignora_caixa() -> void:
	assert_int(SqlLit.compare("Vendas", "VENDAS")).is_equal(0)

func test_comparacao_numerica_de_decimais() -> void:
	assert_int(SqlLit.compare(2.25, 2.5)).is_equal(-1)

func test_perda_da_ultima_vida_emite_sinais_em_ordem() -> void:
	var vidas: LifeManager = auto_free(LifeManager.new())
	add_child(vidas)
	var eventos := []
	vidas.life_lost.connect(func(restantes: int): eventos.append(restantes))
	vidas.dead.connect(func(): eventos.append("fim"))
	assert_int(vidas.current_lives).is_equal(3)
	for i in 4:
		vidas.lose_life()
	assert_array(eventos).is_equal([2, 1, 0, "fim"])
	assert_int(vidas.current_lives).is_zero()

func test_tutorial_impede_dano_e_reset_restaura_vidas_iniciais() -> void:
	var vidas: LifeManager = auto_free(LifeManager.new())
	add_child(vidas)
	vidas.invulnerable = true
	vidas.lose_life()
	assert_int(vidas.current_lives).is_equal(3)
	vidas.invulnerable = false
	vidas.lose_life()
	assert_int(vidas.current_lives).is_equal(2)
	vidas.reset_lives()
	assert_int(vidas.current_lives).is_equal(3)
