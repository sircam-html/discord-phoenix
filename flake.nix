{
  description = "Discord Phoenix (prebuilt Linux release) running with a throwaway profile";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      version = "0.1.0-beta.3.3";
      systems = [ "x86_64-linux" ];

      # SRI hash of the upstream tarball. To bump the version:
      #   nix store prefetch-file --json <url> | jq -r .hash
      # or replace it with lib.fakeHash and let Nix print the real one.
      srcHash = "sha256-KvAUyf6A2dVXPhxT/i62RPRGC+v96IbEvD6v8Mod/Hs=";

      mkPhoenix = pkgs:
        let
          lib = pkgs.lib;

          # Libraries linked directly by the binary (NEEDED entries).
          directLibs = with pkgs; [
            libxkbcommon
            libxcb
            libopus
            alsa-lib
            stdenv.cc.cc.lib
          ];

          # Libraries loaded with dlopen() at runtime (Wayland, EGL/Vulkan,
          # cursor themes, XKB plugin). They are not in NEEDED, so they must be
          # on LD_LIBRARY_PATH.
          dlopenLibs = with pkgs; [
            wayland
            libxkbcommon
            libxcb
            libglvnd
            vulkan-loader
            libdrm
            fontconfig
          ];

          # Tools the app shells out to for fonts / opening links.
          runtimeTools = with pkgs; [
            fontconfig
            xdg-utils
          ];

          libPath = lib.makeLibraryPath (directLibs ++ dlopenLibs);
          binPath = lib.makeBinPath runtimeTools;
        in
        pkgs.stdenv.mkDerivation {
          pname = "discord-phoenix";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/RoxasYTB/project-phoenix/releases/download/v${version}/discord-phoenix-${version}-linux-x86_64.tar.gz";
            hash = srcHash;
          };

          sourceRoot = "discord-phoenix-${version}-linux-x86_64";

          nativeBuildInputs = [ pkgs.autoPatchelfHook ];
          buildInputs = directLibs;
          runtimeDependencies = dlopenLibs;

          # The launcher creates a fresh profile for every run and removes it
          # when the app exits. PHOENIX_DATA_DIR also tells Phoenix to keep the
          # token out of the system keyring, so nothing survives the run.
          #
          # Escape hatches:
          #   PHOENIX_EPHEMERAL=0     keep the normal profile/keyring
          #   PHOENIX_DATA_DIR=...    use your own isolated directory
          installPhase = ''
            runHook preInstall

            install -Dm755 bin/discord-phoenix \
              $out/libexec/discord-phoenix/discord-phoenix

            install -Dm644 share/applications/discord-phoenix.desktop \
              $out/share/applications/discord-phoenix.desktop
            cp -r share/icons $out/share/icons
            install -Dm644 share/doc/discord-phoenix/LICENSE-MIT \
              $out/share/doc/discord-phoenix/LICENSE-MIT
            install -Dm644 share/doc/discord-phoenix/LICENSE-APACHE \
              $out/share/doc/discord-phoenix/LICENSE-APACHE

            mkdir -p $out/bin
            cat > $out/bin/discord-phoenix <<'EOF'
            #!/bin/sh
            set -eu

            real=${placeholder "out"}/libexec/discord-phoenix/discord-phoenix
            export LD_LIBRARY_PATH=${libPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
            export PATH=${binPath}''${PATH:+:$PATH}

            # Do not let the built-in updater try to replace the read-only
            # Nix store copy.
            export PHX_NO_UPDATE_CHECK=''${PHX_NO_UPDATE_CHECK:-1}

            # Phoenix asks the compositor to open the main window maximized.
            # Restore a normal 1280x720 window instead. Format:
            #   w,x,y,width,height   (w = windowed, m = maximized, f = fullscreen)
            export PHOENIX_RESTORE_BOUNDS=''${PHOENIX_RESTORE_BOUNDS:-w,120,120,1280,720}

            profile=
            if [ -z "''${PHOENIX_DATA_DIR:-}" ] && [ "''${PHOENIX_EPHEMERAL:-1}" != 0 ]; then
              base=''${XDG_RUNTIME_DIR:-''${TMPDIR:-/tmp}}
              profile=$(mktemp -d "$base/discord-phoenix.XXXXXXXX") || exit 1
              export PHOENIX_DATA_DIR="$profile"

              # Keep third-party caches (Mesa, fontconfig, ...) out of $HOME too.
              export XDG_CONFIG_HOME="$profile/.config"
              export XDG_CACHE_HOME="$profile/.cache"
              export XDG_DATA_HOME="$profile/.local/share"
              export XDG_STATE_HOME="$profile/.local/state"
            fi

            cleanup() {
              if [ -n "$profile" ]; then
                rm -rf -- "$profile"
              fi
            }
            trap cleanup EXIT
            trap 'exit 130' INT
            trap 'exit 143' TERM HUP

            "$real" "$@"
            EOF
            chmod +x $out/bin/discord-phoenix

            runHook postInstall
          '';

          # autoPatchelfHook runs after installPhase by default.
          dontPatchELF = false;

          meta = with lib; {
            description = "Unofficial native Discord client (prebuilt release, throwaway profile by default)";
            homepage = "https://github.com/RoxasYTB/project-phoenix";
            license = with licenses; [ mit asl20 ];
            platforms = [ "x86_64-linux" ];
            mainProgram = "discord-phoenix";
            sourceProvenance = [ sourceTypes.binaryNativeCode ];
          };
        };
    in
    {
      packages = nixpkgs.lib.genAttrs systems (system: {
        default = mkPhoenix nixpkgs.legacyPackages.${system};
        discord-phoenix = mkPhoenix nixpkgs.legacyPackages.${system};
      });

      apps = nixpkgs.lib.genAttrs systems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/discord-phoenix";
        };
      });

      formatter = nixpkgs.lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);
    };
}
