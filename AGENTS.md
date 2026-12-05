# Regras para qualquer IA trabalhando neste app (Windows ou Mac)

Vale para Claude Code, Antigravity/Gemini, Codex ou qualquer outro assistente.

## Passagem de bastão entre Windows e Mac (100% via Git, sem OneDrive)

O Mac mini **não usa OneDrive** e só tem clonados os repositórios dos dois apps (`$HOME/dev/_apps/sent_app` e `$HOME/dev/_apps/ejur_app`). Por isso, **o `SETUP-MAC.md` desta pasta é a passagem oficial (`PASSAGEM.md`) entre Windows e Mac para este app**.

1. **Ao começar no Mac:** rode `git pull`, leia a seção **`## ➡️ AGORA`** no topo do [`SETUP-MAC.md`](SETUP-MAC.md) e leia o [`CLAUDE.md`](CLAUDE.md). Não procure `docs/PASSAGEM.md` nem pasta do OneDrive.
2. **Durante e ao terminar no Mac:** registre no topo do [`SETUP-MAC.md`](SETUP-MAC.md) o que foi feito, testado no Simulador, enviado pelo Transporter ou ficou pendente, faça `git commit` e **`git push`**. Assim a IA do Windows vê o resultado no próximo `git pull`.
3. **Ao mexer no app no Windows:** sempre rode `git pull` antes para ler o que o Mac registrou; ao concluir a mudança, suba a versão em `pubspec.yaml`, atualize a seção `## ➡️ AGORA` do `SETUP-MAC.md` e dê `git push`.

## Regras essenciais

- **Tudo em português** (nomes no código, textos, docs e commits sem prefixo `feat:`/`fix:`).
- **Zero comentários no código.**
- **Sent é produto genérico e separado do Ecossistema Jurídico:** zero termo jurídico ("processo", "OAB", "advogado", "escritório", "Eco") e nunca misturar Firebase, APNs ou chaves entre `app_sent` e `app_ecossistema`.
- **Nunca testar em empresa real:** no Simulador use sempre `demo.sent.app.br` (código fixo de revisão `ZYZB9DQ6`).
- **iOS sempre pelo script:** gere o IPA com `./scripts/ipa.sh` (nunca pelo Xcode direto) e confira versão/build, `aps-environment=production` e `UIDeviceFamily` só `1` (apenas iPhone).
- **Nunca commitar segredos** (`.env`, `key.properties`, chaves `.jks`/`.p8`).
- O teclado do Mac digita aspas curvas: sempre entregue comandos prontos para copiar e colar.
