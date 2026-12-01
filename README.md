# vesktop-flake

Nix packaging for [Vesktop](https://github.com/Vencord/Vesktop) — a custom
Discord desktop app with Vencord preloaded (GPL-3.0).

Nothing is built from source: the flake wraps the upstream AppImage from
GitHub Releases with `appimageTools.wrapType2`, which extracts it at build
time and runs it in an FHS sandbox. No FUSE or libfuse2 is involved at
runtime.

## Why

nixpkgs' vesktop (especially on stable channels) lags upstream by weeks to
months, and Discord's protocol churn eventually blocks old clients. This
flake tracks upstream releases directly, with a daily CI check.

## Usage

```console
# try it
nix run github:P1roks/vesktop-flake

# or as a flake input
nix profile install github:P1roks/vesktop-flake
```

As an input in your system flake:

```nix
inputs.vesktop-flake.url = "github:P1roks/vesktop-flake";

# then:
environment.systemPackages = [
  vesktop-flake.packages.${pkgs.system}.default
];
```

## Wayland / screen sharing

The wrapper mirrors nixpkgs' Electron semantics: set `NIXOS_OZONE_WL=1` in
your session env to run native Wayland (`--ozone-platform-hint=auto`,
window decorations, IME). Without it — or without a Wayland session —
Electron falls back to X11/XWayland, where Discord screen sharing renders
a black screen. Native-Wayland screen sharing goes through
xdg-desktop-portal + PipeWire as usual.

## Updating

`package.nix` pins `version` + `hash`. The daily `update-pin` workflow
checks upstream releases, refreshes the pin, verifies it with a real
`nix build`, and only then pushes. To update manually:

```console
nix store prefetch-file --hash-type sha256 \
  https://github.com/Vencord/Vesktop/releases/download/v<VER>/Vesktop-<VER>.AppImage
# then edit version + hash in package.nix
```

## Notes

- The in-app auto-updater cannot replace files in the Nix store; update by
  bumping this flake's pin instead.
- x86_64-linux only for now — upstream also ships an arm64 AppImage, easy
  to add if ever needed.
- User data lives in `~/.config/vesktop`, same as the nixpkgs package —
  switching between them is seamless.
