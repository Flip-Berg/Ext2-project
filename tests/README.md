# Testes do Ext2

Abra project.godot com o Godot 4.7.2 e aguarde a importação. O projeto inclui o gdUnit4 6.2.0.

## Execução pelo terminal

Com o executável godot no PATH, abra o terminal na pasta que contém project.godot e execute os dois comandos em sequência.

```sh
godot --headless --import
godot --headless -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://tests
```

O gdUnit4 imprime o resumo no terminal e grava relatórios HTML e XML em reports/. Para executar apenas uma categoria, troque res://tests pelo caminho da subpasta correspondente.

| Pasta | Casos | Cobertura |
| --- | ---: | --- |
| unitarios | 5 | Literais SQL, comparações e ciclo de vidas |
| integracao | 3 | Cena de partida, minigame SQL, pet, pontuação e HUD |
| estresse | 4 | 10.000 perdas de vida, limite de recuperação, recuperação do parser e 256 perguntas com semente fixa |
| regressao | 4 | Desempate do ranking, destaque no placar, equivalência SQL e modo alternativo de lacuna |

Os testes de integração exercitam os sinais da cena e o envio da resposta pelo minigame. Os testes de placar usam um perfil em memória.
