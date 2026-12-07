# Comandos Android

Modelo para novos apps. Mesclar /dist/android-local/ no .gitignore existente e preservar as exclusões de credenciais/Flutter; não substituir o .gitignore do projeto. Para o gate valer nos pushes da main, versionar os scripts e o workflow nessa branch e no remoto. A instalação não executa push ou publicação. O workflow gera APK/AAB; não há submission automático Expo/Play.

Na raiz do projeto, com Node22+:

```powershell
node scripts/android-release.mjs --help
node scripts/android-release.mjs --push --skip-deploy
node scripts/android-release.mjs --push --skip-actions
node scripts/android-release.mjs --build-local --build-number 1002
node scripts/android-release.mjs --submit-play --package PACOTE_DO_APP --service-account C:/credenciais/play.json --build-number 1002
node scripts/android-release.mjs --submit-expo --expo-profile production --build-number 1002
```

- --push exige main. --skip-deploy cria commit vazio [skip deploy], mantém checks e pula release. --skip-actions cria [skip ci] e não inicia workflows push/PR. Não há amend/force-push; staging deve estar vazio para criar o marcador.
- Acrescentar --dry-run para inspecionar o plano sem executar. Os modos build/envio não fazem push ou Actions.
- --build-local gera APK e AAB no WSL, sem Expo. Instalar Flutter/JDK/SDK Android Linux e configurar assinatura Gradle compatível com Linux; arquivos locais de configuração Windows não são transportáveis automaticamente.
- Definir ANDROID_UPLOAD_CERT_SHA256 no ambiente WSL; scripts verificam o certificado de upload dos dois artefatos. Saída: dist/android-local, com hashes e commit; pasta ignorada no Git.
- 1002 é somente exemplo acima do1001 já enviado. Escolher versionCode maior que o último aceito. Não reenviar o mesmo código já aceito.
- --submit-play usa API Google e credencial autorizada explícita. Defaults: internal/draft, sem enviar esse rascunho para revisão; --track/--status controlam essa rota. Rejeita faixa com rollout/rascunho pendente antes de carregar o AAB.
- --submit-expo é opt-in: requer EAS CLI e eas.json/perfil configurados no WSL; envia o AAB local via EAS Submit, sem EAS Build. --expo-profile escolhe o perfil; faixa/status vêm desse perfil.

## Validação

    node --test scripts/android-release.test.mjs

Testes de envio usam respostas simuladas. Sintaxe Bash, dry-runs e testes passaram; uma tentativa de inicializar WSL retornou E_ACCESSDENIED neste ambiente. Não houve build WSL completo nem upload real com este comando. O workflow inclui os testes Node, mas sua execução remota precisa ser comprovada após o push.

Referência: C:/Projetos/docs/play-store/build-local-wsl-novos-apps.md.
