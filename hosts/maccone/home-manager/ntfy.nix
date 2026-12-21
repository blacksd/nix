{
  pkgs,
  lib,
  config,
  ...
}: let
  # Native ntfy menu bar client. The Homebrew tap builds from source and needs full Xcode,
  # so repackage the prebuilt (arm64, ad-hoc signed) app bundle from the release instead.
  ntfy-macos = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "ntfy-macos";
    version = "1.5.1";
    src = pkgs.fetchurl {
      url = "https://github.com/laurentftech/ntfy-macos/releases/download/v${version}/ntfy-macos-v${version}.tar.gz";
      hash = "sha256-zrPDJ4kCnB3Uo8cEslzpfJKaHHSoGmaBNx+88gtfTk8=";
    };
    sourceRoot = "ntfy-macos.app";
    installPhase = ''
      mkdir -p "$out/Applications/ntfy-macos.app" "$out/bin"
      cp -R . "$out/Applications/ntfy-macos.app"
      ln -s "$out/Applications/ntfy-macos.app/Contents/MacOS/ntfy-macos" "$out/bin/ntfy-macos"
    '';
    meta.platforms = ["aarch64-darwin"];
  };

  # v1.5.1 traps (Swift 6 isolation check in PermissionHelper) whenever notification
  # permission is not yet granted, so it can never show its own prompt; `test-notify`
  # always traps. Grant permission once from a minimal app with the same bundle id
  # (com.laurentftech.ntfy-macos); `serve` then skips the crashing path.
  # Copied (not linked) by targets.darwin.copyApps: a stable bundle path keeps the
  # notification permission across rebuilds.
  ntfyMacosBin = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/ntfy-macos.app/Contents/MacOS/ntfy-macos";
in {
  home.packages = [ntfy-macos];

  # Static config: the app's Settings window cannot save over it. A rebuild swaps the
  # symlink, so use "Reload Config" from the menu bar afterwards.
  # Tokens are deliberately absent; the app reads the Keychain first, keyed by the exact
  # server URL below: `ntfy-macos auth add https://notifications.cloud.blacksd.dev tk_...`
  # Icons are SF Symbols: icon_path attachments get moved by macOS, which fails from the store.
  xdg.configFile."ntfy-macos/config.yml".source = (pkgs.formats.yaml {}).generate "ntfy-macos-config.yml" {
    servers = [
      {
        url = "https://notifications.cloud.blacksd.dev";
        # Deliver messages published while the Mac was asleep or offline.
        fetch_missed = true;
        topics = [
          {
            name = "k8s-arr";
            icon_symbol = "film.stack";
          }
          {
            name = "k8s-flux";
            icon_symbol = "arrow.triangle.2.circlepath";
          }
        ];
      }
    ];
  };

  # Same behaviour as the upstream `brew services` definition: restart on crash only,
  # so quitting from the menu bar stays quit until next login.
  launchd.agents.ntfy-macos = {
    enable = true;
    config = {
      ProgramArguments = [ntfyMacosBin "serve"];
      RunAtLoad = true;
      KeepAlive.Crashed = true;
      ProcessType = "Interactive";
    };
  };
}
