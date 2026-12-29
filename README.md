# MobaXterm on Apple Silicon Macs

Builds Wine from CodeWeavers' published CrossOver source so that MobaXterm
portable can run on Apple Silicon. Unofficial: not affiliated with Mobatek
or CodeWeavers. MobaXterm is not included.

> **Early version.** The build steps worked when run one at a time, but
> `build.sh` has not yet been tested from start to finish. Please open an issue
> if it fails.

## Requirements

- Apple Silicon Mac with Rosetta: `softwareupdate --install-rosetta`
- Xcode command line tools: `xcode-select --install`
- [Homebrew](https://brew.sh)
- About 6 GB of free space
- [MobaXterm Home, portable edition](https://mobaxterm.mobatek.net/download.html)

## Install

1. Download this repo and build Wine. The build can take a while:

   ```sh
   git clone https://github.com/renwac/mobaxterm-wine-mac.git
   cd mobaxterm-wine-mac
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
| SSH with a key | Working |
| SSH with a password | Not tested |
| Local terminal | Not working in testing; use the Mac's Terminal |
| RDP | Not tested; use Microsoft's Windows App |

## Using SSH keys

Your Mac's files are on the `Z:` drive. For example, `~/.ssh/id_ed25519` is
`Z:\Users\YOUR_MAC_USERNAME\.ssh\id_ed25519`.

If macOS asks to let MobaXterm access a folder, click Allow.

## Troubleshooting

- **The build fails:** delete `~/mobaxterm-wine-build` and run `./build.sh` again.
- **"Already installed":** `build.sh` won't replace an existing build. To rebuild,
  delete `~/Library/Application Support/MobaXterm-FreeWine/wine` first.
- **MobaXterm doesn't open:** check
  `~/Library/Application Support/MobaXterm-FreeWine/last-run.log`.

## Uninstall

This also deletes your saved MobaXterm sessions:

```sh
rm -rf /Applications/MobaXterm.app ~/Library/Application\ Support/MobaXterm-FreeWine ~/mobaxterm-wine-build
```

If you don't use the build tools for anything else:

```sh
brew uninstall mingw-w64 bison
```

## Why build Wine?

Stock Wine 11.23 crashed in `wow64cpu` when starting MobaXterm under Rosetta.
CrossOver's source includes a workaround (CW HACK 20760).

## Licences

The scripts here are MIT licensed. Wine is LGPL and FreeType has its own
licence; `build.sh` downloads both from CodeWeavers. MobaXterm belongs to Mobatek.
