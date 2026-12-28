# Desenhar Fofo: documento de design (GDD)

*Nome provisório. Versão 1, 28/12/2026.*

Este documento guarda a ideia do jogo para que ninguém se perca dela, nem o Claude. Antes de mudar uma mecânica ou criar uma fase, confira aqui.

De onde vem cada informação:

- **[Definido]**: o Leandro disse. Só muda se ele mudar.
- **[No projeto]**: já está nas fases ou no código. Mostra como é hoje, não necessariamente como vai ficar.
- **[Interpretação]**: leitura do Claude, ainda sem confirmação.
- **[Em aberto]**: ninguém decidiu. Não inventar uma resposta; perguntar.

## 1. O jogo em poucas palavras

**[Definido]** Em fases com a câmera fixa, você desenha uma linha e o Bob passa por ela comendo tudo até chegar na cama para dormir.

- **Plataforma:** só Steam. [Definido]
- **Controle:** mouse para desenhar, teclado para os atalhos. [No projeto]
- **Motor:** Godot 4.8, em 1920x1080. [No projeto]
- **Equipe:** o Leandro, um artista e um músico. [Definido]

## 2. Pilares

Quando houver dúvida entre duas opções, vale a que respeita melhor estes pilares, nesta ordem.

1. **Diversão em primeiro lugar.** [Definido] Uma regra que deixa o jogo mais "correto" e menos divertido não entra.
2. **Criatividade do jogador.** [Definido] Cada fase pode ser resolvida de várias maneiras. Uma solução estranha que funciona é uma vitória, não um erro da fase.
3. **Pouca obrigação.** [Definido] O jogador faz o que quiser: pula etapas, vira especialista no minigame ou ignora ele.
4. **Difícil, mesmo com liberdade.** [Definido] A dificuldade não vem de limitar o desenho.
5. **Fofo e bem-humorado.** [Interpretação] Um Bob gordinho de pijama, comida por todo lado e uma cama no final. O tom é leve.

### A tinta é infinita

**[Definido]** O jogador desenha quanto quiser. É uma decisão de design, por três motivos:

- deixa o jogo divertido;
- permite resolver a fase de jeitos diferentes e estimula a criatividade;
- não deixa o jogo fácil: muitas vezes, linha demais até atrapalha o jogador.

Portanto, não propor barra de tinta nem limite de linhas no jogo principal.

## 3. Como se joga

1. **Desenhar.** O Bob espera no ponto de partida. O jogador faz quantas linhas quiser com o mouse.
2. **Soltar.** O Bob cai, desliza pelas linhas e come o que toca.
3. **Terminar.** Com toda a comida comida, o Bob encosta na cama e passa de fase.
4. **Tentar de novo.** Se ele cai da tela, ou se o jogador para, a comida volta e **as linhas continuam lá** para serem ajustadas.

**[No projeto]** Regras que sustentam esse ciclo:

- Encostar na cama antes de comer tudo não termina a fase.
- Não há vidas, tempo limite nem pontuação.
- Não dá para desenhar linhas enquanto o Bob rola.
- As linhas somem ao passar de fase.

### Controles atuais [No projeto]

| Ação | Tecla |
|---|---|
| Desenhar | Botão esquerdo do mouse |
| Borracha: apaga só o pedaço onde passa | Segurar o botão direito do mouse, só ao desenhar |
| Soltar ou parar o Bob | Espaço |
| Apagar todas as linhas | Esc, só ao desenhar |
| Pular a fase | M, só com o Bob rolando (pode virar a base do pular etapa) |

A imagem `fase.png` mostra também ícones de casa, lixeira, desfazer e play. O desfazer ainda não funciona.

## 4. Personagens e objetivos [No projeto]

- **Bob:** o personagem principal. Muda de roupa conforme o mundo.
- **Bobzinhos:** versões pequenas do Bob que saem em grupo.
- **Comida:** precisa ser toda comida. É donut no mundo de doces e pizza no espaço.
- **Cama:** o fim da fase do Bob.
- **Urna:** faz o papel da cama nas fases de bobzinhos. É preciso juntar 8 deles nela, com toda a comida comida.

## 5. Mecânicas [No projeto]

| Mecânica | O que faz | O que pede do jogador |
|---|---|---|
| **Pudim** | Quica quem encosta | Mirar o ângulo do quique |
| **Chiclete** | Puxa o Bob para dentro e o lança em uma direção. O clique inverte a direção | Montar a rota de lançamentos |
| **Bloqueio de desenho** | Área onde não se desenha | Atravessar sem linha, no embalo ou com outra mecânica |
| **Portal** | Quem sai por baixo volta por cima, e vice-versa | Usar a queda como caminho |
| **Papagaio** | Alvo que vai e volta | Acertar o tempo |
| **Palhaço** | Alvo que some pouco depois da largada | Chegar rápido, escolher a ordem |
| **Balão** | Os bobzinhos estouram, e saem mais bobzinhos | Conseguir gente para encher a urna |
| **Zona de vácuo** | O corpo atravessa em linha reta. Não se desenha nela | Acertar o ângulo de entrada |

### Mecânicas são exclusivas de cada mundo [Definido]

- Uma mecânica **não se repete** de um mundo para outro.
- Outro mundo pode ter uma mecânica **parecida**, criada para substituir aquela.
- A exceção é o **modo bobzinhos** (mini Bob): é como outro modo de jogo e tem **fases específicas só dele**.

Onde cada mecânica aparece hoje [No projeto]:

| Mecânica | Onde está hoje | Situação |
|---|---|---|
| Pudim | Doces e espaço 3 e 4 | Repete. O espaço precisa de uma parecida ou de outra |
| Chiclete, bloqueio de desenho | Doces | Certo |
| Portal | Doces, inclusive nas fases de bobzinhos | Certo |
| Papagaio | Espaço 5 e 6 | Pelo tema, seria dos piratas [Interpretação] |
| Palhaço | Espaço 7 | Pelo tema, seria do parque [Interpretação] |
| Balão, urna | Só nas fases de bobzinhos | Certo |
| Zona de vácuo | Só na fase 33, de bobzinhos | Pelo tema, combina com o espaço [Interpretação] |

Se o pudim, o papagaio e o palhaço saírem do espaço, o espaço fica sem nenhuma mecânica própria.

## 6. Mundos e fases

### Estrutura e progressão [Definido]

Ainda não existe no projeto. É assim que o jogo deve ficar:

- Cada mundo tem **várias fases** (a conta atual usa 7).
- Cada fase é um **compilado de 5 fases menores em sequência**. Aqui elas se chamam "etapas", um nome provisório só para não confundir.
- Cada fase é **focada em mecânicas específicas**.
- Cada etapa completada dá **1 estrela**, então a fase inteira vale 5.
- O jogador **pode pular etapas** se quiser.
- **[Interpretação]** Etapa pulada não dá estrela, e o jogador pode voltar depois para ganhá-la.
- Com **X estrelas**, o jogador passa para o próximo mundo. Os valores estão na conta abaixo.

### Conta das estrelas [Definido, números iniciais]

Por mundo: 7 fases x 5 estrelas = 35, mais até 10 do minigame = **45 estrelas**. Nos 4 mundos: 180.

| Para abrir | Estrelas a mais | Total acumulado | Disponíveis só com fases | Disponíveis com minigames |
|---|---|---|---|---|
| Mundo 2 | 22 | 22 | 35 (precisa de 63%) | 45 (49%) |
| Mundo 3 | 30 | 52 | 70 (74%) | 90 (58%) |
| Mundo 4 | 35 | 87 | 105 (83%) | 135 (64%) |

O total acumulado considera que as estrelas somam entre os mundos. São 140 etapas nos 4 mundos. Cada arquivo de fase de hoje equivale a uma etapa, e existem 33.

### Barraquinha de minigame [Definido]

Ainda não existe no projeto.

- Cada mundo tem **uma barraquinha com um minigame**.
- O minigame é **outro jogo**, diferente do principal, e também se joga **só com o mouse**.
- A inspiração vem do **Donkey Kong Country 3**, de SNES.
- O minigame **também dá estrelas**. A quantidade depende do tipo:
  - **Por fases:** as estrelas dependem das fases do minigame.
  - **Por pontuação:** as estrelas dependem dos pontos, até um **máximo** por minigame.
- Dá **até 10 estrelas por mundo** (número inicial).
- É **opcional**: o jogador pode virar especialista nele ou ignorá-lo, e está tudo bem.
- **[Em aberto]** Qual é o minigame de cada mundo e o tipo de cada um.

### Mundos

O que existe hoje [No projeto]:

| Mundo | Fases | Conteúdo |
|---|---|---|
| **Lobby** | 1 | Portas para as fases; o Bob fica alguns segundos na porta para entrar |
| **Doces** | 1 a 22 | Base, depois pudim, bloqueio, chiclete e portal |
| **Doces (bobzinhos)** | 30 a 33 | Urna, balões, portais e vácuo |
| **Espaço** | 1 a 7 | Pizza, pudim, papagaio e palhaço |

- **[Definido]** O jogo tem vários mundos: **doces** (o inicial), **parque de diversões**, **piratas** e **espaço**. A lista vale por enquanto e ainda pode mudar.
- **[Em aberto]** A ordem dos mundos depois dos doces.
- **[No projeto]** Só doces e espaço têm fases. O palhaço (imagem na pasta de circo) e o papagaio (pasta de pirata) já existem, mas hoje aparecem em fases do espaço.
- **[Definido]** O lobby é o menu principal.
- As fases 30 a 33 ainda não são alcançadas jogando em sequência.
- "Neve", "floresta" e "deserto" aparecem no código, mas não estão na lista de mundos.

### Guia para criar fases [Interpretação]

- Usar as 5 etapas para ensinar a mecânica da fase: a primeira simples, a última a mais difícil.
- Tirar a dificuldade da posição da comida, da física e das mecânicas, não de limitar a linha.
- Testar se existe mais de uma solução.
- Não bloquear uma solução criativa só porque não era a esperada.

## 7. Arte e som

- **Visual:** pixel art no Bob, na cama e nos objetos. A imagem `fase.png` mostra um cenário ilustrado e bem colorido. [No projeto]
- **Cada mundo troca** o cenário, a roupa do Bob, a comida, a cama e a cor da linha. [No projeto]
- **Reações:** tremor de tela, pausas curtas no impacto e o Bob que "pula" ao comer. [No projeto]
- **Música:** existe a do mundo de doces, que hoje toca também no espaço. [No projeto]
- A direção de arte e de som é do artista e do músico. **[Em aberto]** neste documento.

## 8. New Game+

- **[Definido]** A ideia é ter um New Game+, com mais dificuldade, depois de zerar o jogo.
- **[Em aberto]** Todas as regras dele. O Leandro ainda não quer defini-las. Não criar regras nem preparar o código para uma ideia específica.

## 9. Em aberto

- Nome final do jogo.
- Regras do New Game+.
- A ordem dos mundos depois dos doces, e se a lista muda.
- Ajuste fino dos números de fases e estrelas, depois de testar.
- O minigame de cada mundo.
- Se quem sai no meio da fase continua da etapa em que parou.
- O que acontece ao zerar.
- Quais mecânicas são de cada mundo, principalmente do espaço.
- Se as fases de bobzinhos contam entre as 7 de cada mundo ou ficam à parte, e se dão estrelas.
- Se haverá história, e quanto.
- Se os botões da interface vão aparecer nas fases. Hoje estão escondidos de propósito.

## 10. O que o jogo não é

- Não é um jogo de economizar tinta. [Definido]
- Não é um puzzle de resposta única. [Definido]
- Não é um jogo de celular. [Definido]
