# Desenhar Fofo: documento de design (GDD)

*Nome provisório. Versão 6, 28/12/2026: os doces do mapa são metade e fazem parte do mundo.*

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
- As linhas somem ao passar de parte.

### Controles atuais [No projeto]

| Ação | Tecla |
|---|---|
| Desenhar | Botão esquerdo do mouse |
| Borracha: apaga só o pedaço onde passa | Segurar o botão direito do mouse, só ao desenhar |
| Soltar ou parar o Bob | Espaço |
| Apagar todas as linhas | Esc, só ao desenhar |
| Pular a parte, sem ganhar a estrela | M |
| Voltar para o mapa | H |
| Andar no mapa | Clicar onde o Bob deve ir, ou segurar para ele seguir o mouse |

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

- Cada mundo tem **várias fases** (a conta atual usa 7).
- Cada fase é um **compilado de 5 fases menores em sequência**. No projeto elas se chamam **partes** (Part); neste documento, "etapa" é a mesma coisa.
- Cada fase é **focada em mecânicas específicas**.
- Cada etapa completada dá **1 estrela**, então a fase inteira vale 5.
- O jogador **pode pular etapas** se quiser.
- **[Interpretação]** Etapa pulada não dá estrela, e o jogador pode voltar depois para ganhá-la.
- **[Interpretação]** Ao entrar numa fase, o jogador começa na primeira parte sem estrela, e as que já têm estrela são puladas. Com a fase completa, joga todas de novo.
- **[Definido]** O mapa começa pequeno e as fases vão aparecendo conforme o jogador ganha estrelas. Veja "O mapa que cresce".
- Com **X estrelas**, o jogador passa para o próximo mundo. Os valores estão na conta abaixo.

### O mapa (menu principal)

- **[Definido]** O menu é um mapa **visto de cima**. As referências são o **Cuphead** e o **Super Mario 3D World**, do Wii U. O jogador clica e o Bob **vai rolando** até lá.
- **[Interpretação]** Como no Mario 3D World, o Bob anda livre pela ilha, sem ficar preso ao caminho desenhado.
- **[Definido]** As fases são **buracos no chão, como no golfe**. O Bob entra na fase caindo no buraco.
- **[Interpretação]** O Bob só cai se parar no buraco. Passando rápido por cima, ele segue.
- **[Interpretação]** Cada mundo tem o próprio mapa. Uma porta leva ao mundo seguinte.
- **[No projeto]** A bandeira tem o número da fase e fica dourada com todas as estrelas. Embaixo do buraco há uma estrela por parte.
- **[No projeto]** A barraquinha de minigame aparece no mapa com um "?", ainda sem função.
- **[No projeto]** A arte do mapa é provisória: formas simples e desenhos que já existiam.

### O mapa que cresce

- **[Definido]** O mapa **começa bem limitado** e vai abrindo com as estrelas.
- **[Definido]** O jogo **não avisa** o que muda nem com quantas estrelas.
- **[No projeto]** Ao voltar de uma fase, a câmera mostra o pedaço novo crescendo.
- **[No projeto]** A porta do espaço só aparece com 22 estrelas, então ela não entrega o número antes.
- **[Definido]** Por enquanto, só o mapa dos doces é assim. O do espaço fica para depois.

Total de estrelas para cada pedaço dos doces [Interpretação, para ajustar testando]:

| Estrelas | O que aparece |
|---|---|
| 0 | Ilha inicial, com a fase 1 |
| 2 | Fase 2 |
| 5 | Fase 3 |
| 8 | Fase 4, a montanha e, escondido, o buraco secreto |
| 11 | Lago de chocolate, fase 5 e barraquinha |
| 14 | Fase 6 e o primeiro canudo |
| 17 | Fase 7 e o segundo canudo |
| 22 | Porta do espaço e o terceiro canudo |

### O mapa como brinquedo

**[Definido]** Passear pelo mapa já deve ser divertido.

- **Gelatina:** o Bob bate e quica por cima. Se cair num buraco, entra na fase.
- **Árvore:** balança e derruba marshmallows quando o Bob passa perto.
- **Lago de chocolate:** o Bob atravessa devagar, meio afundado, e sai melado. Se parar no meio, afunda e volta para a margem.
- **Canudos:** atalhos que levam o Bob de uma ilha a outra, nos dois sentidos.
- **Montanhas:** ficam transparentes quando o Bob passa por trás.

### Doces do mapa

- **[Definido]** Há **doces coletáveis pelo mundo todo**. Ao pegar todos, **aparece uma estrela no mapa** para o jogador pegar.
- **[Definido]** Alguns doces ficam soltos, mas a maioria **faz parte do mundo**: em árvores, em cima de gelatinas, nos canudos, atrás de montanha e na ilha secreta.
- **[No projeto]** São 18 doces, e doce pego fica salvo e não volta:
  - **5 pendurados em árvores**, um deles na ilha secreta. O Bob esbarra na árvore, o doce cai e aí dá para comer.
  - **4 em cima de gelatinas.** Só dá para pegar quicando.
  - **3 nos canudos**, um em cada. O Bob pega passando por dentro.
  - **1 escondido atrás da montanha** perto da fase 7.
  - **1 no meio do lago de chocolate** e **4 soltos** no chão.
- **[No projeto]** Os doces ficam nos pedaços que abrem com estrelas. Por isso, a estrela só dá para ganhar com o mapa todo aberto e depois de achar a ilha secreta.
- **[No projeto]** O contador mostra só quantos doces já foram pegos. O total entregaria que ainda há mapa para abrir.
- **[No projeto]** A estrela aparece na ilha inicial, com a câmera mostrando, e soma 1 no total.
- Para pôr mais doces, colocar `Scenes/Map/map_candy.tscn` dentro de um pedaço do `Map.tscn`, ou dentro de uma árvore, gelatina ou canudo, e escolher o `place` no Inspector. O jogo conta sozinho.

### O buraco e a ilha secreta

- **[Definido]** Há um **buraco secreto sem nenhum indicativo** de que está ali.
- **[Definido]** Ele leva a uma **ilha secreta, longe das outras**, e a fase secreta fica nela.
- **[No projeto]** Nos doces, o buraco fica atrás da montanha perto da fase 4. A ilha tem outra cor de chão e de mar, e o buraco sem bandeira traz o Bob de volta.
- **[No projeto]** O Bob só vê o buraco quando já está atrás da montanha. As duas montanhas do mapa ficam transparentes, então isso não entrega o segredo.

### Como as fases ficam nas pastas

**[Definido]** Mundo, Level, Part:

```
Levels/
  Candy/
    Map.tscn          o mapa do mundo
    Level 1/
      Part 1.tscn
      Part 2.tscn
```

- **Parte nova:** criar `Part 4.tscn` na pasta da fase. O jogo encontra sozinho.
- **Fase nova:** criar a pasta `Level 9` e colocar um `Scenes/Map/level_hole.tscn` num pedaço do `Map.tscn`, com `level` = 9.
- **Mundo novo:** criar a pasta com um `Map.tscn` e adicionar o mundo em `current_level.gd` e em `level_library.gd` (pasta e estrelas para abrir).
- **Mudar o mapa dos doces:** cada pedaço é um nó `piece_...` dentro de `ground`, com `stars_needed`. O Bob anda sobre os polígonos de `land`. Dá para mover tudo no editor.
- **Lugar longe do mapa:** um `MapPiece` com `camera_area` preenchida, ligado por dois `map_tunnel.tscn`, um em cada ponta.
- **Ver o mapa crescer sem jogar:** rodando pelo editor, a tecla **E** no mapa dá uma estrela de teste, que não é salva.
- **Testar uma parte direto:** em `level_manager.tscn`, escolher mundo, fase e parte no nó `load_level` e rodar a cena com F6.
- **Ganhar todas as estrelas de uma fase:** rodando pelo editor, clicar no botão **TESTE: estrelas** dentro da fase. Essas estrelas ficam salvas.
- O progresso do jogador fica em `user://progress.json`. Apagar o arquivo zera as estrelas.

### Conta das estrelas [Definido, números iniciais]

Por mundo: 7 fases x 5 estrelas = 35, mais até 10 do minigame = **45 estrelas**. Nos 4 mundos: 180. A estrela dos doces do mapa entra como um extra de 1 por mundo.

| Para abrir | Estrelas a mais | Total acumulado | Disponíveis só com fases | Disponíveis com minigames |
|---|---|---|---|---|
| Mundo 2 | 22 | 22 | 35 (precisa de 63%) | 45 (49%) |
| Mundo 3 | 30 | 52 | 70 (74%) | 90 (58%) |
| Mundo 4 | 35 | 87 | 105 (83%) | 135 (64%) |

O total acumulado considera que as estrelas somam entre os mundos. São 140 etapas nos 4 mundos. Existem 33 partes prontas, 26 nos doces e 7 no espaço. A porta do espaço pede 22 estrelas.

### Barraquinha de minigame [Definido]

O minigame ainda não existe no projeto.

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

| Mundo | Fase | Mecânica | Partes | Arquivos antigos |
|---|---|---|---|---|
| **Doces** | 1 | Base | 5 | 1 a 5 |
| | 2 | Pudim | 5 | 6, 7, 8, 12, 13 |
| | 3 | Base, segunda leva | 3 | 9 a 11 |
| | 4 | Pudim, segunda leva | 4 | 14 a 17 |
| | 5 | Chiclete | 2 | 18, 19 |
| | 6 | Portal | 3 | 20 a 22 |
| | 7 | Bobzinhos | 3 | 30 a 32 |
| | 8 (secreta) | Bobzinhos com vácuo | 1 | 33 |
| **Espaço** | 1 | Base | 2 | 1, 2 |
| | 2 | Pudim | 2 | 3, 4 |
| | 3 | Papagaio | 2 | 5, 6 |
| | 4 | Palhaço | 1 | 7 |

**[Interpretação]** O Claude juntou as fases prontas por mecânica. Para completar 5 partes em cada uma das 7 fases dos doces, faltam 10, sem contar a secreta.

- **[Definido]** O jogo tem vários mundos: **doces** (o inicial), **parque de diversões**, **piratas** e **espaço**. A lista vale por enquanto e ainda pode mudar.
- **[Em aberto]** A ordem dos mundos depois dos doces.
- **[No projeto]** Só doces e espaço têm fases. O palhaço (imagem na pasta de circo) e o papagaio (pasta de pirata) já existem, mas hoje aparecem em fases do espaço.
- **[Definido]** O mapa é o menu principal. Ele substituiu o lobby antigo.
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
- Como o mapa do espaço vai crescer.
- O que fica na fase secreta de cada mundo, e se ela conta nas 35 estrelas. Hoje dá 1 estrela.
- O que acontece ao zerar.
- Quais mecânicas são de cada mundo, principalmente do espaço.
- Se as fases de bobzinhos contam entre as 7 de cada mundo ou ficam à parte. Hoje são a fase 7 dos doces e dão estrelas.
- Se haverá história, e quanto.
- Se os botões da interface vão aparecer nas fases. Hoje estão escondidos de propósito.

## 10. O que o jogo não é

- Não é um jogo de economizar tinta. [Definido]
- Não é um puzzle de resposta única. [Definido]
- Não é um jogo de celular. [Definido]
