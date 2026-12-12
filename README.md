# Discord Phoenix (Nix)

Nix flake to run [Discord Phoenix](https://github.com/RoxasYTB/project-phoenix) on Linux x86_64 using the official release binary, with a **throwaway profile** by default.

> Unofficial project. Not affiliated with or endorsed by Discord Inc. Third-party clients may violate Discord's Terms of Service; use at your own risk.

## Requirements

- Nix with flakes enabled.
- Linux x86_64 with Wayland or X11.
- Working graphics drivers (Vulkan or OpenGL; on NixOS, `hardware.graphics.enable = true`).

## Usage

Straight from GitHub:

```bash
nix run github:sircam-html/discord-phoenix
```

Or clone the repo:

```bash
git clone https://github.com/sircam-html/discord-phoenix
cd discord-phoenix
nix run .
```

## Ephemeral mode

By default, every run:

- creates a fresh temporary profile,
- keeps configuration and cache there,
- deletes it when the app exits,
- does not write the token to the system keyring (the session only lasts while the app is open).

Optional variables:

```bash
# Persistent profile and keyring, like a normal install
PHOENIX_EPHEMERAL=0 nix run .

# Use your own isolated directory (not deleted automatically)
PHOENIX_DATA_DIR=/tmp/my-phoenix nix run .
```

## Window size

Phoenix requests a maximized window by default. The flake overrides that with a normal 1280x720 window using Phoenix's own `PHOENIX_RESTORE_BOUNDS` variable.

Format: `w,x,y,width,height`, where `w` is windowed, `m` is maximized and `f` is fullscreen.

```bash
# Open as a 1600x900 window at (100,100)
PHOENIX_RESTORE_BOUNDS='w,100,100,1600,900' nix run .

# Let Phoenix start maximized again
PHOENIX_RESTORE_BOUNDS='m,0,0,1280,720' nix run .
```

## Desktop entry

The repo includes `discord-phoenix.desktop`, which launches the app straight from GitHub (`nix run github:sircam-html/discord-phoenix`), plus its icon.

Install it for your user:

```bash
install -Dm644 discord-phoenix.desktop ~/.local/share/applications/discord-phoenix.desktop
install -Dm644 discord-phoenix.png ~/.local/share/icons/hicolor/512x512/apps/discord-phoenix.png
update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

After that, launch **Discord Phoenix** from your application menu.

## Install the launcher

```bash
nix profile install github:sircam-html/discord-phoenix
```

This adds the `discord-phoenix` command and the desktop entry to your Nix profile. Runs are still ephemeral unless you set `PHOENIX_EPHEMERAL=0`.

## Updating Discord Phoenix

The version is pinned in `flake.nix` (`version` and `srcHash`). To update it, change both values using the hash of the new tarball.

To update only nixpkgs:

```bash
nix flake update
```

## Status

Tested on NixOS with Wayland and an NVIDIA RTX 3070 (Vulkan). The package is `x86_64-linux` only because it uses the prebuilt release binary.
