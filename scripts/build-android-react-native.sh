#!/usr/bin/env bash
set -euo pipefail

root="$(cd "${2:-$(dirname "${BASH_SOURCE[0]}")/..}" && pwd)"
kind="${1:-}"
case "$kind" in
  debug-apk) task=assembleDebug; output=app/build/outputs/apk/debug/app-debug.apk ;;
  release-apk) task=assembleRelease; output=app/build/outputs/apk/release/app-release.apk ;;
  release-aab) task=bundleRelease; output=app/build/outputs/bundle/release/app-release.aab ;;
  *) echo "Uso: $0 {debug-apk|release-apk|release-aab} [diretório do projeto React Native]" >&2; exit 2 ;;
esac
for command in node java; do
  command -v "$command" >/dev/null || { echo "$command não encontrado." >&2; exit 1; }
done
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
case "$sdk" in /mnt/*) echo 'Use o Android SDK para Linux, não o SDK do Windows em /mnt.' >&2; exit 1 ;; esac
[[ -d "$sdk" ]] || { echo "Android SDK não encontrado: $sdk" >&2; exit 1; }
export ANDROID_HOME="$sdk" ANDROID_SDK_ROOT="$sdk"
[[ -d "$root/node_modules/react-native" ]] || { echo 'Execute npm ci em mobile antes do build.' >&2; exit 1; }
if [[ "$kind" == release-* ]]; then
  for name in ANDROID_KEYSTORE_FILE ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD; do
    [[ -n "${!name:-}" ]] || { echo "Defina $name para assinar o release." >&2; exit 1; }
  done
  [[ "$ANDROID_KEYSTORE_FILE" == /* && -f "$ANDROID_KEYSTORE_FILE" ]] || { echo 'ANDROID_KEYSTORE_FILE deve ser um caminho absoluto existente.' >&2; exit 1; }
fi
cd "$root/android"
bash ./gradlew --no-daemon "$task"
[[ -f "$output" ]] || { echo "Artefato esperado não encontrado: $output" >&2; exit 1; }
echo "Artefato: $root/android/$output"
