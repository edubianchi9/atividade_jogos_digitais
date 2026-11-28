# Dois cenários e uma câmara secreta

Referência para reconstruir do zero o jogo da faculdade em Godot. O original está no commit `125c502`. Este registro foi conferido nas cenas, nos scripts e nas capturas da entrega.

## O que acontece no jogo

É um jogo de plataforma 2D em pixel art. O jogador começa no campo, segue para o inverno e volta ao campo pelo portal escondido na câmara secreta.

| Controle | Ação |
| --- | --- |
| A/D ou setas esquerda/direita | Andar |
| Espaço ou seta para cima | Pular. Pressione de novo no ar para dar o segundo salto. |
| S ou seta para baixo | Agachar. O personagem só se levanta quando há espaço acima. |
| R | Voltar ao ponto inicial do cenário atual. Cair abaixo do limite tem o mesmo efeito. |

### 01 · Campo

O percurso segue principalmente para a direita. As paredes nas duas extremidades delimitam o cenário. O fundo tem três camadas de parallax, com nuvens, colinas e vegetação. Elas se deslocam horizontalmente em velocidades diferentes. A decoração pode ser atravessada. O portal à direita leva ao inverno.

### 02 · Inverno

O percurso começa no chão e segue até a indicação “SIGA AS PLATAFORMAS ↑”. A subida usa cinco plataformas de sentido único. O jogador passa por elas por baixo e pode pousar em cima. Perto do alto, um “?” dá a pista. A entrada da câmara fica à direita da subida, atrás de uma parede visual sem colisão. Os tiles da parede aparecem na frente do personagem enquanto ele passa. Dentro da câmara, o portal “VOLTAR AO CAMPO” fecha o percurso.

## Medidas e referências técnicas

- O `project.godot` aponta para `scenes/cenario_1.tscn`. Essa cena leva a `scenes/cenario_2.tscn`, que retorna à primeira. Para este percurso, use essas cenas e as capturas da entrega. O `RELATORIO.md` descreve outro percurso, implementado em `cenas/fase_1.tscn` e `cenas/fase_2.tscn`.
- A janela lógica mede 288 × 208 pixels, ampliada para 1152 × 832. Os tiles medem 16 × 16 pixels. Cada cenário tem 63 colunas (1008 pixels) de largura.
- A câmera é um nó separado que acompanha o jogador. No campo, o enquadramento fica na mesma altura durante o percurso. No inverno, a câmera também sobe para mostrar as plataformas e a câmara.
- No campo, os fatores horizontais do parallax são 0,10, 0,30 e 0,60, com repetição a cada 288 pixels. O inverno usa um fundo de cor sólida.
- O roteiro de verificação em `testes/verificar_cenarios.gd` mostra o caminho usado para percorrer as duas fases e alcançar o portal secreto.

## Capturas da entrega

1. [Campo e camadas de parallax](entrega/01-campo-parallax.png)
2. [Parede na extremidade esquerda](entrega/02-parede.png)
3. [Alto da subida no inverno](entrega/03-alto-da-subida.png)
4. [Câmara secreta com o portal de retorno](entrega/04-camara-secreta.png)
