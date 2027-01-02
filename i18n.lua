local K = shared.Kovak
local S = {}
K.mods.i18n = S

local RAW = [=[
(nenhum alvo permitido)	(no allowed target)
(ninguém)	(nobody)
(faça a sequência ou toque nos botões)	(do the sequence or tap the buttons)
^. Você tem 	. You have 
: grave primeiro (botão Gravar).	: record it first (Record button).
: o alvo tem classe igual ou superior.	: the target has an equal or higher class.
A key salva será apagada. Na próxima execução o painel de key aparece de novo.	The saved key will be erased. The key panel will show again on the next run.
ALVO	TARGET
Abra a aba Conta e cole sua key.	Open the Account tab and paste your key.
Acompanha cada movimento do alvo	Follows every move of the target
Aimbot de câmera	Camera aimbot
Alcance da aura	Aura range
Alcance de busca	Search range
Alcance de reação	Reaction range
Alcance do ESP	ESP range
Alcance	Range
Altura sobre o alvo	Height over target
Alvo de menos vida, fica atrás e ataca; troca ao matar	Lowest-health target: stays behind and attacks; switches on kill
^Alvo eliminado (	Target eliminated (
^Alvo mais perto: 	Nearest target: 
Alvo sem personagem.	Target has no character.
Animações próprias	Custom animations
Animações	Animations
Antecedência do block (s) - perfect block ~0.2	Block lead time (s) - perfect block ~0.2
Antecipação da mira (s)	Aim lead (s)
Anti Fling (limites não calibrados)	Anti Fling (limits not calibrated)
Anti-Void (volta ao último chão seguro)	Anti-Void (returns to the last safe ground)
Apagar calibração	Erase calibration
Calibração apagada.	Calibration erased.
Aperte T para teleportar para onde a câmera olha.	Press T to teleport where the camera looks.
Aprenda a animação do uppercut na aba Calibração, senão a auto-tech nunca dispara.	Learn your uppercut animation in the Calibration tab, otherwise the auto tech never fires.
Aprenda seu uppercut na aba Calibração, senão a Supa Tech nunca dispara.	Learn your uppercut in the Calibration tab, otherwise Supa Tech never fires.
Aprendendo animações	Learning animations
Após a animação do golpe: teleporta em cima do alvo, zera o dash e puxa por 0,2s.	After the move animation: teleports on top of the target, resets the dash and pulls for 0.2s.
Após o 4º M1: pequeno passo atrás opcional e dash frontal (atinge quando o inimigo começa a cair).	After the 4th M1: optional small step back and a front dash (hits when the enemy starts to fall).
Após o uppercut (0,32s): dash e fica deitado 85° sobre o alvo por 0,5s.	After the uppercut (0.32s): dash and lie 85° over the target for 0.5s.
Após o uppercut: dash, trava o personagem e cola deitado nas costas do alvo por ~0,2s.	After the uppercut: dash, lock the character and stick lying on the target's back for ~0.2s.
Após o uppercut: pulo, dash, espiral fechando no alvo, cancela ao colar e dá 3 dashes extras.	After the uppercut: jump, dash, closing spiral onto the target, cancels on stick and does 3 extra dashes.
Assumir que peguei após socar	Assume I grabbed it after punching
Ataca o inimigo mais próximo	Attacks the nearest enemy
Ativar Auto Trashcan	Enable Auto Trashcan
Atraso até o golpe prender (s)	Delay until the move grabs (s)
Aumenta o alcance quando o inimigo vem correndo na sua direção	Increases range when the enemy runs toward you
Aura (outros com o hub também veem)	Aura (others with the hub see it too)
Auto Kill: sem alvo	Auto Kill: no target
Auto Kyoto (animação)	Auto Kyoto (animation)
Auto Skills (rodízio dos golpes gravados)	Auto Skills (rotates recorded moves)
Auto Twisted (animação)	Auto Twisted (animation)
Block desligado	Block off
Block ligado	Block on
Block preditivo (soma a velocidade do inimigo)	Predictive block (adds enemy velocity)
Campo de visão (FOV)	Field of view (FOV)
Click TP (Ctrl + clique, só PC)	Click TP (Ctrl + click, PC only)
Colar no inimigo	Stick to enemy
Corpo arco-íris (visual)	Rainbow body (visual)
Câmera: girar %d° em %.2fs	Camera: turn %d° in %.2fs
Câmera: olhar inimigo %.2fs	Camera: look at enemy %.2fs
%.1fs atrás	%.1fs ago
Câmera: soltar	Camera: release
Dash Q, leve ajuste vertical, flick horizontal linear, correção.	Q dash, slight vertical adjust, linear horizontal flick, correction.
Dash com giro e velocidade guiada até o inimigo (homing).	Dash with spin and guided speed to the enemy (homing).
Dash curvo para alcançar inimigo no ar. Segura frente, dash e gira a câmera em passos.	Curved dash to reach an airborne enemy. Holds forward, dashes and turns the camera in steps.
Dash lateral + giro e dash frontal no alvo.	Side dash + turn and front dash onto the target.
Dash lateral cancelado por uma skill (M1 sozinho não cancela).	Side dash canceled by a skill (M1 alone does not cancel).
Dash para trás ao ser atacado	Dash backward when attacked
^Dash para trás cancelado pela skill 	Back dash canceled by skill 
Dash trás	Back dash
Dash ~0.1s antes de tocar o chão quando você é lançado (precisa do Dash gravado)	Dash ~0.1s before touching the ground when you are launched (needs a recorded Dash)
Deslize lateral rápido com a animação do side dash e dash no fim, para resetar o M1.	Quick side slide with the side dash animation and a dash at the end, to reset M1.
Detecta ataques sem calibrar (animação de ação não repetitiva). Pode dar falso positivo.	Detects attacks without calibration (non-repeating action animation). May give false positives.
^Disparar no Golpe 	Trigger on Move 
^Disponível a partir da classe 	Available from class 
Distância atrás do alvo (studs)	Distance behind target (studs)
Distância atrás do alvo	Distance behind target
Distância do magnet	Magnet distance
Distância	Distance
Duração (s)	Duration (s)
Duração do giro (s)	Turn duration (s)
ESP (nome, vida, distância)	ESP (name, health, distance)
Escolhe teu modo! Dá pra trocar depois (｡♥‿♥｡)	Pick your mode! You can change it later (｡♥‿♥｡)
Esconde seu corpo na SUA tela. O Roblox não deixa o cliente se esconder dos outros jogadores.	Hides your body on YOUR screen. Roblox does not let the client hide from other players.
Espera após jogar (s)	Wait after throwing (s)
Espera após o golpe (s)	Wait after the move (s)
Espera para o golpe prender (s)	Wait for the move to grab (s)
Executor sem hookmetamethod: assistentes por ação indisponíveis.	Executor has no hookmetamethod: per-action assistants unavailable.
Executor sem hookmetamethod: indisponível.	Executor has no hookmetamethod: unavailable.
Executor sem hookmetamethod: não dá para interceptar o dash.	Executor has no hookmetamethod: cannot intercept the dash.
Executor sem hookmetamethod: use o botão manual.	Executor has no hookmetamethod: use the manual button.
Exigir botão direito (PC)	Require right click (PC)
Falha ao baixar ui.lua para recarregar.	Failed to download ui.lua to reload.
^Falha ao carregar o WindUI: 	Failed to load WindUI: 
Falha ao gerar o código.	Failed to generate the code.
Falha ao instalar o hook de remotes.	Failed to install the remote hook.
Falha ao listar servidores.	Failed to list servers.
Falha ao salvar (writefile).	Failed to save (writefile).
Falha ao salvar.	Failed to save.
Farm: sem alvo	Farm: no target
Faz Kill Aura, Supa Tech, Auto Kill, ESP etc. enxergarem os dummies, para você testar	Makes Kill Aura, Supa Tech, Auto Kill, ESP etc. see the dummies so you can test
^Faça SÓ o ataque agora (	Do ONLY the attack now (
Faça a ação	Do the action
Faça a tech inteira, do começo ao fim	Do the whole tech, start to finish
Fica de bruços sobre a cabeça do alvo, rosto virado para ele	Lies face down on the target's head, facing it
Fica vermelho forte quando o inimigo ataca	Turns bright red when the enemy attacks
Fim. Veja os candidatos na aba Emotes.	Done. See the candidates in the Emotes tab.
Flick segmentado de câmera (linear) após 4 M1 e dash; correção no fim.	Segmented (linear) camera flick after 4 M1 and a dash; correction at the end.
Foge para uma plataforma com vida baixa	Escapes to a platform when health is low
Força do pulo	Jump power
Gatilho pela animação que pode ser a do dash (experimental).	Triggered by the animation that may be the dash one (experimental).
Gira em volta do inimigo mais próximo olhando para ele	Circles the nearest enemy while facing it
Golpe 	Move 
Golpe	Move
Grave "	Record "
Heurística de ataque	Attack heuristic
ID inválido ou já existe.	Invalid ID or it already exists.
Idioma salvo. Reabra o hub para aplicar.	Language saved. Reopen the hub to apply.
Igual ao Linear, porém com curva ease-out.	Same as Linear, but with an ease-out curve.
^Indo para servidor com 	Going to a server with 
^Indo para um servidor com 	Going to a server with 
^Infinite Side Dash: botão de dash encontrado: 	Infinite Side Dash: dash button found: 
Intervalo por golpe (s)	Interval per move (s)
Invisibilidade (só no seu cliente)	Invisibility (your client only)
Já em andamento ou sem personagem.	Already running or no character.
Já existe uma gravação em andamento.	A recording is already in progress.
Kakyo (pulo + câmera rápida)	Kakyo (jump + fast camera)
Key inválida.	Invalid key.
Lee (twisted: câmera gira)	Lee (twisted: camera spins)
Leva você a uma plataforma no alto e volta ao desligar	Takes you to a high platform and returns when turned off
Ligue se o hub não conseguir confirmar que você está segurando a lixeira	Turn on if the hub cannot confirm you are holding the trash can
LoopDash de vários giros.	Multi-spin LoopDash.
M1 inicial, flick, dash, contra-flick. Preset Boomy/Flick via parâmetros.	Opening M1, flick, dash, counter-flick. Boomy/Flick preset via parameters.
M1 logo após o ataque inimigo acabar	M1 right after the enemy attack ends
Magnet (colado atrás do inimigo)	Magnet (stuck behind the enemy)
Mesma lógica, mas manual (botão/hotkey): pula e dash na hora, sem esperar animação.	Same logic, but manual (button/hotkey): jumps and dashes right away, without waiting for an animation.
Mini-uppercut e dash curvo para frente.	Mini uppercut and a curved forward dash.
Modo Multi-Turn (vários giros).	Multi-Turn mode (several spins).
Momento do impacto na animação (s)	Impact moment in the animation (s)
Máximo com block aberto (s)	Max time with block held (s)
Na animação do Twisted: mira com previsão de ping, recua suave 6 studs, atravessa jogadores, dash e giro em 4 etapas.	On the Twisted animation: aims with ping prediction, backs off 6 studs smoothly, passes through players, dash and 4-step spin.
Na animação do golpe: espera 0,318s, pula, dash direto e gira o personagem até o alvo (sem câmera). Cancela ao colar.	On the move animation: waits 0.318s, jumps, dashes straight and turns the character to the target (no camera). Cancels on stick.
^Nada capturado para 	Nothing captured for 
Nenhum alvo permitido no servidor.	No allowed target in the server.
Nenhum alvo/dummy por perto.	No target/dummy nearby.
Nenhum local salvo.	No saved location.
Nenhum servidor adequado.	No suitable server.
Nenhum servidor disponível.	No server available.
Nenhum servidor livre.	No free server.
Nenhuma flag de cooldown de dash encontrada no personagem/jogador.	No dash cooldown flag found on the character/player.
Nenhuma lixeira encontrada. Fique perto de uma e registre na aba Trashcan.	No trash can found. Stand near one and register it in the Trashcan tab.
Nenhuma registrada: usando busca genérica por nome (trash/garbage/dumpster).	None registered: using generic name search (trash/garbage/dumpster).
Nenhuma registrada: usando busca genérica por nome.	None registered: using generic name search.
Nenhuma tech própria com esse nome.	No custom tech with that name.
Ninguém perto	Nobody nearby
Ninguém por perto.	Nobody nearby.
Não achei contador de kills no leaderstats.	Could not find a kill counter in leaderstats.
^Não consegui carregar a animação 	Could not load the animation 
Não consegui listar servidores (executor sem acesso).	Could not list servers (executor has no access).
Não deu para tocar.	Could not play it.
^Não encontrado: 	Not found: 
^Não existe: 	Does not exist: 
^Não gravados: 	Not recorded: 
Não identificado: escolha abaixo ou marque os golpes manualmente.	Not identified: pick below or mark the moves manually.
O jogo reseta o WalkSpeed; este modo soma deslocamento por frame. Desligue para usar WalkSpeed direto.	The game resets WalkSpeed; this mode adds displacement per frame. Turn off to use WalkSpeed directly.
Olhar para o inimigo mais próximo	Look at the nearest enemy
Orbit Strafe (circular o inimigo)	Orbit Strafe (circle the enemy)
Orbitar o alvo	Orbit the target
Oreo (pulo + câmera segue)	Oreo (jump + camera follows)
Parry perfeito no M1 inimigo, depois 2 M1 seguidos (Critical -> Black Flash, janela de 4s)	Perfect parry on the enemy M1, then 2 M1 in a row (Critical -> Black Flash, 4s window)
Partículas, anéis, rochas, raios e ondas de choque que vazam para fora do corpo	Particles, rings, rocks, lightning and shockwaves that leak out of the body
Personagem não encontrado.	Character not found.
Personagem não identificado: marque os golpes manualmente ou escolha o personagem.	Character not identified: mark the moves manually or pick the character.
Português	Portuguese
Posição guardada.	Position saved.
Pula, dash para trás e cancela com skill (aéreo).	Jumps, dashes backward and cancels with a skill (aerial).
Puxar até o alvo (s)	Pull to target (s)
PÂNICO: tudo parado e você foi para a zona segura.	PANIC: everything stopped and you went to the safe zone.
Pós-dash (anim 10491993682)	Post-dash (anim 10491993682)
Qualquer alvo (ignorar limite de vida)	Any target (ignore health limit)
Quando a animação do Twisted toca: espera 0,23s, dá um passo atrás e dash.	When the Twisted animation plays: waits 0.23s, steps back and dashes.
Quando toca a animação 12273188754: espera 1,6s, usa a skill 2 e avança 22 studs.	When animation 12273188754 plays: waits 1.6s, uses skill 2 and advances 22 studs.
Quem tem o hub vê os cortes no seu personagem	Anyone with the hub sees the cuts on your character
Reduz qualidade e partículas	Reduces quality and particles
Remove comandos gravados, techs, animações e a lixeira registrada.	Removes recorded commands, techs, animations and the registered trash can.
Repete o fling até o alvo morrer ou sair	Repeats the fling until the target dies or leaves
Requer aprender o uppercut na aba Calibração e gravar a tech Oreo	Requires learning the uppercut in the Calibration tab and recording the Oreo tech
Resgatado para a última posição segura.	Rescued to the last safe position.
Resposta inválida.	Invalid response.
Seguir alvo depois de (s)	Follow target after (s)
Segunda versão do flick: duplo giro curto.	Second flick version: short double spin.
Segura o block quando um inimigo de frente ataca	Holds block when an enemy in front attacks
Segurar depois do golpe (s)	Hold after the hit (s)
Selecione um alvo.	Select a target.
Sem clipboard no executor.	Executor has no clipboard.
Sem efeitos (blur, bloom, cor)	No effects (blur, bloom, color)
Sem neblina	No fog
^Sem permissão para 	No permission for 
Sem personagem.	No character.
^Sem setclipboard no executor. Link: 	Executor has no setclipboard. Link: 
Sem setclipboard: código salvo em KovakHUB_Share.txt	No setclipboard: code saved to KovakHUB_Share.txt
Sentar na cabeça	Sit on head
Server hop indisponível.	Server hop unavailable.
Seu executor não tem hookfunction.	Your executor has no hookfunction.
Seu executor não tem hookmetamethod/getnamecallmethod: não dá para gravar.	Your executor has no hookmetamethod/getnamecallmethod: cannot record.
^Seu executor não tem setclipboard. Link: 	Your executor has no setclipboard. Link: 
Shift Lock off, pula, dash no ar, gira 360° e cai no alvo; religa o Shift Lock.	Shift Lock off, jumps, air dash, spins 360° and lands on the target; turns Shift Lock back on.
Skill 4, dash, vira 180° e skill 1 (sequência do XCZ). Dispara após 4 M1.	Skill 4, dash, turn 180° and skill 1 (XCZ sequence). Fires after 4 M1.
Solitude (TP + ímã)	Solitude (TP + magnet)
Soltar do inimigo	Release from enemy
Speed por CFrame (não reseta)	CFrame speed (does not reset)
Spin Dash Aéreo	Aerial Spin Dash
Suavização	Smoothing
Só para admin/executor.	Admin/executor only.
Só você vê	Only you see it
TP Behind (teleporta atrás do inimigo)	TP Behind (teleports behind the enemy)
TP atrás do inimigo	TP behind enemy
Tech criada por você.	Tech created by you.
Teclado não detectado (mobile?): input virtual pode não chegar ao jogo.	Keyboard not detected (mobile?): virtual input may not reach the game.
Tempo colado (s)	Stick time (s)
Tempo máximo no void (s)	Max time in the void (s)
^Tempo: 	Time: 
Tenta a ultimate com inimigo perto (grave a Ultimate)	Tries the ultimate with an enemy nearby (record the Ultimate)
Tira o Shift Lock, dash, gira o personagem 360° (sem mexer a câmera), mira no alvo e religa o Shift Lock.	Removes Shift Lock, dashes, spins the character 360° (camera untouched), aims at the target and restores Shift Lock.
Top Lay (deitado em cima do inimigo)	Top Lay (lying on the enemy)
Toque curto de block no golpe	Short block tap on the hit
Toque em Continuar para entrar no hub	Tap Continue to enter the hub
Trajetória	Trajectory
Trashcan: nenhuma lixeira encontrada (registre uma na aba Trashcan)	Trashcan: no trash can found (register one in the Trashcan tab)
Trashcan: ninguém abaixo de %d%% de vida	Trashcan: nobody below %d%% health
Trashcan: não consegui confirmar que peguei; tentando outra	Trashcan: could not confirm the grab; trying another
Trashcan: pegando lixeira (alvo %s %d%%)	Trashcan: grabbing a can (target %s %d%%)
Trava a câmera no inimigo dentro do FOV	Locks the camera on the enemy inside the FOV
Uppercut + dash colando no alvo (versão Supa).	Uppercut + dash sticking to the target (Supa version).
Uppercut com empurrão (M1 após o golpe).	Uppercut with a push (M1 after the hit).
Uppercut seguido de flick de câmera e dash.	Uppercut followed by a camera flick and a dash.
Usa Golpe 1-4 gravados no inimigo mais próximo	Uses recorded Moves 1-4 on the nearest enemy
Variante Draconic: vira ~45° e solta o golpe com frente segurada.	Draconic variant: turns ~45° and releases the move while holding forward.
Vida baixa: fugindo para a plataforma.	Low health: escaping to the platform.
Vira seu personagem para o alvo (30 studs)	Turns your character toward the target (30 studs)
Virar para trás em (s)	Turn around at (s)
Void Trap automático	Automatic Void Trap
Void Trap: indo para o void	Void Trap: going to the void
Vou perguntar o idioma na próxima execução.	I will ask for the language on the next run.
^WindUI não carregou: 	WindUI did not load: 
WindUI não criou a janela (já existe uma aberta?).	WindUI did not create the window (is one already open?).
XCZ Tech (botão)	XCZ Tech (button)
Zoom da câmera ilimitado	Unlimited camera zoom
❌ não gravado	❌ not recorded
❌ não gravada	❌ not recorded
a regra não faz nada: coloque animação, texto, cor, som ou empurrão	the rule does nothing: add an animation, text, color, sound or push
alvo	target
código corrompido	corrupted code
código inválido (precisa começar com KOVYN1:)	invalid code (must start with KOVYN1:)
código vazio	empty code
dê um nome	give it a name
^erro ao iniciar 	error starting 
essa tech não tem passos de deslocamento	this tech has no movement steps
^função ausente: 	missing function: 
informe o ID da animação gatilho	enter the trigger animation ID
já executando	already running
lançar para cima	launch upward
módulo arena ausente	arena module missing
nenhum	none
nome já usado por uma tech padrão	name already used by a default tech
não confirmada	unconfirmed
não registrada	not registered
própria	custom
sem personagem	no character
sentar na cabeça	sit on head
só admin/executor	admin/executor only
Atenção: o comando carrega posição/direção gravada.	Warning: the command loads the recorded position/direction.
Câmera: olhar inimigo	Camera: look at enemy
Faça SÓ o ataque agora	Do ONLY the attack now
Tempo colado	Stick time
Gatilho	Trigger
Giro só do personagem	Character-only turn
Defesa	Defense
Punição	Punish
Movimento extra	Extra movement
Combate Ultra	Ultra combat
Desempenho Ultra	Ultra performance
Defesa Ultra	Ultra defense
Fuga de ult	Ult escape
Combate	Combat
Tempo	Time
Ajuste	Tuning
Executar	Run
Cancelar	Cancel
Parar	Stop
" na aba Calibração. Sem isso a função só funciona com teclado (PC).	" in the Calibration tab. Without it the function only works with a keyboard (PC).
. Faça a ação logo depois de tocar em Gravar.	. Do the action right after tapping Record.
 Atenção: o comando carrega posição/direção gravada.	 Warning: the command loads the recorded position/direction.
 gravado (	 recorded (
 chamada(s)).	 call(s)).
 animação(ões) nova(s) aprendida(s).	 new animation(s) learned.
^Animação 	Animation 
^duração 	duration 
Calibração	Calibration
Todas	All
Logo depois do uppercut: dash para frente, espera e flick de 180° (só o personagem), com golpe no melhor momento.	Right after the uppercut: forward dash, wait and a 180° flick (character only), hitting at the best moment.
Quando toca a animação do Lethal: espera 1,7s, pula, sobe 10 studs, dá o dash, vira 180° e volta 180° (só o personagem).	When the Lethal animation plays: waits 1.7s, jumps, rises 10 studs, dashes, turns 180° and back 180° (character only).
Lethal Salto (animação)	Lethal Hop (animation)
Minhas techs	My techs
Outros	Others
Direita	Right
Esquerda	Left
Curva	Curve
azul	blue
vermelho	red
roxo	purple
verde	green
dourado	gold
branco	white
Vermelho	Red
Azul	Blue
Roxo Oco	Hollow Purple
Vazio	Void
Vazio Infinito	Infinite Void
Domínio	Domain
Investida	Charge
Golpe do Infinito	Infinity Strike
Força Infinita	Infinite Power
Dash do Infinito	Infinity Dash
Habilidade A	Ability A
Habilidade B	Ability B
Habilidade C	Ability C
Modelo: M4 estilo Twisted	Template: Twisted-style M4
Modelo: M3 estilo queda	Template: drop-style M3
Modelo em branco	Blank template
Caixa em volta do inimigo: atacando dentro dela, o golpe acerta	Box around the enemy: attack inside it and the hit lands
Alcance do golpe	Hit range
Tempo colado no golpe (s)	Time glued during the hit (s)
Grudado embaixo do inimigo o tempo todo	Stuck under the enemy all the time
Studs abaixo do inimigo	Studs below the enemy
Under Enemy: deitado olhando para cima	Under Enemy: lying, looking up
Under Enemy: bater sozinho	Under Enemy: attack by itself
Velocidade do giro	Spin speed
Raio do giro	Spin radius
Descer quando o inimigo atacar	Drop when the enemy attacks
Câmera no alvo	Camera on target
Trocar de servidor sem alvo	Hop server when there is no target
Segundos sem alvo para trocar	Seconds without target before hopping
Mantém a velocidade em loop (31) para você sair andando mesmo travado.	Keeps speed looping (31) so you can walk away even while stunned.
Também apaga o marcador de stun.	Also deletes the stun marker.
Speed por CFrame (alternativo)	CFrame speed (alternative)
Desligado usa WalkSpeed em loop.	Off uses looped WalkSpeed.
Mantém 31 de velocidade em loop e tira o ragdoll	Keeps speed 31 looping and removes ragdoll
Usa o counter gravado	Uses the recorded counter
Fugir abaixo de (% de vida)	Run away below (% health)
Alvejar dummies (bonecos de treino)	Target dummies (training dolls)
Alvejar dummies	Target dummies
Priorizar menor vida	Lowest health first
Se o Death Counter te pegar, some para bem longe e volta quando o usuário morrer ou o tempo acabar.	If Death Counter catches you, go far away and come back when the user dies or the time runs out.
Tenta levantar o personagem de Ragdoll/FallingDown.	Tries to get your character up from Ragdoll/FallingDown.
Mantém o WalkSpeed escolhido mesmo se o jogo resetar.	Keeps your chosen WalkSpeed even if the game resets it.
Atacar quem tem menos de (% de vida)	Attack players below (% health)
(escaneie perto de uma lixeira)	(scan near a trash can)
Reexecuta o Kovyn ao trocar de servidor.	Runs Kovyn again when you change server.
FPS, ping, tempo, kills, mortes e maior combo.	FPS, ping, time, kills, deaths and best combo.
Na animação do surf, espera 0,6 s e desliza para frente. Use 'Aprender gatilho' no mini painel se não disparar.	On the surf animation, waits 0.6 s and slides forward. Use 'Learn trigger' in the mini panel if it does not fire.
Tudo parado.	Everything stopped.
]=]

local EXACT, PREFIX, TEMPLATES = {}, {}, {}
local MORE_T = [=[
Classe %s	%s class
Tudo parado; voltando em %ds.	Everything stopped; going back in %ds.
Disparar no Golpe %s	Fire on Move %s
%d IDs copiados.	%d IDs copied.
%d lixeira(s) encontrada(s) com o nome atual.	%d trash can(s) found with the current name.
%d lixeira(s) encontrada(s).	%d trash can(s) found.
%d objeto(s) perto. Escolha a lixeira na lista.	%d object(s) nearby. Pick the trash can in the list.
Gravando: %s	Recording: %s
%s. Você tem %ds. AGORA!	%s. You have %ds. NOW!
Nothing captured for %s. Do the action right after tapping Record.	Nothing captured for %s. Do the action right after tapping Record.
Record: %s	Record: %s
%s: ❌ não gravada	%s: ❌ not recorded
❌ não gravado • %s	❌ not recorded • %s
✅ gravado (%d)	✅ recorded (%d)
✅ gravado (%d) • %s	✅ recorded (%d) • %s
%s: grave primeiro (botão Gravar).	%s: record it first (Record button).
Void Trap: indo para o void com %s	Void Trap: heading to the void with %s
Assistindo: %s	Watching: %s
Tempo: %s	Time: %s
Mortes vistas: %s	Deaths seen: %s
Jogadores no servidor: %s	Players in server: %s
Alvo mais perto: %s	Nearest target: %s
Tentativas de ult: %s	Ult attempts: %s
]=]
local function esc(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end

for line in (RAW .. MORE_T):gmatch("[^\n]+") do
    local a, b = line:match("^(.-)\t(.+)$")
    if a and b then
        if a:sub(1, 1) == "^" then
            PREFIX[#PREFIX + 1] = {a:sub(2), b}
        elseif a:find("%%[%%%.%d]*[dsf]") and a:find("%%[%.%d]*[dsf]") then

            local parts, pos = {}, 1
            local pat = "^"
            local reps = {}
            while true do
                local s, e = a:find("%%[%.%d]*[dsf]", pos)
                local lit = a:sub(pos, (s or #a + 1) - 1)
                lit = (lit:gsub("%%%%", "%%"))
                pat = pat .. esc(lit)
                if not s then break end
                pat = pat .. "(.-)"
                pos = e + 1
            end
            pat = pat .. "$"
            local n = 0
            local en = b:gsub("%%[%.%d]*[dsf]", function() n = n + 1 return "\1" .. n .. "\2" end)
            en = (en:gsub("%%%%", "%%"))
            TEMPLATES[#TEMPLATES + 1] = {pat, en}
        else
            EXACT[a] = b
        end
    end
end
local MORE = {
    ["Especial (R)"] = "Special (R)",
    ["Sim"] = "Yes",
    ["Não"] = "No",
    ["Padrão"] = "Default",
    ["Alternar"] = "Alternate",
    ["Direita"] = "Right",
    ["Esquerda"] = "Left",
    ["Aperte o botão de especial"] = "Press the special button",
    ["Block pelo tempo real de cada golpe"] = "Block using each move's real timing",
    ["Usa o tempo e o alcance medidos de cada M1, dash e golpe especial"] = "Uses the measured timing and reach of every M1, dash and special",
    ["M1 depois de bloquear"] = "M1 after blocking",
    ["Solta o block e bate quando seu block segura um golpe"] = "Releases block and hits when your block catches a move",
    ["Aba Executor"] = "Executor tab",
    ["Auto-tech no uppercut (Oreo)"] = "Auto tech on uppercut (Oreo)",
    ["Cada toque no pulo vale no ar."] = "Every jump tap works in the air.",
    ["Desligue no celular"] = "Turn it off on mobile",
    ["Animações próprias, aura, trail, invisibilidade e cortes Sukuna."] = "Custom animations, aura, trail, invisibility and Sukuna slashes.",
    ["Aumenta a hitbox dos inimigos próximos."] = "Enlarges the hitbox of nearby enemies.",
    ["Castiga com M1 logo depois do ataque inimigo."] = "Punishes with M1 right after an enemy attack.",
    ["Escolhe o alvo, fica atrás e ataca até morrer; troca de alvo."] = "Picks a target, stays behind and attacks until it dies, then switches.",
    ["Fling, orbit e mais contra jogadores de classe menor."] = "Fling, orbit and more against lower class players.",
    ["Grave suas techs uma vez e execute com um toque."] = "Record your techs once and run them with one tap.",
    ["Pega lixeiras, teleporta atrás de quem está com pouca vida e joga, em loop."] = "Grabs trash cans, teleports behind low-health players and throws, on loop.",
    ["Posicionamento abaixo do mapa e do inimigo."] = "Positioning under the map and under the enemy.",
    ["Usa a ultimate quando há inimigo perto."] = "Uses the ultimate when an enemy is near.",
    ["Fechar"] = "Close",
    ["Resgatar key"] = "Redeem key",
    ["Copiar Discord"] = "Copy Discord",
    ["Dash esquerda"] = "Left dash",
    ["Dash direita"] = "Right dash",
    ["Golpes de descida perto de alguém: sobe e pula antes de cair."] = "Downward moves near someone: rises and jumps before falling.",
    ["Parar e voltar"] = "Stop and go back",
    ["Recurso exclusivo da classe EXECUTOR."] = "EXECUTOR class only feature.",
    ["Tudo parado."] = "Everything stopped.",
    ["Abaixo do baseplate"] = "Below the baseplate",
    ["Altura sobre o fundo do void (studs)"] = "Height above the void floor (studs)",
    ["Alvejar jogadores"] = "Target players",
    ["Anota as animações de todos; use o botão de copiar nas ferramentas."] = "Logs everyone's animations; use the copy button in the tools.",
    ["Ao dar o dash, vai para cima do alvo mais próximo e usa a ferramenta de agarrar (acha sozinha a que tiver 'grasp' no nome)."] = "When you dash, goes onto the nearest target and uses the grab tool (finds the one with 'grasp' in its name).",
    ["Ao renascer, teleporta para o local da morte."] = "On respawn, teleports to where you died.",
    ["Ao tocar a animação do golpe em você, vai para longe e volta depois."] = "When the move animation plays on you, moves far away and comes back.",
    ["Ao ver a animação de ult de alguém perto: dash para trás e block curto."] = "When a nearby ult animation is seen: back dash and short block.",
    ["Atrasa o que seu personagem manda ao servidor. Afeta dash/techs também."] = "Delays what your character sends to the server. Also affects dash and techs.",
    ["Recuperando vida no alto"] = "Healing up high",
    ["Segurar a mira no arremesso (s)"] = "Keep aim locked on the throw (s)",
    ["Atacando"] = "Attacking",
    ["Acerta de longe: ao atacar, vai até o inimigo no instante do golpe (tamanho abaixo)."] = "Long reach: when you attack, you snap to the enemy at the moment of the hit (size below).",
    ["Ao atacar perto, vai até o inimigo no instante do golpe."] = "Attack nearby and you snap to the enemy at the moment of the hit.",
    ["Auto Kyoto (animação)"] = "Auto Kyoto (animation)",
    ["Auto Twisted (animação)"] = "Auto Twisted (animation)",
    ["Beira da montanha"] = "Mountain edge",
    ["Botão LOCK trava a câmera no inimigo mais perto do centro, com previsão dinâmica."] = "The LOCK button holds the camera on the enemy closest to the center, with dynamic prediction.",
    ["Botões ALVO/DASH (ou X/C): contorna o alvo pelo lado e bate de perto."] = "TARGET/DASH buttons (or X/C): circles the target from the side and hits up close.",
    ["Cada animação nova que você tocar aparece numa notificação; use 'usar último ID'."] = "Each new animation you play shows a notification; use 'use last ID'.",
    ["Clareia o mapa sem mexer em outras configs."] = "Brightens the map without touching other settings.",
    ["Com o botão ligado, a hitbox acompanha quem estiver mais perto."] = "With the button on, the hitbox follows whoever is closest.",
    ["Conta cada vez que a vida de um inimigo perto cai e soma o dano; zera após 2 s sem acertar."] = "Counts each time a nearby enemy loses health and adds up the damage; resets after 2 s without a hit.",
    ["Controlar a hora do dia"] = "Control the time of day",
    ["Cruz roxa no centro da tela."] = "Purple crosshair in the middle of the screen.",
    ["Câmera cinematográfica girando em volta do inimigo mais próximo. Desligue para voltar."] = "Cinematic camera circling the nearest enemy. Turn it off to go back.",
    ["Depois de qualquer dash seu, ignora a colisão com personagens por alguns instantes."] = "After any dash of yours, ignores collision with characters for a moment.",
    ["Desenha o caminho do seu personagem enquanto uma tech roda (admin/executor)."] = "Draws your character's path while a tech runs (admin/executor).",
    ["Desliga partículas, trails e beams de todos exceto você."] = "Turns off particles, trails and beams for everyone but you.",
    ["Destaca em vermelho quem gastou o golpe forte (troca de ferramentas)."] = "Highlights in red whoever spent their strong move (tool swaps).",
    ["Discord copiado."] = "Discord copied.",
    ["Enquanto sua animação de block toca, corpo e câmera miram o inimigo mais próximo."] = "While your block animation plays, body and camera aim at the nearest enemy.",
    ["Esconde a animação do seu block (só no seu cliente)."] = "Hides your block animation (on your client only).",
    ["Esconde os nomes sobre todos os personagens (só no seu cliente)."] = "Hides the names above all characters (on your client only).",
    ["Esferas neon orbitando o inimigo mais próximo."] = "Neon spheres orbiting the nearest enemy.",
    ["FOV do aimbot"] = "Aimbot FOV",
    ["FPS cap (0 = padrão)"] = "FPS cap (0 = default)",
    ["Faça a tech inteira, do começo ao fim. Você tem 8s. AGORA!"] = "Do the whole tech, start to finish. You have 8s. NOW!",
    ["Highlight vermelho abaixo da % escolhida."] = "Red highlight below the chosen %.",
    ["Impede o jogo de reduzir sua velocidade de andar"] = "Stops the game from lowering your walk speed",
    ["Intervalo do TP Behind (s)"] = "TP Behind interval (s)",
    ["Lethal Salto (animação)"] = "Lethal Jump (animation)",
    ["Liga as regras criadas abaixo (gatilho → animação nova + efeitos)."] = "Turns on the rules created below (trigger → new animation + effects).",
    ["Liga o atributo NoDashCooldown do mapa (dash sem esperar)."] = "Turns on the map's NoDashCooldown attribute (dash with no wait).",
    ["Linha vermelha com a previsão do movimento do inimigo mais perto (admin/executor)."] = "Red line predicting the nearest enemy's movement (admin/executor).",
    ["Manda uma mensagem no chat quando seu contador de kills sobe."] = "Sends a chat message when your kill counter goes up.",
    ["Mantém a força do pulo escolhida."] = "Keeps the chosen jump power.",
    ["Mantém você a X studs acima do chão."] = "Keeps you X studs above the ground.",
    ["Mostra há quantos segundos você usou cada ação."] = "Shows how many seconds ago you used each action.",
    ["Mostra sobre a cabeça de cada inimigo as últimas skills (ULT, DC, UPPER ou fim do ID) e há quanto tempo; avisa quando alguém usa ult."] = "Shows each enemy's latest skills above their head (ULT, DC, UPPER or end of the ID) and how long ago; warns when someone uses ult.",
    ["Mostra um botão arrastável: toque para escolher o mais próximo e aplicar a hitbox só nele; toque de novo para soltar."] = "Shows a draggable button: tap to pick the closest and apply the hitbox only to them; tap again to release.",
    ["Muda a cor e o título da barra de vida (cor/título nos campos abaixo)."] = "Changes the health bar colour and title (colour/title in the fields below).",
    ["Muda de direção no ar com o analógico."] = "Change direction in the air with the thumbstick.",
    ["Na animação do Lethal Whirlwind, sobe antes de cair. Aprenda o gatilho se o seu golpe for outro."] = "On the Lethal Whirlwind animation, goes up before falling. Learn the trigger if your move is different.",
    ["Na animação do surf, espera 0,6 s e desliza para frente. Use 'Aprender gatilho' nos ajustes se não disparar."] = "On the surf animation, waits 0.6 s and slides forward. Use 'Learn trigger' in its settings if it does not fire.",
    ["Nada na mira."] = "Nothing in your aim.",
    ["Nível no controle abaixo: 1 partículas/efeitos, 2 + sombras/qualidade mínima, 3 + materiais simples e decals."] = "Level on the control below: 1 particles/effects, 2 + shadows/minimum quality, 3 + simple materials and decals.",
    ["Para as animações de ult conhecidas no seu cliente."] = "Stops known ult animations on your client.",
    ["Para tudo, sobe numa plataforma alta por alguns segundos e volta."] = "Stops everything, goes up to a high platform for a few seconds and comes back.",
    ["Pula sozinho ao tocar o chão enquanto você anda."] = "Jumps on its own when you touch the ground while walking.",
    ["Quando alguém entra na sua frente (sem parede no meio), dá M1 sozinho; repete enquanto ele ficar lá. Não bate se você estiver defendendo ou atordoado."] = "When someone steps in front of you (no wall between), throws M1 on its own and repeats while they stay. Does not hit while you block or are stunned.",
    ["Quando o ataque lento de um inimigo perto termina, você mira e dá M1 no recovery."] = "When a nearby enemy's slow attack ends, you aim and M1 during their recovery.",
    ["Quando você faz o dash lateral, dá o M1 sozinho."] = "When you side dash, throws the M1 on its own.",
    ["Raio do strafe"] = "Strafe radius",
    ["Se o inimigo perto tiver Stunned/Freeze/ComboStun, mira e ataca."] = "If a nearby enemy has Stunned/Freeze/ComboStun, aims and attacks.",
    ["Se você cair abaixo da altura do slider, volta para o último chão seguro."] = "If you fall below the slider height, returns to the last safe ground.",
    ["Segure o círculo azul, arraste até o vermelho e solte"] = "Hold the blue circle, drag to the red one and let go",
    ["Solitude (TP + ímã)"] = "Solitude (TP + magnet)",
    ["Tamanho da hitbox"] = "Hitbox size",
    ["Teleporta atrás do mais próximo, golpeia e volta."] = "Teleports behind the closest one, hits and returns.",
    ["Toca um som quando seu golpe tira vida de um inimigo perto."] = "Plays a sound when your move takes health from a nearby enemy.",
    ["Top 5 com vida e distância."] = "Top 5 with health and distance.",
    ["Troca o campo de visão (slider)."] = "Changes the field of view (slider).",
    ["Troca o som do hit."] = "Changes the hit sound.",
    ["Usa o Counter quando um inimigo próximo inicia uma animação longa (skill)."] = "Uses Counter when a nearby enemy starts a long animation (skill).",
    ["Usar golpes gravados"] = "Use recorded moves",
    ["Use na conta ALT: fica atrás da principal e reseta ao renascer. Defina o nome da principal abaixo."] = "Use on the ALT account: stays behind the main and resets on respawn. Set the main's name below.",
    ["Use na conta PRINCIPAL: quando a alt morre, usa a skill 4 e reseta."] = "Use on the MAIN account: when the alt dies, uses skill 4 and resets.",
    ["Valor do FOV"] = "FOV value",
    ["Velocidade do fly"] = "Fly speed",
    ["Velocidade do strafe"] = "Strafe speed",
    ["Volta à última posição segura se cair no vazio."] = "Returns to the last safe position if you fall into the void.",
    ["XCZ Tech (botão)"] = "XCZ Tech (button)",
    ["Zera a velocidade se alguém tentar te arremessar (acima do limite do slider)."] = "Cancels your velocity if someone tries to launch you (above the slider limit).",
    ["Zera o Y de BodyVelocity que o jogo cria em você."] = "Zeroes the Y of the BodyVelocity the game creates on you.",
    ["Zera o tremor de câmera dos golpes."] = "Removes the camera shake from moves.",
    ["Zera velocidade absurda e desliga colisão de outros jogadores."] = "Cancels absurd velocity and turns off collision with other players.",
    ["Jail"] = "Jail",
    ["Prisão (Jail)"] = "Jail",
    ["Prisão menor"] = "Small jail",
    ["Prisão grande"] = "Big jail",
    ["Prisão maior ainda"] = "Even bigger jail",
    ["Sessão"] = "Session",
    ["sim"] = "yes",
    ["não"] = "no",
    ["no lugar"] = "in place",
    ["sob o chao"] = "under the ground",
    ["Girar (spin)"] = "Spin",
    ["Modo"] = "Mode",
    ["Velocidade"] = "Speed",
    ["Desfazer"] = "Undo",
    ["PARAR"] = "STOP",
    ["VOLTAR"] = "BACK",
    ["LIMPAR"] = "CLEAR",
    ["PADRÃO"] = "DEFAULT",
    ["MOVER: SIM"] = "MOVE: YES",
    ["MOVER: NÃO"] = "MOVE: NO",
    ["  [PAUSADO]"] = "  [PAUSED]",
    ["Arraste os círculos para mudar de lugar"] = "Drag the circles to move them",
    ["(faça a sequência ou toque nos botões)"] = "(do the sequence or tap the buttons)",
    ["nenhum usuário do hub detectado"] = "no hub user detected",
    ["Nada visto ainda. Ligue o monitor e faça M1, dash, skill."] = "Nothing seen yet. Turn the monitor on and do M1, dash, skill.",
    ["Dê um dash para frente"] = "Do a front dash",
    ["Dê um dash para trás (opcional)"] = "Do a back dash (optional)",
    ["Dê um dash para a direita (opcional)"] = "Do a right dash (optional)",
    ["Dê um dash para a esquerda (opcional)"] = "Do a left dash (optional)",
    ["Segure o block por 1s e solte"] = "Hold block for 1s and release",
    ["Use o counter"] = "Use the counter",
    ["Use o golpe 1"] = "Use move 1",
    ["Use o golpe 2"] = "Use move 2",
    ["Use o golpe 3"] = "Use move 3",
    ["Use o golpe 4"] = "Use move 4",
    ["Ative a ultimate (precisa estar pronta)"] = "Activate the ultimate (must be ready)",
    ["Dê UM soco normal"] = "Throw ONE normal punch",
    ["Dash para frente"] = "Front dash",
    ["Dash para trás"] = "Back dash",
    ["Dash para a direita"] = "Right dash",
    ["Dash para a esquerda"] = "Left dash",
    ["Golpe 1"] = "Move 1",
    ["Golpe 2"] = "Move 2",
    ["Golpe 3"] = "Move 3",
    ["Golpe 4"] = "Move 4",
    ["Dash curvo para alcançar inimigo no ar. Segura frente, dash e gira a câmera em passos."] = "Curved dash to reach an airborne enemy. Holds forward, dashes and turns the camera in steps.",
    ["Uppercut + dash colando no alvo (versão Supa)."] = "Uppercut + dash sticking to the target (Supa version).",
    ["Variante Draconic: vira ~45° e solta o golpe com frente segurada."] = "Draconic variant: turns about 45° and releases the move while holding forward.",
    ["Após o 4º M1: pequeno passo atrás opcional e dash frontal (atinge quando o inimigo começa a cair)."] = "After the 4th M1: optional small step back and a front dash (hits as the enemy starts to fall).",
    ["M1 inicial, flick, dash, contra-flick. Preset Boomy/Flick via parâmetros."] = "Opening M1, flick, dash, counter-flick. Boomy/Flick preset through the settings.",
    ["Preset Boomy do Instant Twisted (flick mais curto, linear)."] = "Boomy preset of Instant Twisted (shorter, linear flick).",
    ["Mini-uppercut e dash curvo para frente."] = "Mini uppercut and a curved dash forward.",
    ["Uppercut seguido de flick de câmera e dash."] = "Uppercut followed by a camera flick and a dash.",
    ["3 M1, pulo e uppercut."] = "3 M1, jump and uppercut.",
    ["Segunda versão do flick: duplo giro curto."] = "Second version of the flick: short double turn.",
    ["Uppercut com empurrão (M1 após o golpe)."] = "Uppercut with a shove (M1 after the move).",
    ["Flick segmentado de câmera (linear) após 4 M1 e dash; correção no fim."] = "Segmented (linear) camera flick after 4 M1 and a dash; correction at the end.",
    ["Dash Q, leve ajuste vertical, flick horizontal linear, correção."] = "Q dash, slight vertical adjust, linear horizontal flick, correction.",
    ["Igual ao Linear, porém com curva ease-out."] = "Same as Linear, but with an ease-out curve.",
    ["Modo C-Dash do Instant Lethal."] = "C-Dash mode of Instant Lethal.",
    ["Modo Shift Lock do Instant Lethal."] = "Shift Lock mode of Instant Lethal.",
    ["Modo Multi-Turn (vários giros)."] = "Multi-Turn mode (several turns).",
    ["M1 + dash lateral + flick 180° opcional + dash frontal."] = "M1 + side dash + optional 180° flick + front dash.",
    ["Variante Head First do M1 Reset."] = "Head First variant of M1 Reset.",
    ["Dash em loop com giro de 360°."] = "Looping dash with a 360° turn.",
    ["LoopDash com 180°."] = "LoopDash with 180°.",
    ["LoopDash com 270°."] = "LoopDash with 270°.",
    ["LoopDash de vários giros."] = "LoopDash with several turns.",
    ["Dash lateral cancelado por uma skill (M1 sozinho não cancela)."] = "Side dash canceled by a skill (M1 alone does not cancel).",
    ["Micro Dash cancelado pelo Counter."] = "Micro Dash canceled by Counter.",
    ["Pula, dash para trás e cancela com skill (aéreo)."] = "Jump, back dash and cancel with a skill (aerial).",
    ["Alterna Shift Lock enquanto gira."] = "Toggles Shift Lock while turning.",
    ["Tira o Shift Lock, dash, gira o personagem 360° (sem mexer a câmera), mira no alvo e religa o Shift Lock."] = "Turns Shift Lock off, dashes, spins the character 360° (camera stays still), aims at the target and turns Shift Lock back on.",
    ["Shift Lock off, pula, dash no ar, gira 360° e cai no alvo; religa o Shift Lock."] = "Shift Lock off, jump, air dash, spin 360° and land on the target; Shift Lock back on.",
    ["Dash com giro e velocidade guiada até o inimigo (homing)."] = "Dash with spin and guided speed to the enemy (homing).",
    ["Dois giros de 360° com dash entre eles."] = "Two 360° turns with a dash between them.",
    ["Dash lateral + giro e dash frontal no alvo."] = "Side dash + turn and front dash onto the target.",
    ["Após o uppercut: dash, trava o personagem e cola deitado nas costas do alvo por ~0,2s."] = "After the uppercut: dash, lock the character and stick lying on the target's back for about 0.2s.",
    ["Após o uppercut: pulo, dash, espiral fechando no alvo, cancela ao colar e dá 3 dashes extras."] = "After the uppercut: jump, dash, spiral closing on the target, cancels on contact and does 3 extra dashes.",
    ["Skill 4, dash, vira 180° e skill 1 (sequência do XCZ). Dispara após 4 M1."] = "Skill 4, dash, turn 180° and skill 1 (XCZ sequence). Fires after 4 M1.",
    ["Quando a animação do Twisted toca: espera 0,23s, dá um passo atrás e dash."] = "When the Twisted animation plays: waits 0.23s, steps back and dashes.",
    ["Na animação do Twisted: mira com previsão de ping, recua suave 6 studs, atravessa jogadores, dash e giro em 4 etapas."] = "On the Twisted animation: aims with ping prediction, backs off 6 studs smoothly, passes through players, dashes and turns in 4 stages.",
    ["Na animação do golpe: espera 0,318s, pula, dash direto e gira o personagem até o alvo (sem câmera). Cancela ao colar."] = "On the move animation: waits 0.318s, jumps, dashes straight and turns the character to the target (camera stays). Cancels on contact.",
    ["Mesma lógica, mas manual (botão/hotkey): pula e dash na hora, sem esperar animação."] = "Same logic but manual (button/hotkey): jumps and dashes right away, without waiting for an animation.",
    ["Após o uppercut (0,32s): dash e fica deitado 85° sobre o alvo por 0,5s."] = "After the uppercut (0.32s): dash and lie 85° over the target for 0.5s.",
    ["Skill 1, depois deslize lateral de 20 studs em 0,15s e skill 2."] = "Skill 1, then a 20 stud side slide in 0.15s and skill 2.",
    ["Deslize lateral rápido com a animação do side dash e dash no fim, para resetar o M1 (mira grudada no oponente)."] = "Quick side slide with the side dash animation and a dash at the end to reset M1 (aim stays on the opponent).",
    ["Quando toca a animação 12273188754: espera 1,6s, usa a skill 2 e avança 22 studs."] = "When animation 12273188754 plays: waits 1.6s, uses skill 2 and moves 22 studs forward.",
    ["Quando toca a animação do Lethal: espera 1,7s, pula, sobe 10 studs, dá o dash, vira 180° e volta 180° (só o personagem)."] = "When the Lethal animation plays: waits 1.7s, jumps, rises 10 studs, dashes, turns 180° and back (character only).",
    ["Logo depois do uppercut: dash para frente, espera e flick de 180° (só o personagem), com golpe no melhor momento."] = "Right after the uppercut: front dash, wait and a 180° flick (character only), hitting at the best moment.",
    ["Após a animação do golpe: teleporta em cima do alvo, zera o dash e puxa por 0,2s."] = "After the move animation: teleports on top of the target, resets the dash and pulls for 0.2s.",
    ["Gatilho pela animação que pode ser a do dash (experimental)."] = "Trigger by the animation that may be the dash one (experimental).",
}
for k, v in pairs(MORE) do EXACT[k] = v end
table.sort(PREFIX, function(x, y) return #x[1] > #y[1] end)

function S.tr(s, depth)
    if type(s) ~= "string" or s == "" then return s end
    depth = depth or 0
    if depth > 3 then return s end
    local e = EXACT[s]
    if e then return e end
    for _, t in ipairs(TEMPLATES) do
        local caps = {s:match(t[1])}
        if #caps > 0 then
            return (t[2]:gsub("\1(%d+)\2", function(i) return S.tr(tostring(caps[tonumber(i)] or ""), depth + 1) end))
        end
    end
    for _, p in ipairs(PREFIX) do
        if s:sub(1, #p[1]) == p[1] then return p[2] .. S.tr(s:sub(#p[1] + 1), depth + 1) end
    end
    return s
end

function K.tr(s)
    if K.getLang and K.getLang() == "en" then return S.tr(s) end
    return s
end

function K.trDD(p)
    if not (K.getLang and K.getLang() == "en") or type(p) ~= "table" then return p end
    local rev, vals = {}, {}
    for i, v in ipairs(p.Values or {}) do
        local d = S.tr(v)
        vals[i] = d
        rev[d] = v
    end
    p.Values = vals
    if type(p.Value) == "string" then p.Value = S.tr(p.Value) end
    local cb = p.Callback
    p.Callback = function(v)
        if cb then return cb(rev[v] or v) end
    end
    return p
end

return S
