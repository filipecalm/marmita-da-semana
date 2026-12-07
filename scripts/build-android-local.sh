#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$1" && pwd)"
number="${2:-}"
scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
case "$sdk" in /mnt/*) echo 'Use o Android SDK Linux no WSL.' >&2; exit 1 ;; esac
[[ -d "$sdk/build-tools" ]] || { echo 'SDK Android Linux ausente.' >&2; exit 1; }
command -v java >/dev/null
command -v jarsigner >/dev/null
command -v keytool >/dev/null
export ANDROID_HOME="$sdk" ANDROID_SDK_ROOT="$sdk"
expected="${ANDROID_UPLOAD_CERT_SHA256:-}"
expected="$(printf '%s' "$expected" | tr -d ':[:space:]' | tr '[:upper:]' '[:lower:]')"
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || { echo 'Defina ANDROID_UPLOAD_CERT_SHA256 com o certificado de upload do app.' >&2; exit 1; }
cd "$project"
if [[ -f pubspec.yaml ]]; then
  command -v flutter >/dev/null
  version=()
  [[ -z "$number" ]] || version=(--build-number "$number")
  flutter pub get --enforce-lockfile
  flutter build apk --release "${version[@]}"
  flutter build appbundle --release "${version[@]}"
  apk="$project/build/app/outputs/flutter-apk/app-release.apk"
  aab="$project/build/app/outputs/bundle/release/app-release.aab"
elif [[ -f package.json ]]; then
  [[ -z "$number" ]] || { echo 'React Native: atualize versionCode na configuração nativa antes do build.' >&2; exit 1; }
  bash "$scripts/build-android-react-native.sh" release-apk "$project"
  bash "$scripts/build-android-react-native.sh" release-aab "$project"
  apk="$project/android/app/build/outputs/apk/release/app-release.apk"
  aab="$project/android/app/build/outputs/bundle/release/app-release.aab"
else
  echo 'Stack não reconhecida: precisa pubspec.yaml ou package.json.' >&2; exit 1
fi
[[ -s "$apk" && -s "$aab" ]] || { echo 'APK/AAB não encontrados ou vazios.' >&2; exit 1; }
apksigner="$(find "$sdk/build-tools" -maxdepth 2 -type f -name apksigner | sort -V | tail -1)"
[[ -n "$apksigner" ]] || { echo 'apksigner ausente.' >&2; exit 1; }
report="$("$apksigner" verify --print-certs "$apk")"
actual="$(printf '%s\n' "$report" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | tr -d ':[:space:]' | tr '[:upper:]' '[:lower:]')"
[[ "$actual" == "$expected" ]] || { echo 'Assinatura APK diferente da chave de upload esperada.' >&2; exit 1; }
aab_report="$(jarsigner -J-Duser.language=en -verify "$aab")"
grep -q 'jar verified' <<< "$aab_report"
actual="$(keytool -J-Duser.language=en -printcert -jarfile "$aab" | sed -n 's/^[[:space:]]*SHA256: //p' | head -1 | tr -d ':[:space:]' | tr '[:upper:]' '[:lower:]')"
[[ "$actual" == "$expected" ]] || { echo 'Assinatura AAB diferente da chave de upload esperada.' >&2; exit 1; }
out="$project/dist/android-local"
mkdir -p "$out"
cp "$apk" "$out/app-release.apk"
cp "$aab" "$out/app-release.aab"
(cd "$out" && sha256sum app-release.apk app-release.aab > SHA256SUMS.txt)
git rev-parse HEAD > "$out/commit.txt"
echo "APK e AAB assinados: $out"
