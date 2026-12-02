#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tools_dir="${ANDROID_BUILD_TOOLS:-$PWD/.tools/android-14}"
if [[ -z "${JAVA_HOME:-}" && -x .tools/jdk/Contents/Home/bin/java ]]; then
  export JAVA_HOME="$PWD/.tools/jdk/Contents/Home"
fi
if [[ -z "${JAVA_HOME:-}" ]] && command -v brew >/dev/null; then
  jdk="$(brew --prefix openjdk)/libexec/openjdk.jdk/Contents/Home"
  if [[ -x "$jdk/bin/java" ]]; then export JAVA_HOME="$jdk"; fi
fi
if [[ -n "${JAVA_HOME:-}" ]]; then export PATH="$JAVA_HOME/bin:$PATH"; fi
out="$PWD/build"
signing="$PWD/.signing"
mkdir -p "$out" "$signing"
chmod 700 "$signing"
if [[ -f .tools/apktool-3.0.3.jar ]]; then apktool_cmd=(java -jar .tools/apktool-3.0.3.jar); else apktool_cmd=(apktool); fi
"${apktool_cmd[@]}" b -f decoded -p "$PWD/.tools/framework" -o "$out/unsigned.apk"
"$tools_dir/zipalign" -f -p 4 "$out/unsigned.apk" "$out/aligned.apk"
if [[ ! -f "$signing/development.p12" ]]; then
  (umask 077
   openssl rand -hex 24 > "$signing/password"
   keytool -genkeypair -noprompt -storetype PKCS12 -alias coffee-dev \
     -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=CoffeeRealtime Development" \
     -keystore "$signing/development.p12" -storepass:file "$signing/password")
fi
apk="$out/CoffeeLiveCam-dev.apk"
"$tools_dir/apksigner" sign --ks "$signing/development.p12" --ks-pass "file:$signing/password" --out "$apk" "$out/aligned.apk"
"$tools_dir/apksigner" verify --verbose "$apk"
"$tools_dir/zipalign" -c -p 4 "$apk"
"$tools_dir/aapt" dump badging "$apk" | awk '/^package:|^launchable-activity:/'
