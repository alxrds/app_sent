# Sent no iOS — tarefas para qualquer IA no Mac

O Sent é um produto separado do Ecossistema Jurídico (app do escritório). **Nada é
compartilhado entre os dois**: repositório, projeto Firebase, chave APNs, app no App Store
Connect, textos e capturas são próprios do Sent. Se algo daqui parecer igual ao
`app_ecossistema`, é cópia — não aponte um para o outro. Leia também o `AGENTS.md` e o `CLAUDE.md` desta pasta.

## Passagem entre Windows e Mac (100% via Git, sem OneDrive)

- O Mac **não usa OneDrive** e só clona os dois apps (`$HOME/dev/_apps/sent_app` e `$HOME/dev/_apps/ejur_app`).
- **Este `SETUP-MAC.md` é a passagem oficial (`PASSAGEM.md`) entre Windows e Mac para este app.**
- **Início da sessão no Mac:** rode `git pull` e siga a seção **`## ➡️ AGORA`** mais recente logo abaixo.
- **Fim da sessão no Mac:** atualize o topo deste arquivo com o que foi feito/enviado (IPA, Transporter, App Store Connect ou pendência), faça `git commit` e **`git push`** para o Windows ficar sabendo no próximo `git pull`.
- Sempre confira também o outro app (`$HOME/dev/_apps/ejur_app`, `git pull` + `SETUP-MAC.md`), porque melhorias saem nos dois juntos.
- O teclado do Mac digita aspas erradas: sempre entregue comandos prontos para **copiar e colar**.

Lições do app do escritório (não repetir):
- **Só iPhone desde o primeiro build.** O 1.0.10 do escritório saiu com iPad e perdemos um
  dia na revisão. Aqui já está `TARGETED_DEVICE_FAMILY = 1` e sem orientações de iPad no
  `Info.plist`; confira antes de cada envio.
- Push e permissões só valem se o `scripts/ipa.sh` gravar o `Runner.entitlements` no
  archive — sempre gerar pelo script, nunca pelo Xcode direto.

## ✅ FEITO NO MAC (10/12): IPA 1.0.18 (23) gerado, conferido e testado no Simulador — falta só o Transporter

- `git pull`, `flutter pub get` (o projeto iOS usa Swift Package Manager, não tem `Podfile`; `pod install` não se aplica),
  `flutter analyze` limpo, 26 testes ok.
- `./scripts/ipa.sh` → `build/ios/ipa/sent.ipa`: br.app.sent **1.0.18**, build **23**, Apple Distribution SK456QD2XZ,
  `aps-environment=production`, `UIDeviceFamily` só `1`, sem orientações de iPad; `NSLocationWhenInUseUsageDescription` e
  `NSMicrophoneUsageDescription` presentes.
- **Testado no Simulador** (iPhone 17 Pro, iOS 27, `demo.sent.app.br`, conversa Mariana Souza; o WhatsApp do demo está desconectado, então
  nada saiu para ninguém — "não confirmou o envio" é o esperado). Toques feitos pela IA com `cliclick` + AppleScript (VS Code com
  permissão de Acessibilidade; a tela do Simulador fica no monitor da esquerda) e prints pelo `xcrun simctl io booted screenshot`:
  - ✅ Localização → "Minha localização atual" (posição simulada com `xcrun simctl location booted set`): balão com o endereço.
  - ✅ Contato: busca (contatos do servidor, não a agenda do iPhone) e envio do cartão. Contato pela busca (Mariana Souza) ok. No cartão o número aparece cru (`+5562900000001`, sem formatação) — o `_CartaoContato` não usa `telefoneFormatado`. E, no Ecossistema, o contato digitado sem DDI saiu como `+11988887777` (sem o 55, vira número dos EUA): o mesmo deve valer aqui — **corrigir no Windows**.
  - ✅ Gravação de 35–60 s: a tela não apagou. ✅ Bloqueio no meio (Cmd+L no DeviceHub) → ao voltar, "Gravação interrompida." com tocar/lixeira/enviar.
  - ✅ ■ Parar e ouvir → prévia. ✅ Velocidade 1× → 1,5× → 2×. ✅ Lixeira pede confirmação ("Descartar áudio não enviado?") e limpa. Nenhum áudio enviado.
  - ⚠️ **O Mac mini não tem microfone** (só saídas de áudio): a gravação gera arquivo vazio (28 bytes) e a prévia diz "Não foi possível tocar
    este áudio". Para testar reprodução e velocidade, o arquivo `Library/Application Support/audio_*.m4a` do app foi trocado por um
    m4a válido (`say` + `afconvert`). O som real gravado só vai ser conferido no TestFlight, num iPhone de verdade.
- **Falta o Alexandre:** enviar o IPA pelo Transporter, criar a versão **1.0.18** no App Store Connect, escolher o build **23** e mandar para revisão.
- Obs. para o Windows: o `pubspec` já estava em `1.0.18+23` com os commits de áudio (tela acesa, Parar e ouvir, velocidade),
  mas este arquivo ainda pedia o 1.0.17 (22). O IPA gerado é o 1.0.18 (23), que inclui o 1.0.17. Lembrar de atualizar o `AGORA` junto com o pubspec.


## ➡️ AGORA (09/12, do Windows): IPA 1.0.17 (22) — Contato, Localização (GPS) e histórico do WhatsApp

- `git pull`, `flutter pub get` e `cd ios && pod install` (pacote novo: `geolocator`).
- `Info.plist` ganhou `NSLocationWhenInUseUsageDescription` (texto em português). Confira que continua só iPhone.
- No Simulador: conversa de WhatsApp → clipe → Localização → "Minha localização atual" (o Simulador simula a posição em
  Features → Location) e Contato (buscar e digitar). Não enviar para cliente real; usar o demo.
- Gerar e enviar o IPA como de costume; anotar aqui e dar `git push`.

## ➡️ AGORA (05/12, do Windows): IPA 1.0.15 (18) — Agendamento de mensagens no chat

> 📌 **PARA O WINDOWS (05/12, do Mac) — dar `git pull` antes de mexer:** corrigida a **barra de status do iPhone** (relógio/ícones brancos sobre fundo claro ao voltar da conversa para a lista). Código novo em `lib/widgets.dart` (`CabecalhoApp` envolvido em `AnnotatedRegion<SystemUiOverlayStyle>` + função `estiloDaBarraDeStatus`) e em `lib/screens/conectar_screen.dart` (mesmo `AnnotatedRegion`). Ícones escuros no tema claro e claros no tema escuro. **pubspec agora em `1.0.15+19`** (a exportação da Apple subiu o build sozinha porque o build anterior já estava no App Store Connect) — o próximo Android precisa sair com build ≥ 19. No Android a barra também passa a seguir o tema; vale conferir no emulador no próximo APK.
>
> ✅ **FEITO NO MAC (05/12):** `flutter analyze` limpo, 22 testes ok, roteiro completo testado no Simulador (iPhone 17 Pro, `demo.sent.app.br`) e **IPA 1.0.15 (19) gerado e conferido, já com a correção da barra de status** (br.app.sent, Apple Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`). Prints novos da loja: `design/app-store/iphone-6.3/08.png` e `09.png`. **Falta só o Alexandre**: enviar `build/ios/ipa/sent.ipa` (build **19**) pelo Transporter, escolher o build **19** na versão 1.0.15 (não o 18, que saiu sem a correção), adicionar os prints 08 e 09 e mandar para revisão. Detalhes no Registro (fim do arquivo).


> **Novidade pronta no backend (já no ar em produção no Sent e na UAU) e nos dois apps Flutter (`1.0.15+18`).** Substitui qualquer IPA anterior ainda não enviado (já inclui tudo da 1.0.14 e da aba Agendamentos abaixo).
>
> O que entrou na **1.0.15**:
> - **Agendamento de mensagens no chat** (`lib/screens/agendadas_sheet.dart` + barra acima do compositor):
>   - Botão **`Agendar envio`** em pílula ao lado de **`Sugerir resposta`** (mesma barra com rolagem horizontal, sem poluir a tela do celular).
>   - Agenda texto e também arquivos (imagem, vídeo, áudio, PDF/documento), **sem limite de 14 dias**.
>   - Atalhos rápidos (`+1 hora`, `Amanhã 09:00`, `Segunda 09:00`) + data e hora livres em português.
>   - Opção **`Cancelar automaticamente se o cliente responder antes`** (desmarcada por padrão; se o cliente falar antes, o servidor cancela e registra nota interna).
>   - Quando existe pendência na conversa, aparece uma **faixa recolhida de 1 linha** acima do compositor (toca para abrir a folha com **`Editar`**, **`Enviar agora`** e **`Cancelar`**).
>   - Na lista de conversas, ícone discreto de relógio nas conversas com envio agendado.
>
> ```bash
> cd "$HOME/dev/_apps/sent_app" && git pull && flutter pub get && flutter analyze && flutter test
> grep -n "^version" pubspec.yaml   # 1.0.15+18
> ./scripts/ipa.sh
> ```
>
> **Teste no Simulador (`demo.sent.app.br`, código `ZYZB9DQ6` — nunca empresa real):**
> 1. Abrir uma conversa no demo e conferir a barra acima da caixa de texto: pílula **`Sugerir resposta`** + **`Agendar envio`** sem estourar a largura da tela.
> 2. Tocar em **`Agendar envio`** → testar agendar uma mensagem de texto para uma data futura (com a opção de cancelar se o cliente responder antes), conferir que a faixa de 1 linha aparece acima do compositor e o ícone de relógio aparece na lista de conversas.
> 3. Tocar na faixa → testar **`Editar`** e depois **`Cancelar`** (para não deixar lixo pendente no demo).
> 4. Conferir no IPA: `CFBundleShortVersionString` = **1.0.15**, `CFBundleVersion` = **18**, `aps-environment=production`, `UIDeviceFamily` só `1`.
> 5. O Alexandre cria a versão **1.0.15** no App Store Connect e envia pelo Transporter.
>    - **Novidades desta versão:** `"Agendamento de mensagens no WhatsApp direto na conversa (texto ou arquivo, sem limite de dias, com opção de cancelar automaticamente se o cliente responder antes), agendamentos no celular, datas na conversa como no WhatsApp, selecionar só um trecho da mensagem para copiar e edição/exclusão de mensagens enviadas."`
> 6. **Ao terminar no Mac:** registre aqui o que foi feito/enviado, dê `git commit` e **`git push`**. Conferir também o **Ecossistema Jurídico 10.0.15 (20)** em `$HOME/dev/_apps/ejur_app` (`git pull` + `SETUP-MAC.md`).

## (anterior — 25/11, do Windows): IPA 1.0.14 (17) — já incluído na 1.0.15 acima

> O Alexandre vai fazer o build do iPhone hoje. O Android 1.0.14 já está na UAU Store. Vai junto tudo o que ainda não
> foi para o iPhone: a **aba Agendamentos** (seção logo abaixo, a do 1.0.12, com o roteiro de teste), **editar, apagar
> para todos e ver o original** pela seta do balão (23/11) e o **separador de dia como no WhatsApp** ("Hoje", "Ontem",
> dia da semana ou "15/11/2026"; chip no topo ao rolar que some 1,5 s depois de parar; 25/11) e **Selecionar texto** no menu de segurar a mensagem
> (marca só um trecho, como nome ou CPF, e copia; 25/11).
>
> ```bash
> cd "$HOME/dev/_apps/sent_app" && git pull && flutter pub get && flutter analyze && flutter test
> grep -n "^version" pubspec.yaml   # 1.0.14+17
> ./scripts/ipa.sh
> ```
> Testar no Simulador o roteiro da aba Agendamentos (abaixo) o chip do dia numa conversa longa e o Selecionar texto (segurar uma palavra e copiar só ela). Conferir no IPA versão
> **1.0.14**, build **17**, `aps-environment=production`, `UIDeviceFamily` só `1`. O Alexandre cria a versão 1.0.14 no
> App Store Connect e envia pelo Transporter. Novidades: "Agendamentos no celular (semana, pré-reservas, horários que se
> repetem), datas na conversa como no WhatsApp, selecionar só um trecho da mensagem para copiar, e mensagens enviadas podem ser editadas ou apagadas."

## ➡️ AGORA (20/11, do Windows): IPA 1.0.12 (15) — aba Agendamentos

> **Aba Agendamentos nova (pedido do Alexandre, 19–20/11).** O Android 1.0.12 já está na UAU Store. O que muda no iPhone:
> - Aba **Agendamentos** entre Conversas e Perfil (mesmo nome do sistema): semana com os dias, "Próximos 30 dias", aviso de pré-reservas e os horários bloqueados do dia.
> - Tocar num horário: Confirmar (mostra a mensagem que vai para o cliente antes de enviar), Concluído, Faltou,
>   Cancelar (só este ou este e os próximos quando repete), Editar, Abrir conversa.
> - Botão **Agendar** (+) e, dentro da conversa, ícone de agenda no topo: novo horário com cliente, serviços,
>   **um ou mais responsáveis**, horário, situação e **repetição** (toda semana, a cada 2 semanas, todo mês; até uma data ou N vezes).
> - Notificação "Pré-reserva para confirmar" abre o horário.
>
> ```bash
> cd "$HOME/dev/_apps/sent_app" && git pull && flutter pub get && flutter analyze && flutter test
> grep -n "^version" pubspec.yaml   # 1.0.12+15
> ./scripts/ipa.sh
> ```
> Simulador no demo do Sent (código de revisão `ZYZB9DQ6`, empresa `demo.sent.app.br`): aba Agendamentos abre na semana atual
> (o demo tem horários fictícios em novembro), tocar num horário abre o detalhe, criar um horário com "Toda semana, 3
> vezes" e depois **cancelar este e os próximos** para não sujar o demo. Conferir que nada sai da tela (seletores de
> data e hora em português). Conferir no IPA versão **1.0.12**, build **15**, `aps-environment=production`,
> `UIDeviceFamily` só `1`. O Alexandre cria a versão 1.0.12 no App Store Connect e envia pelo Transporter. Texto de
> novidades: "Agendamentos no celular: veja os horários da semana, confirme pré-reservas, marque e remarque atendimentos,
> inclusive os que se repetem." Capturas: se quiser, trocar uma pela aba Agendamentos (demo).

## Feito antes (14/11 tarde, do Windows): novo IPA 1.0.8 (10) — substitui o (9)

> **Mensagem apagada pelo cliente continua aparecendo (14/11, pedido do Alexandre).** O app trocava o
> conteúdo por "Mensagem apagada"; a regra é a do painel web: o que recebemos fica visível, só ganha a marca
> 🚫 "apagada" no rodapé do balão. O Android já está na UAU Store com isso.
>
> ```bash
> cd "$HOME/dev/_apps/sent_app" && git pull && flutter pub get && flutter analyze && flutter test
> grep -n "^version" pubspec.yaml   # 1.0.8+10
> ./scripts/ipa.sh
> ```
> Simulador no demo do Sent: se houver mensagem com `apagada_em` no demo, conferir que mostra o conteúdo + "apagada"
> no rodapé (se não houver, pedir ao Windows para marcar uma de teste no demo). Conferir no IPA versão **1.0.8**,
> build **10**, `aps-environment=production`, `UIDeviceFamily` só `1`. O Alexandre envia pelo Transporter e, na
> versão 1.0.8 do App Store Connect, troca a compilação para **1.0.8 (10)** (se a (9) já foi para revisão, "Remover
> da revisão" e trocar). Mesmo texto de novidades. Capturas não mudam.

## ➡️ PRÓXIMO (14/11, do Windows): iOS 1.0.8 (9) — conversa abre no fim + botão para descer

> **São DOIS builds, não um.** A mesma melhoria entrou nos dois apps:
> - **Sent 1.0.8 (9)** — este arquivo, abaixo.
> - **Ecossistema Jurídico 10.0.12 (15)** — `SETUP-MAC.md` do `ejur_app` (`git pull` lá também;
>   tarefa no topo).

Último iOS do Sent na loja: 1.0.5. A 1.0.6 e a 1.0.7 saíram só no Android. O que muda no iPhone
desde a 1.0.5:
- **Conversa abre na última mensagem.** Em conversa longa (vários dias) ela abria no meio e era
  preciso rolar até o fim para escrever. A lista agora começa de baixo, como no WhatsApp.
- **Botão com setinha para descer:** redondo, no canto de baixo à direita, aparece quando a
  pessoa sobe a conversa; um toque desce até a última mensagem. Com bolinha colorida quando
  chega mensagem nova enquanto ela está lá em cima (substituiu o antigo texto "Novas mensagens").
- **Documento com legenda** (1.0.7 do Android): mostra o cartão "Planilha (XLSX)" / "PDF" para
  abrir e a legenda embaixo.
- Acentos corrigidos nos avisos de áudio. (O ícone de notificação da 1.0.6 é só do Android.)

```bash
cd "$HOME/dev/_apps/sent_app" && git pull
flutter pub get && flutter analyze && flutter test   # tudo limpo
grep -n "^version" pubspec.yaml                       # 1.0.8+9
```

1. Simulador (iPhone 17 Pro) no **demo do Sent** (nunca empresa real; Empresa `demo.sent.app.br`,
   código fixo `ZYZB9DQ6`, se não valer mais pedir um ao Windows): abrir a conversa com mais
   mensagens (Mariana Souza) e conferir que **abre na última**; subir bastante → aparece o botão
   redondo com a seta → tocar → desce até o fim e o botão some. Conferir que o botão não fica por
   baixo da caixa de escrever, do teclado nem da barra de baixo do iPhone. Conferir também a busca
   na conversa (lupa) e tocar numa mensagem citada (vai até a original): a lista foi invertida.
   Nada enviado.
2. `./scripts/ipa.sh` (nunca pelo Xcode direto) → conferir no IPA versão **1.0.8 (9)**,
   `aps-environment=production`, `UIDeviceFamily` só `1` → Transporter.
3. App Store Connect → Sent → **+ Versão** 1.0.8 → build 1.0.8 (9) → "Novidades desta versão":
   > Conversas longas agora abrem direto na última mensagem. Subiu para ler o histórico? Toque
   > na setinha para voltar ao fim. Documentos enviados com legenda aparecem com o arquivo para
   > abrir e a legenda embaixo.
   → Enviar para revisão (informação de revisão = a mesma da 1.0.5).
4. Registrar abaixo (commit + push).

## (feito) Primeiro build do iOS com push (22/10)

```bash
ECO="$HOME/dev/ECOSSISTEMAS"
git clone https://github.com/alxrds/app_sent.git "$ECO/_SENT/app_sent"
cd "$ECO/_SENT/app_sent" && flutter pub get && flutter analyze && flutter test
```

Já pronto no código (commit 7bb0f99): Firebase próprio **`sent-f3fb8`** com o app iOS
`br.app.sent` cadastrado, `ios/Runner/GoogleService-Info.plist` no target,
`Runner.entitlements` só com `aps-environment`, `UIBackgroundModes` remote-notification,
só iPhone e `scripts/ipa.sh` (liga `IOS_PUSH_ENABLED=true`). Versão 1.0.3+4.

1. **Chave APNs própria do Sent** (não usar a `HT4RSBKU7H`, que é do app do escritório):
   developer.apple.com → Certificates, IDs & Profiles → **Keys** → `+` → nome "Sent APNs",
   marcar **Apple Push Notifications service (APNs)** → baixar o `.p8` (só baixa uma vez) e
   anotar o Key ID. Guardar o `.p8` em `_SENT/app_sent/_firebase/` (fora do git) e uma cópia
   segura no OneDrive pessoal do Alexandre.
2. **Enviar a chave ao Firebase do Sent**: console.firebase.google.com → projeto **Sent** →
   engrenagem → Configurações do projeto → **Cloud Messaging** → app iOS `br.app.sent` →
   Chave de autenticação de APNs → Enviar (`.p8`, Key ID, Team ID `SK456QD2XZ`).
3. **App Store Connect**: criar o app **Sent** (bundle `br.app.sent`). Se o App ID ainda não
   existir, a primeira exportação do `ipa.sh` cria e ativa o push sozinha.
4. `./scripts/ipa.sh` → conferir no IPA: `aps-environment=production`, o
   `GoogleService-Info.plist` com `sent-f3fb8` e `UIDeviceFamily` só `1` → Transporter →
   TestFlight (grupo interno).
5. **Testar push no iPhone**: conectar o app num tenant do Sent (Meu perfil → Aplicativo no
   celular → código) e pedir ao Windows uma notificação de teste pelo servidor. O demo do
   Sent não tem WhatsApp ligado.

## (feito) Capturas de tela da App Store (22/10)

Textos da loja já prontos em `design/app-store/textos.md` (o Windows cola no App Store Connect).
Falta só o que o Simulador faz:

1. `git pull`. Rodar o app no Simulador **iPhone 17 Pro** (tela 6,3", 1206×2622 — foi o tamanho
   aceito no app do escritório; 1320×2868 foi recusado no quadro "Dynamic Island").
2. Conectar no **demo do Sent** (dados fictícios): Digitar código → Empresa `demo.sent.app.br`,
   código `ZYZB9DQ6`. Nunca em empresa real.
3. Tirar, nesta ordem, e salvar em `design/app-store/iphone-6.3/01.png` … `06.png`:
   1. Lista de conversas (aba Fila ou Todas, com várias conversas).
   2. Conversa aberta com troca de mensagens (texto e uma foto ou documento).
   3. Respostas rápidas abertas sobre a conversa.
   4. Transferir conversa (lista de atendentes e setores).
   5. Chat Interno da equipe.
   6. Tela de conexão (ler QR Code / digitar código) — desconectar antes, conectar de novo depois.
4. Conferir que nenhuma captura mostra iPad, barra de depuração ("DEBUG") ou dado real.
5. Commit + push e registrar abaixo.

Também mudou (22/10, Windows): textos de permissão do `Info.plist` falam em "empresa" (antes
"escritório"). Só valem no próximo build — **não gerar build novo agora**, o 1.0.4 (5) já está na
revisão; entra junto na próxima versão.

## Para o Windows: publicar na App Store (22/10)

Todo build enviado pelo Transporter cai no TestFlight. Não há como evitar isso, mas não é
obrigatório liberar para testadores: dá para escolher o build direto na versão da App Store
e enviar para revisão. O Windows conduz esta parte com o Alexandre no App Store Connect
(navegador), como foi no app do escritório:

1. **Página do Sent na loja**, tudo próprio do Sent (nada copiado do ejur):
   - descrição, palavras-chave, categoria (Negócios) e URL de suporte;
   - política de privacidade `https://sent.app.br/politica-de-privacidade.html` e o
     questionário de privacidade do app;
   - classificação etária, preço (grátis) e países;
   - "Informação de revisão": no app, **Digitar código** → Empresa `demo.sent.app.br`, código
     **`ZYZB9DQ6`** (próprio do Sent, criado em 22/10; entra como o admin fictício do demo).
2. **Capturas de iPhone 6,9"** (1320×2868), tiradas do Simulador logado no **demo do Sent**,
   nunca em cliente real. O Simulador só existe no Mac: o Windows prepara o demo e anota aqui
   quais telas quer; o Mac tira e faz commit em `design/app-store/iphone-6.9/`.
3. **Teste em iPhone real (recomendado, não obrigatório):** push e leitor de QR do Sent
   nunca rodaram num iPhone e o Simulador não testa nenhum dos dois. Enquanto os itens 1 e 2
   são preenchidos, liberar o build num grupo do TestFlight com um cliente do Sent que use
   iPhone (como foi com a Dra. Daniella no ejur). Se o Alexandre preferir pular, enviar
   direto: o push do ejur, feito do mesmo jeito, passou na revisão.
4. Selecionar o build **1.0.4 (5)** na versão 1.0.4 e enviar para revisão. Registrar aqui.

## Regras

- Código só pelo GitHub: `git pull` antes, commit e `git push` depois.
- Registre cada etapa no "Registro" abaixo (commit + push): é assim que o Windows fica sabendo.

## Registro

- **2026-10-22 (Windows)** — Firebase próprio `sent-f3fb8` (criado pelo Alexandre); apps Android e iOS
  `br.app.sent` cadastrados pela API. Android 1.0.3 com push na UAU Store. iOS preparado (7bb0f99).
  Decisão do Alexandre: Sent e ejur separados em tudo, inclusive a chave APNs.
- **2026-10-22 (Mac)** — Passos 1, 2 e 4 do PRÓXIMO. Chave APNs própria "Push Sent" criada
  (Sandbox & Production, Team Scoped) e enviada ao Firebase `sent-f3fb8`; o `.p8` e o Key ID
  ficam só no Mac, em `_firebase/` (fora do git — ver `_firebase/LEIA-ME.txt`). `flutter analyze`
  limpo, 18 testes ok. IPA **1.0.4 (5)** gerado com `./scripts/ipa.sh` (a exportação registrou o
  App ID `br.app.sent` com push). Conferido no IPA: `aps-environment=production`,
  `GoogleService-Info.plist` do `sent-f3fb8`, `UIDeviceFamily` só `1`. Falta: criar o app no
  App Store Connect (passo 3), enviar pelo Transporter e liberar no grupo interno; depois
  testar push no iPhone (passo 5). Cópia do `.p8` no OneDrive pessoal: a fazer pelo Alexandre.
- **2026-10-22 (Windows)** — Código de revisão próprio do Sent criado no demo (`APP_REVISAO_CODIGO=ZYZB9DQ6`,
  `APP_REVISAO_EMAIL=admin@demo.sent.app.br`, só dados fictícios) e testado. Próximo: o Alexandre cria o app
  no App Store Connect (passo 3); depois o Mac envia o 1.0.4 (5) pelo Transporter.
- **2026-10-22 (Windows)** — App **Sent** criado no App Store Connect pelo Alexandre (aparece como "iOS 1.0
  Preparar para envio"). **Mac: enviar o IPA 1.0.4 (5) pelo Transporter** e liberar no grupo interno do
  TestFlight; registrar aqui. A versão da loja foi criada como 1.0 — o Windows pede ao Alexandre para trocar
  para 1.0.4 (precisa bater com o build). Países: só Brasil (evita a exigência de comerciante da UE).
- **2026-10-22 (Windows)** — Build 1.0.4 (5) no TestFlight, revisão beta do grupo externo "Clientes" pendente
  (o interno "Equipe UAU" já instala). Textos da loja em `design/app-store/textos.md`; permissões do
  `Info.plist` trocadas para "empresa" (próximo build). Mac: capturas (seção PRÓXIMO acima).
- **2026-10-22 (Mac)** — Capturas tiradas em `design/app-store/iphone-6.3/01.png`…`06.png` (Simulador iPhone 17 Pro,
  1206×2622, barra de status 9:41, demo do Sent pelo código `ZYZB9DQ6`, sem "DEBUG" e sem iPad). Ressalvas para o
  Windows: **01** usa a aba Fila (só 2 conversas), porque a Todas mostra duas conversas de teste reais, "uau"
  ("teste") e "alexandre" ("ou"), de 21/10 — foram encerradas pelo app, mas a Todas lista encerradas também; apagar
  no demo e refazer a 01 com a Todas se quiser mais conversas. **02** (Mariana Souza) não tem foto nem documento:
  nenhuma conversa do demo tem anexo. **03**: as respostas rápidas do demo falam em "escritório" e têm o marcador
  "[endereço]" — vale corrigir no demo e refazer. Simulator.app não está instalado; o app foi guiado por um teste de
  integração temporário (não versionado) e as capturas saem de `xcrun simctl io ... screenshot`.
- **2026-10-22 (Windows)** — Alexandre envia a 1.0.4 com as 6 capturas como estão. Para a próxima versão: refazer a
  **03** (o demo agora tem "Endereço da loja", sem "escritório") junto com o build que leva as permissões novas.
- **2026-10-23 (Windows)** — Conversa mostra "Este vídeo/áudio/foto não pôde ser baixado do WhatsApp. Peça para o cliente
  enviar de novo." quando o servidor marca a mídia recebida com erro (já no ar nos 5 painéis). Só código: entra no
  próximo build, sem gerar build só por isso.
- **2026-10-22 (Windows)** — 1.0.4 (5) enviado para revisão da App Store pelo Alexandre (~23:13). Login da revisão:
  usuário `demo.sent.app.br`, senha `ZYZB9DQ6`.
- **2026-10-27 (Windows)** — **1.0.4 aprovado e publicado na App Store**: https://apps.apple.com/br/app/sent/id6825603485 (id 6825603485). Links atualizados no site do Sent, na UAU Store (`config/apps.php` → `ios`), na home da UAU e na Ajuda do Sent.
- **2026-11-03 (Windows)** — 1.0.5 (6): sugestão de resposta / melhorar meu texto na conversa (servidor
  do Sent 80d9971). Android 1.0.5 na UAU Store (assinatura conferida, 1.0.4 em
  /root/backups/sent-app-1.0.5-2026-11-03/). iOS: tarefa no topo deste arquivo.
- **2026-11-03 (Mac)** — iOS **1.0.5 (6)** gerado pelo `scripts/ipa.sh`: IPA conferido (br.app.sent, Apple
  Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`). Testado no Simulador (iPhone 17
  Pro) no `demo.sent.app.br` com o código fixo `ZYZB9DQ6`, conversa "Cliente Teste VIP": **Sugerir resposta** e
  **Melhorar meu texto** funcionam ("reservado ja manda o pix q entrego sabado de manha" → "Mariana, já deixei a
  geladeira reservada. Você prefere pagar por Pix, cartão em até 10x sem juros ou boleto? A entrega fica para
  sábado de manhã."). Faixa com código idêntico ao do ejur, conferida lá acima do teclado. Falta o Alexandre enviar
  pelo Transporter e mandar a versão 1.0.5 para revisão. No ejur o "Melhorar meu texto" mudou um fato do rascunho
  (detalhes no `SETUP-MAC.md` de lá) — vale conferir o prompt do copiloto do Sent também. **Caminhos no Mac
  mudaram**: `~/dev/_apps/sent_app` (este) e `~/dev/_apps/ejur_app`.
- **2026-11-03 (Windows)** — Corrigido no servidor o "Melhorar meu texto" que trocava fato do rascunho pela
  conversa (achado do Mac no ejur): agora o rascunho é a verdade e a conversa só dá o tom e o nome. No ar em Sent
  3f876dd, Segati c7729ba, DIOGO dcac7ce, ejur f543aec e UAU 279c5f9; testado no demo com "o processo ta parado
  esperando o juiz…" → "Mariana, o processo está parado, aguardando o juiz. Assim que sair a decisão, te aviso.".
  **Não precisa de build novo**: os IPAs 1.0.5 (6) e 1.0.11 (13) já gerados valem. Caminhos novos no Mac anotados.
- **2026-11-03 (Mac)** — Capturas para a 1.0.5 em `design/app-store/iphone-6.3/` (1206×2622, 9:41, demo pelo
  `ZYZB9DQ6`): **03 refeita** (respostas rápidas agora mostram "Endereço da loja — Av. Brasil, 1500, Centro" e
  "Horário de atendimento") e **07 nova, opcional**: conversa com "Melhorar meu texto" e a sugestão da IA na
  caixa, para mostrar a novidade na loja. As outras (01, 02, 04–06) seguem iguais. Atenção: a conversa da Mariana
  agora se chama **"Cliente Teste VIP"** no demo (aparece no topo da 03 e da 07); se preferir "Mariana Souza" na
  loja, renomear no demo e pedir as duas de novo. O aviso de notificação do iOS foi respondido pelo próprio teste
  temporário (mock do canal do `flutter_local_notifications`), por isso não aparece.
- **2026-11-03 (Windows)** — Demo do Sent acertado: a cliente voltou a se chamar **"Mariana Souza"** (estava
  "Cliente Teste VIP") e saiu a mensagem de teste "não enviada" de hoje da conversa dela. **Pedido ao Mac:**
  refazer as capturas **03 e 07** (mesmo roteiro; na 07, apagar a sugestão anterior antes e gerar de novo) e
  conferir que o nome no topo é "Mariana Souza". As demais ficam como estão.
- **2026-11-03 (Mac)** — Capturas **03 e 07 refeitas** com o demo acertado: topo "Mariana Souza" nas duas. 03 =
  respostas rápidas ("Endereço da loja", "Horário de atendimento"); 07 = sugestão gerada de novo ("Mariana, você
  pode pagar via Pix, cartão em até 10x sem juros ou boleto. Qual forma prefere?") com "Melhorar meu texto". A
  sugestão ficou só na caixa (apagada no fim, nada enviado). Demais capturas inalteradas.
- **2026-11-14 (Mac)** — 1.0.8 (9) testado no Simulador (iPhone 17 Pro, `demo.sent.app.br`, conversa "Mariana
  Souza"). Para ter conversa longa e citação, o Mac **enviou no demo 15 mensagens de teste + 1 resposta citando**
  ("Mensagem de teste N do iPhone…", com autorização do Alexandre). ⚠️ A Mariana é a conversa das capturas 02, 03 e
  07 da App Store: **limpar essas mensagens no demo** antes de tirar capturas novas. Resultado: abre na última
  mensagem; botão aparece ao subir e desce até o fim; acima da faixa da IA e da caixa; citação rola até a original;
  busca filtra. **Mesmo bug corrigido do ejur** (mensagem duplicada a cada consulta quando a ordem por data não bate
  com a ordem dos ids → GlobalKey duplicada): `_ultimoId` = maior id e novas = ids ainda não conhecidos. Teste
  passou sem nenhum erro. **Para o Windows**: o Android 1.0.8 da UAU Store saiu sem essa correção. **IPA ainda não
  gerado**: a Apple pede aceite do contrato novo do Developer Program (detalhes no `SETUP-MAC.md` do ejur).
- **2026-11-14 (Mac)** — Contrato da Apple aceito. IPA **1.0.8 (9)** gerado com a correção (2f7709d): br.app.sent,
  Apple Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`. Falta o Alexandre enviar pelo
  Transporter e mandar a versão 1.0.8 para revisão.
- **2026-11-14 (Mac)** — IPA **1.0.8 (10)** gerado (921aa89, mensagem apagada continua visível; inclui a correção
  2f7709d): br.app.sent, Apple Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`.
  `flutter analyze`/`flutter test` limpos. **Não deu para ver a marca "apagada"**: nenhuma das 16 conversas do
  demo.sent.app.br tem mensagem apagada (nenhum erro na varredura). **Para o Windows**: marcar uma mensagem de teste
  como apagada no demo (fora da Mariana, que aparece nas capturas) para o Mac conferir.
- **2026-11-14 (Mac)** — Alexandre enviou o **1.0.8 (10)** pelo Transporter (antes de conferir a marca "apagada" na
  tela). Falta, no App Store Connect, selecionar o build **10** na versão 1.0.8 (se o 9 já estava em revisão,
  "Remover da revisão" e trocar) e enviar para revisão. Conferência visual da mensagem apagada continua pendente.
- **2026-11-14 (Mac)** — Alexandre removeu o 1.0.8 (9) da revisão no App Store Connect, para trocar pelo build 10.
- **2026-11-14 (Mac)** — **Mensagem apagada conferida no Simulador** (mesmo código do build 10 já enviado): o teste
  temporário marcou `apagada = true` numa mensagem já carregada (só no app) — "Pode reservar! Como faço o
  pagamento?" da Mariana — e o balão passou a mostrar o conteúdo + ícone 🚫 "apagada · 12:13" no rodapé, sem o
  texto antigo "Mensagem apagada". Nenhum erro.
- **2026-11-14 (Mac)** — O Alexandre apagou o envio do Transporter e a Apple não aceita repetir o build 10. Build
  subido para **1.0.8 (11)** (só o número; código igual ao do 10, já conferido) e IPA gerado: br.app.sent, Apple
  Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`. **Para o Windows**: o próximo
  Android precisa de build ≥ 11 (o pubspec já está em `1.0.8+11`).
- **2026-12-05 (Mac)** — **1.0.15 (18) pronto para enviar.** `flutter pub get`/`analyze` limpos, 22 testes ok. Roteiro do agendamento rodado no Simulador (iPhone 17 Pro, `demo.sent.app.br`, código `ZYZB9DQ6`) por um teste de integração temporário (não versionado), sem nenhum erro: pílulas cabem na largura; agendar → aviso, faixa de 1 linha e relógio na lista; Editar (texto + "Segunda 09:00" → 07/12) atualiza a faixa; Cancelar remove faixa e relógio. Nada ficou pendente no demo. IPA conferido: br.app.sent, 1.0.15 (18), Apple Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`, Firebase `sent-f3fb8`. **Prints novos da loja** em `design/app-store/iphone-6.3/` (1206×2622, 9:41, conversa da Camila Araújo, limpa): **08** = folha "Agendar envio"; **09** = conversa com a faixa "1 agendada" e as pílulas. O agendamento usado nos prints foi cancelado em seguida. ⚠️ A Mariana continua com as 15 "Mensagem de teste… não enviada" de 14/11 (aparece no topo da lista e nas capturas 02, 03 e 07 se forem refeitas) — **Windows, limpar no demo**. **Novidades e a diretriz 5.2:** o `textos.md` pede para evitar "WhatsApp" nos textos da loja. Texto alternativo, sem a marca: `"Agende mensagens direto na conversa (texto ou arquivo, sem limite de dias, com opção de cancelar automaticamente se o cliente responder antes), agendamentos no celular, datas na conversa no estilo dos apps de mensagem, selecionar só um trecho da mensagem para copiar e edição/exclusão de mensagens enviadas."` **Para o Windows — bug antigo achado no teste (não é desta versão):** ao voltar da conversa para a lista, o relógio e os ícones da barra de status do iPhone ficam brancos sobre o fundo claro (quase invisíveis). O topo escuro da conversa deixa a barra clara e a lista, que não tem AppBar, não volta para escura; o app não define `SystemUiOverlayStyle` em lugar nenhum. Sugestão: `AnnotatedRegion<SystemUiOverlayStyle>` na tela de início conforme o tema. **Corrigido no Mac em seguida (ver entrada abaixo).**
- **2026-12-05 (Mac)** — **Barra de status corrigida** (bug antigo, ver entrada anterior): `CabecalhoApp` (topo das abas) e a tela de conectar agora declaram o estilo da barra pelo tema (`AnnotatedRegion<SystemUiOverlayStyle>` + `estiloDaBarraDeStatus` em `widgets.dart`). Testado no Simulador (iPhone 17, demo): lista ao abrir, depois de entrar e voltar da conversa, e no tema escuro — relógio escuro no claro e claro no escuro. `flutter analyze` limpo, 22 testes ok. IPA regerado: a exportação subiu o build para **19** porque o **18 já estava no App Store Connect** (enviado antes da correção); pubspec alinhado em `1.0.15+19`. IPA 19 conferido: br.app.sent, Apple Distribution SK456QD2XZ, `aps-environment=production`, `UIDeviceFamily` só `1`. **Usar o build 19 na versão 1.0.15.**
