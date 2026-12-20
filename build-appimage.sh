#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")" && pwd)
version=16.8.0.34767
source_url="https://dl.oray.com/sl/linux/awesun_${version}_amd64.deb"
source_sha=a3e50195d2d63b028432cc1bcd53b97ec7bf1daf634ebfadc3ad211d010c3ca8
tool_url=https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
tool_sha=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

if [[ $# -gt 0 ]]; then
    cp -- "$1" "$work/source.deb"
else
    curl -fL --retry 3 -o "$work/source.deb" "$source_url"
fi
printf '%s  %s\n' "$source_sha" "$work/source.deb" | sha256sum -c -
dpkg-deb -x "$work/source.deb" "$work/AppDir"

cat > "$work/AppDir/AppRun" <<'RUN'
#!/bin/sh
set -eu
appdir=$(dirname "$(readlink -f "$0")")
cd "$appdir/usr/local/awesun"
export LD_LIBRARY_PATH="$PWD/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec ./awesun "$@"
RUN
chmod +x "$work/AppDir/AppRun"
cat > "$work/AppDir/awesun.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=AweSun
Name[zh_CN]=向日葵远程控制
Exec=AppRun
Icon=awesun
Categories=Network;
Terminal=false
DESKTOP
cp "$work/AppDir/usr/local/awesun/awesun.png" "$work/AppDir/awesun.png"

curl -fL --retry 3 -o "$work/appimagetool.AppImage" "$tool_url"
printf '%s  %s\n' "$tool_sha" "$work/appimagetool.AppImage" | sha256sum -c -
chmod +x "$work/appimagetool.AppImage"
output="$root/AweSun-${version}-1-x86_64.AppImage"
ARCH=x86_64 "$work/appimagetool.AppImage" "$work/AppDir" "$output"
sha256sum "$output"
