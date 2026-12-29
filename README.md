# MobaXterm on Apple Silicon Macs

Builds Wine from CodeWeavers' published CrossOver source so that MobaXterm
portable can run on Apple Silicon. Unofficial: not affiliated with Mobatek
or CodeWeavers. MobaXterm is not included.

## Requirements

- Apple Silicon Mac with Rosetta
- Xcode command line tools: `xcode-select --install`
- [Homebrew](https://brew.sh)
- About 6 GB of free space
- [MobaXterm Home, portable edition](https://mobaxterm.mobatek.net/download.html)

## Install

1. Build Wine:

   ```sh
   ./build.sh
   ```

2. Unzip MobaXterm portable, then copy its files into:

   ```
   ~/Library/Application Support/MobaXterm-FreeWine/app
   ```

3. Create the launcher:

   ```sh
   mkdir -p /Applications/MobaXterm.app/Contents/MacOS
   cp launcher/Info.plist /Applications/MobaXterm.app/Contents/
   cp launcher/MobaXterm /Applications/MobaXterm.app/Contents/MacOS/
   codesign -s - --force /Applications/MobaXterm.app
   ```

4. Open MobaXterm from Applications. You can then delete `~/mobaxterm-wine-build`.

## Status

Tested on an M1 Mac with macOS 26.4 and MobaXterm 26.7.

| Feature | Status |
|---|---|
| SSH sessions | Working |
| Local terminal | Not working in testing |
| RDP | Not tested |

## Why build Wine?

Stock Wine 11.23 crashed in `wow64cpu` when starting MobaXterm under Rosetta.
CrossOver's source includes a workaround (CW HACK 20760).

## Licences

The scripts here are MIT licensed. Wine is LGPL and FreeType has its own
licence; `build.sh` downloads both from CodeWeavers. MobaXterm belongs to Mobatek.
