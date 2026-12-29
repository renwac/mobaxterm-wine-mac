#!/bin/bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
R="$HOME/Library/Application Support/MobaXterm-FreeWine"
APP="${APPS_DIR:-/Applications}/MobaXterm.app"

install_launcher() {
  mkdir -p "$R/app" "$APP/Contents/MacOS"
  cp "$HERE/launcher/Info.plist" "$APP/Contents/"
  cp "$HERE/launcher/MobaXterm" "$APP/Contents/MacOS/"
  chmod +x "$APP/Contents/MacOS/MobaXterm"
  codesign -s - --force "$APP"
  echo "Launcher: $APP"
  echo "Put your MobaXterm portable files in: $R/app"
}

if [ -e "$R/wine" ]; then
  echo "Wine is already built, so only the launcher was updated."
  install_launcher
  exit 0
fi
if [ "$(uname -m)" = arm64 ]; then
  /opt/homebrew/bin/brew install bison mingw-w64
  exec arch -x86_64 /bin/bash "$HERE/$(basename "$0")"
fi
export PATH=/opt/homebrew/opt/bison/bin:/opt/homebrew/opt/mingw-w64/bin:/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/mobaxterm-wine-build"; mkdir -p "$D"/{ft/lib,ft/o,b}; cd "$D"
curl -fL -o src.tgz https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz
echo "ac99c8ca4b3848f3e81784135f023df266b61c2345726ea55a50b3e030dd6872  src.tgz" | shasum -a 256 -c -
tar -xzf src.tgz sources/wine sources/freetype
W="$D/sources/wine"; F="$D/sources/freetype"
CC="clang -arch x86_64 -mmacosx-version-min=11.0"

# Let Wine build without Vulkan
perl -0pi -e 's/#include "config.h"\n/#include "config.h"\n#ifndef SONAME_LIBVULKAN\n#define SONAME_LIBVULKAN "libvulkan.1.dylib"\n#endif\n/' "$W/dlls/win32u/vulkan.c"

# FreeType
cd "$F"
S="autofit/autofit bdf/bdf cache/ftcache cff/cff cid/type1cid gzip/ftgzip lzw/ftlzw pcf/pcf pfr/pfr psaux/psaux pshinter/pshinter psnames/psnames raster/raster sdf/sdf sfnt/sfnt smooth/smooth svg/svg truetype/truetype type1/type1 type42/type42 winfonts/winfnt"
for b in ftbase ftbbox ftbdf ftbitmap ftcid ftdebug ftfstype ftgasp ftglyph ftgxval ftinit ftmm ftotval ftpatent ftpfr ftstroke ftsynth ftsystem fttype1 ftwinfnt; do S="$S base/$b"; done
for f in $S; do $CC -O2 -fPIC -DFT2_BUILD_LIBRARY -Iinclude -c "src/$f.c" -o "$D/ft/o/$(basename "$f").o"; done
$CC -dynamiclib -install_name @rpath/libfreetype.6.dylib -o "$D/ft/lib/libfreetype.6.dylib" "$D"/ft/o/*.o
ln -sf libfreetype.6.dylib "$D/ft/lib/libfreetype.dylib"

# Wine
cd "$D/b"; cp "$D/ft/lib/libfreetype.6.dylib" .
DIS=""
for m in $(ls "$W/dlls" | grep -E '^(d3dx|d3dcompiler|d3d10|d3d12|xaudio|x3daudio|xactengine|xapofx|winegstreamer|mshtml$|openal32|opencl|vulkan-1|winevulkan|wined3d$|d3d8|d3d9|d3d11|dxgi$|ddraw$)'); do
  DIS="$DIS --disable-$(echo "$m" | tr '.-' '__')"
done
"$W/configure" --prefix="$D/inst" --enable-archs=i386,x86_64 --disable-tests \
  CC="$CC" CFLAGS="-O2" CROSSCFLAGS="-O2" LDFLAGS="-Wl,-rpath,@loader_path/../../" PKG_CONFIG=false \
  FREETYPE_CFLAGS="-I$F/include" FREETYPE_LIBS="-L$D/ft/lib -lfreetype" \
  --without-x --without-vulkan --without-gstreamer --without-gnutls --without-sdl --without-ffmpeg \
  --without-cups --without-krb5 --without-usb --without-gphoto --without-sane --without-opencl \
  --without-pcap --without-netapi --without-fontconfig --without-gssapi --without-inotify $DIS
make -j"$(sysctl -n hw.ncpu)"
make install-lib   # don't strip: it breaks Wine's loader
cp "$D/ft/lib/libfreetype.6.dylib" "$D/inst/lib/"
mkdir -p "$R"; mv "$D/inst" "$R/wine"
echo "Wine is built."
install_launcher
