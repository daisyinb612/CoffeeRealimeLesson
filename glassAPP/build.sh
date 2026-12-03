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
device="${1:-}"
config="${2:-}"
if [[ ( "$device" != 0321 && "$device" != 0935 ) || -z "$config" ]]; then
  printf '%s\n' "用法：./build.sh {0321|0935} /path/to/publish.json" >&2
  exit 2
fi
if [[ -f .tools/apktool-3.0.3.jar ]]; then
  apktool_cmd=(java -jar .tools/apktool-3.0.3.jar)
else
  apktool_cmd=(apktool)
fi
if command -v javac >/dev/null; then
  java_compiler=(javac)
else
  java_compiler=(java -jar "$PWD/.tools/ecj.jar")
fi
work="$(mktemp -d "$out/.work.XXXXXX")"
chmod 700 "$work"
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/classes" "$work/dex"
python3 - "$device" "$config" "$work/PublishSettings.java" <<'PY'
import json
from pathlib import Path
import re
import sys
from urllib.parse import urlsplit, urlunsplit

device, config_path, target = sys.argv[1:]
config = json.loads(Path(config_path).read_text())
base = config["https_ingest_base"].rstrip("/")
url = urlsplit(base)
token = config["tokens"][device]
if url.scheme != "https" or not url.hostname or url.username or url.query or url.fragment:
    raise SystemExit("https_ingest_base 必须是 HTTPS 接收地址")
if not re.fullmatch(r"[A-Za-z0-9_-]{32,}", token):
    raise SystemExit("每台眼镜需要独立的发布令牌")
realtime = config.get("https_realtime_base") or urlunsplit(("https", url.netloc, "/api/v1/rokid", "", ""))
realtime = realtime.rstrip("/")
destination = urlsplit(realtime)
if (destination.scheme != "https" or not destination.hostname or destination.username
        or destination.query or destination.fragment):
    raise SystemExit("https_realtime_base 必须是 HTTPS 服务地址")
Path(target).write_text(
    'package kr.pe.eung.livecam;\n'
    'final class PublishSettings {\n'
    f'    static final String DEVICE = {json.dumps(device)};\n'
    f'    static final String ENDPOINT = {json.dumps(base + "/" + device)};\n'
    f'    static final String REALTIME_BASE = {json.dumps(realtime)};\n'
    f'    static final String TOKEN = {json.dumps(token)};\n'
    '}\n',
)
PY
android_jar="${ANDROID_JAR:-${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$PWD/.tools/sdk}}/platforms/android-31/android.jar}"
if [[ ! -f "$android_jar" ]]; then
  printf '%s\n' "请安装 Android SDK Platform 31，或用 ANDROID_JAR 指定 API 31+ 的 android.jar" >&2
  exit 2
fi
deps="${COFFEE_APP_DEPS:-$PWD/.tools/realtime-libs}"
mkdir -p "$deps"
maven="${COFFEE_MAVEN_BASE:-https://repo.maven.apache.org/maven2}"
download_jar() {
  local artifact="$1"
  local path="$deps/${artifact##*/}"
  if [[ ! -s "$path" ]]; then
    curl -fsSL --retry 2 "$maven/$artifact" -o "$work/download.jar"
    mv "$work/download.jar" "$path"
  fi
}
download_jar com/squareup/okhttp3/okhttp/3.14.9/okhttp-3.14.9.jar
download_jar com/squareup/okio/okio/1.17.2/okio-1.17.2.jar
okhttp="$deps/okhttp-3.14.9.jar"
okio="$deps/okio-1.17.2.jar"
"${java_compiler[@]}" -source 8 -target 8 -cp "$android_jar:$okhttp:$okio" -d "$work/classes" \
  src/kr/pe/eung/livecam/*.java "$work/PublishSettings.java"
"$tools_dir/d8" --lib "$android_jar" --min-api 26 --output "$work/dex" \
  "$work/classes"/kr/pe/eung/livecam/*.class "$okhttp" "$okio"
"${apktool_cmd[@]}" b -f decoded -p "$PWD/.tools/framework" -o "$work/unsigned.apk"
python3 - "$work" <<'PY'
from pathlib import Path
from zipfile import ZIP_STORED, ZipFile
import sys

work = Path(sys.argv[1])
with ZipFile(work / "unsigned.apk", "a") as apk:
    assert "classes3.dex" not in apk.namelist()
    apk.write(work / "dex/classes.dex", "classes3.dex", compress_type=ZIP_STORED)
PY
"$tools_dir/zipalign" -f -p 4 "$work/unsigned.apk" "$work/aligned.apk"
if [[ ! -f "$signing/development.p12" ]]; then
  (umask 077
   openssl rand -hex 24 > "$signing/password"
   keytool -genkeypair -noprompt -storetype PKCS12 -alias coffee-dev \
     -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=CoffeeRealtime Development" \
     -keystore "$signing/development.p12" -storepass:file "$signing/password")
fi
apk="$out/CoffeeLiveCam-$device.apk"
"$tools_dir/apksigner" sign --v4-signing-enabled false --ks "$signing/development.p12" --ks-pass "file:$signing/password" --out "$work/signed.apk" "$work/aligned.apk"
"$tools_dir/apksigner" verify --verbose "$work/signed.apk"
"$tools_dir/zipalign" -c -p 4 "$work/signed.apk"
"$tools_dir/aapt" dump badging "$work/signed.apk" | awk '/^package:|^launchable-activity:/'
chmod 600 "$work/signed.apk"
mv -f "$work/signed.apk" "$apk"
