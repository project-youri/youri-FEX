# youri-FEX
FEX-Emu x86/x86-64 emulation for Winedroid: Bionic-native WoW64/ARM64EC build for running Windows apps on Android.

This repository does **not** carry a copy of FEX. It holds only:

- `patches/*.patch` — our changes on top of upstream [FEX-Emu/FEX](https://github.com/FEX-Emu/FEX)
- `build.sh` — builds `libwow64fex.dll`, `libarm64ecfex.dll` (llvm-mingw) and their tiny Bionic unix libs
- `UPSTREAM` — the upstream commit the latest release was built from
- `.github/workflows/` — build + automatic upstream tracking

## Automatic updates
`sync.yml` checks daily: it takes upstream FEX `main`, applies our patches, builds, and — if everything succeeds —
bumps `UPSTREAM` and publishes a new GitHub Release (`fex-arm64.tar.xz`). If a patch no longer applies or the build
breaks, the run fails and an issue is opened, so a human refreshes the patch. Winedroid downloads the latest release.

## Release layout
`fex-arm64.tar.xz` → `pe/{libwow64fex.dll,libarm64ecfex.dll}` (→ `aarch64-windows`) and
`unix/{libwow64fex.so,libarm64ecfex.so}` (→ `aarch64-unix`). The host must set `TMPDIR` (shm replaced by a file).

## Patches from DroidDeck

Each build fetches the current patches from [DroidDeck](https://github.com/Droid-Deck/DroidDeck) (GPL-3.0; authors in the patch files) with `droiddeck.sh` and applies the Windows-side ones that fit; the release notes list them. `droiddeck.skip` names the ones left out.

`ported/` holds DroidDeck patches rewritten by hand for the current source (GPL-3.0, origin named at the top of each file). They are applied after the fetched ones.
