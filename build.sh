#!/bin/sh
# Build FEX for Winedroid arm64: the two PE emulator DLLs (llvm-mingw) and their tiny Bionic unix libs.
#   FEX=<upstream FEX-Emu checkout, submodules initialised>  MINGW=<llvm-mingw bin>  NDK=<ndk llvm bin>  OUT=<dir>
# Output: $OUT/pe/{libwow64fex.dll,libarm64ecfex.dll} -> <wine>/lib/wine/aarch64-windows (system32)
#         $OUT/unix/{libwow64fex.so,libarm64ecfex.so} -> <wine>/lib/wine/aarch64-unix (jniLibs)
set -e
: "${FEX:?}" "${MINGW:?}" "${NDK:?}" "${OUT:?}"
HERE=$(cd "$(dirname "$0")" && pwd)
for p in "$HERE"/patches/*.patch; do ( cd "$FEX" && git apply --check "$p" && git apply "$p" ) || { echo "patch failed: $p" >&2; exit 1; }; done
sh "$HERE/droiddeck.sh" "$FEX" tools/fex/patches '0*.patch' "$HERE/droiddeck.skip" "${REPORT:-$OUT.droiddeck.txt}"
for p in "$HERE"/ported/*.patch; do
  if git -C "$FEX" apply --whitespace=nowarn "$p"; then echo "ported: ${p##*/}"; else echo "ported, did not fit: ${p##*/}"; fi >> "${REPORT:-$OUT.droiddeck.txt}"
done
mkdir -p "$OUT/pe" "$OUT/unix"
export PATH="$MINGW:$PATH"
for t in wow64:aarch64 arm64ec:arm64ec; do
  n=${t%%:*}; c=${t##*:}
  cmake -S "$FEX" -B "$OUT/build-$n" -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$FEX/Data/CMake/toolchain_mingw.cmake" \
    -DMINGW_TRIPLE=$c-w64-mingw32 -G Ninja -DENABLE_LTO=False -DENABLE_ASSERTIONS=False \
    -DENABLE_JEMALLOC_GLIBC_ALLOC=False -DBUILD_TESTING=False -DTUNE_ARCH=generic -DTUNE_CPU=none -DRANGES_NATIVE=OFF
  cmake --build "$OUT/build-$n"
  cp "$OUT/build-$n/Bin/lib${n}fex.dll" "$OUT/pe/" 2>/dev/null || cp "$OUT/build-$n/Bin/lib${n}fex.dll" "$OUT/pe/"
done
for n in wow64fex arm64ecfex; do
  "$NDK/aarch64-linux-android30-clang++" -std=c++17 -O2 -fPIC -shared -fno-exceptions -fno-rtti \
    -Wl,-z,max-page-size=16384 -o "$OUT/unix/lib$n.so" "$FEX/Source/Windows/UnixLib/FEXUnixLib.cpp"
done
