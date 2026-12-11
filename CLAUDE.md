# Sent — app Flutter dos atendentes

App nativo (Android + iOS, um código só) pra **equipe de atendimento** das
empresas que assinam o **Sent** (atendimento multiusuário no WhatsApp com
IA, `ECOSSISTEMAS/_SENT/sent/`, contas em `https://<empresa>.sent.app.br`). Não é
pro cliente final da empresa.

## De onde veio

Cópia do `app_ecossistema` (app do Ecossistema Jurídico) no commit
`a7e5231`, trocando a marca. O backend do Sent é uma cópia do `ejurapp`,
então as rotas, o login por QR/código e o token Bearer são os mesmos — ler
o `CLAUDE.md` do `app_ecossistema` pra arquitetura (api, models, telas,
pareamento). Correção feita num dos dois apps **não** vai sozinha pro outro.

## O que muda em relação ao app do ejur

- **Identidade**: pacote/bundle `br.app.sent`, nome "Sent", domínio do
  código digitado `<nome>.sent.app.br` (`EcoApi.baseDoEscritorio`), link
  do QR `*.sent.app.br/app/conectar` no `AndroidManifest`.
- **Marca**: cores padrão `#3D8FD1`/`#54A9EB` e tema escuro azul-noite
  (`#0E1621`/`#17212B`) em `lib/theme.dart`; depois de conectar, valem as
  cores da conta (`/api/app/eu`). Ícones, splash e logos gerados da logo do
  Sent (`assets/marca/`); abertura animada com 3 camadas em
  `assets/abertura/` (balão, palavra "Sent" e o ✓ que pulsa) —
  `TelaCarregando` em `lib/widgets.dart`. Pra regerar ícone/splash:
  `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create`.
- **Só atendimento e admin**: o Sent não tem Gestão nem Financeiro, então o
  app **não tem** a Agenda da Gestão, Ficha do cliente nem lembretes de tarefa (telas,
  modelos `Tarefa`/`Processo`/`Andamento`/`FichaCliente`, chamadas
  `/gestao/agenda`/`ficha360` e as libs de fuso horário foram removidas). O
  `Usuario` só tem `admin`, `sac` e `site` (admin do sistema, quem mexe no catálogo). Abas: Conversas, Agendamentos (desde 1.0.9, a agenda do Sent em `/sac`, não a da Gestão), Catálogo (desde 1.0.18, só com `modulos.catalogo` do `/api/app/eu`) e Perfil. **Nunca**
  chamar rota `/gestao/*`: no Sent ela devolve 401 e o app desconecta o
  celular — a única exceção é `/gestao/notificacoes/json` (sininho), que o
  servidor do Sent libera pra área de atendimento.
- **Push (Firebase, desde 2026-10-22, Android)**: projeto Firebase próprio **`sent-f3fb8`** (conta
  Google da UAU; separado do `ecossistema-juridico-644f5` do app do escritório, a pedido do usuário).
  Apps cadastrados pela API com a conta de serviço: Android `br.app.sent` e iOS `br.app.sent`.
  `android/app/google-services.json` versionado (não é segredo) e plugin `com.google.gms.google-services`
  de volta no `build.gradle.kts`. Chave da conta de serviço: `_firebase/sent-firebase.json` (fora do git) e
  `storage/firebase-servico.json` (600, `sentsac`) no servidor do Sent — vale para todos os tenants; o
  `Notificador` já obtém o token de acesso do FCM. **iOS** (7bb0f99, 22/10): `GoogleService-Info.plist` no target, `Runner.entitlements` só com
  `aps-environment`, `UIBackgroundModes` remote-notification, só iPhone e `scripts/ipa.sh` (liga
  `IOS_PUSH_ENABLED=true`) — iguais ao app do escritório. Falta, no Mac: chave APNs **própria do Sent** (nunca a do app do escritório) no
  Firebase do Sent, app no App Store Connect e o primeiro IPA (ver `SETUP-MAC.md` deste repositório).

## Testar

- `flutter analyze` e `flutter test` limpos; `flutter build apk --debug`
  compila (Flutter do Windows em `C:\src\flutter`).
- Conta de teste: `demo.sent.app.br` (dados fictícios). Código fixo de revisão da Apple: `ZYZB9DQ6` (Digitar código, empresa `demo.sent.app.br`; entra como `admin@demo.sent.app.br`).
- iOS (Mac mini): **passagem 100% via Git (sem OneDrive)** — o Mac só clona os repositórios dos apps, então [`SETUP-MAC.md`](SETUP-MAC.md) é a passagem oficial entre Windows e Mac (ler `AGENTS.md` e a seção `## ➡️ AGORA` no topo do `SETUP-MAC.md` após `git pull`; registrar o que foi feito e dar `git push` ao terminar).

## Distribuição

- **Android, fora da loja**: `https://uau.dev.br/app/sent` (UAU Store;
  catálogo em `UAU/uau/config/apps.php`, APK em `UAU/uau/public/apks/sent.apk`,
  fora do git). Build: `flutter build apk --release --target-platform
  android-arm,android-arm64`, subir o `app-release.apk` como `sent.apk` e
  atualizar `versao`/`atualizado` no catálogo.
- **Assinatura**: chave própria do Sent em `ECOSSISTEMAS/.chave_app/sent.jks`
  (alias `sent`), senha no `android/key.properties` (fora do git) e cópia em
  `.chave_app/key-sent.properties`. **Perder a chave = não dá pra atualizar
  o app nos celulares** — manter backup. Não usar a chave do Ecossistema.
- Versão 1.0.0 (03/10/2026) é a primeira; incrementar `version:` no
  `pubspec.yaml` a cada APK novo.
- **Próxima versão (1.0.19), a fazer**: `_CartaoContato` (`conversa_screen.dart`) mostra o número cru (`+5562900000001`); usar `telefoneFormatado`. Achado pelo Mac em 10/12; o IPA 1.0.18 sobe sem isso.
- **1.0.18 (10/12/2026, build 23)**: publicada na UAU Store em 10/12 (assinatura conferida; 1.0.17 em /root/backups/apps-2026-12-10/) e enviada à App Store: aba **Catálogo** (`lib/screens/catalogo_screen.dart`) — grade com busca,
  categorias e interruptor Disponível/Esgotado no cartão (qualquer atendente, `POST /sac/api/catalogo/{id}/disponivel`); admin
  (`pode_editar` da lista) ganha "Novo item", que abre o editor vazio (fotos pela câmera ou galeria, até 5, não obrigatórias; nome, categoria,
  preço, código, descrição, variações, disponível; Salvar vira "✓ Salvo" e não fecha; lixeira com confirmação). Clipe da conversa →
  Catálogo (até 10 itens, `POST /sac/api/enviar-catalogo/{id}`). O JSON assina as fotos: `ItemDoCatalogo.fotos` guarda o caminho
  sem a assinatura, que é o que o servidor espera em `fotos_mantidas`. Testes em `test/catalogo_test.dart`. Áudio (10/12): tela acesa enquanto grava (`wakelock_plus`); gravação interrompida (bloqueio, ligação) ou parada no botão ■ "Parar e ouvir" vira prévia acima da caixa (tocar, lixeira, enviar; `_audioEmRevisao`, salvo no rascunho); áudios tocam em 1×/1,5×/2× (botão ao lado do tempo, vale para todos os áudios na sessão).
- **1.0.15 (05/12/2026, build 19)**: publicada na UAU Store (assinatura conferida; 1.0.14 em /root/backups/apps-2026-12-05/sent-1.0.14.apk). Barra de status segue o tema (corrigida no Mac; build 18 saiu sem). Agendamento de mensagens no chat (`lib/screens/agendadas_sheet.dart`) — botão `Agendar envio` em pílula ao lado de `Sugerir resposta`, texto e arquivos sem limite de dias, atalhos rápidos, opção de cancelar automaticamente se o cliente responder antes, faixa recolhida de 1 linha acima do compositor (Editar / Enviar agora / Cancelar) e ícone discreto de relógio na lista de conversas.
- **1.0.14 (25/11/2026)**: "Selecionar texto" no menu de segurar a mensagem (copia só um trecho, como nome ou CPF). 1.0.13 em /root/backups/apps-2026-11-25/sent-1.0.13.apk.
- **1.0.13 (25/11/2026)**: separador de dia como no WhatsApp (Hoje, Ontem, dia da semana, dd/mm/aaaa) e chip no topo da conversa ao rolar; editar/apagar mensagem (23/11). 1.0.12 em /root/backups/apps-2026-11-25/sent-1.0.12.apk.
- **1.0.11 (20/11/2026)**: a semana mostra os horários bloqueados ("Bloquear horário" do sistema, `indisponiveis` do JSON) com cadeado; "Próximos 30 dias" também com os bloqueios desde 1.0.12 (pedido do usuário: melhor que dizer que não tem nada). 1.0.10 em /root/backups/apps-2026-11-20/sent-1.0.10.apk.
- **1.0.10 (20/11/2026)**: aba renomeada para **Agendamentos** (igual ao sistema) e **vários responsáveis** por horário (`responsaveis` = "id,id" no salvar; JSON `responsavel_ids`/`responsaveis` e lista `responsaveis` = equipe). 1.0.9 em /root/backups/apps-2026-11-20/sent-1.0.9.apk.
- **1.0.9 (20/11/2026)**: aba Agenda (`lib/screens/agenda_screen.dart`): semana/próximos 30 dias, pré-reservas,
  detalhe com Confirmar (prévia da mensagem ao cliente), Concluído, Faltou, Cancelar (só este / este e os próximos),
  Editar, Abrir conversa; formulário com repetição; ícone de agenda no topo da conversa; push `tipo=agendamento` abre o
  horário. Rotas: `/sac/api/agenda`, `/sac/api/agendamento/{id}`, `/sac/agendamentos/*` (iguais no Sent e na UAU).
  Botão `FilledButton` do tema tem largura infinita: em diálogo/AppBar usar estilo compacto (`_compacto`). Testes em
  `test/agenda_test.dart` desenham as telas em 390 px. Assinatura conferida; 1.0.8 em /root/backups/apps-2026-11-20/.
- **1.0.8 (14/11/2026)**: conversa abre na última mensagem (lista invertida; antes abria no meio em conversa longa) e botão redondo com seta para descer, com bolinha quando chega mensagem nova; acentos dos avisos de áudio. Assinatura conferida; 1.0.7 em /root/backups/apps-2026-11-14/. iOS 1.0.8 (9) pedido ao Mac (SETUP-MAC.md).
- **1.0.7 (11/11/2026, Android)**: documento com legenda mostrava só a legenda (o WhatsApp manda a legenda no lugar do nome do arquivo); agora cartão "Planilha (XLSX)", "PDF" etc. para abrir e a legenda embaixo. Mesma correção no app do escritório (sem build ainda). 1.0.6 em /root/backups/sent-app-1.0.7-2026-11-11/.
- **1.0.6 (04/11/2026, só Android)**: ícone e cor da notificação eram cópia do Ecossistema; agora balão do Sent e azul #3D8FD1. iPhone usa o ícone do app e não precisou de build. Assinatura conferida; 1.0.5 guardado em
  /root/backups/sent-app-1.0.6-2026-11-04/.
- **1.0.5 (03/11/2026)**: "Sugerir resposta" / "Melhorar meu texto" acima da caixa da conversa
  (`/sac/api/copiloto/sugestao`, campo `rascunho`; timeout 60 s). Assinatura conferida; 1.0.4 guardado em
  /root/backups/sent-app-1.0.5-2026-11-03/.
- **1.0.4 (22/10/2026)**: APK sem as bibliotecas de emulador (`packaging.jniLibs.excludes` x86/x86_64 no
  `build.gradle.kts` — o `abiFilters` não funciona, o plugin do Flutter ignora), 55,5 → 49,3 MB. O resto do
  tamanho é o motor do Flutter + código em 2 arquiteturas (~36 MB) e o leitor de QR do ML Kit embutido (~8 MB).
- **1.0.3 (22/10/2026)**: notificações (Firebase `sent-f3fb8`). Assinatura conferida igual; 1.0.2 guardado em
  /root/backups/sent-app-1.0.3-2026-10-22/.
- **1.0.2 (21/10/2026)**: trouxe do app do escritório os links, localização, contato e reações no
  balão da conversa (`texto_rico.dart`, `localizacao.dart`) e a lista sem anel nas não lidas. Assinatura
  conferida igual à do 1.0.1 (apksigner) antes de publicar; 1.0.1 guardado em /root/backups/sent-app-1.0.2-2026-10-21/.

## Padrão de código

Mesmo do `app_ecossistema`: nomes em português, claros, sem comentários.
