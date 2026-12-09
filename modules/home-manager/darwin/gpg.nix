{
  pkgs,
  lib,
  config,
  ...
}: let
  # Not in nixpkgs or Homebrew: repackage the upstream release zip.
  # Shows a macOS reminder when scdaemon waits for a YubiKey touch.
  gpg-tap-notifier = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "gpg-tap-notifier";
    version = "0.4.2";
    src = pkgs.fetchurl {
      url = "https://github.com/palantir/gpg-tap-notifier-macos/releases/download/v${version}/GPG_Tap_Notifier.zip";
      hash = "sha256-FX+yA55Epl2DXAYdiyhD4pDTBsRguqREyC2TgoAAwiM=";
    };
    nativeBuildInputs = [pkgs.unzip];
    sourceRoot = "GPG Tap Notifier.app";
    installPhase = ''
      mkdir -p "$out/Applications/GPG Tap Notifier.app"
      cp -R . "$out/Applications/GPG Tap Notifier.app"
    '';
    meta.platforms = lib.platforms.darwin;
  };

  # Copied (not linked) by targets.darwin.copyApps, so this path survives upgrades.
  tapNotifierAgent = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/GPG Tap Notifier.app/Contents/Library/GPG Tap Notifier Agent.app/Contents/MacOS/GPG Tap Notifier Agent";

  # Stable scdaemon path for the app's "scdaemon" setting. It must be a regular file:
  # the app's file picker resolves symlinks, which would pin a store path that breaks
  # on the next gnupg update.
  scdaemonWrapper = pkgs.writeShellScript "scdaemon" ''
    exec ${config.programs.gpg.package}/libexec/scdaemon "$@"
  '';
in {
  # Darwin-specific GPG configuration
  home.packages = with pkgs; [
    pinentry_mac
    gpg-tap-notifier
  ];

  # gpg-agent spawns the notifier agent, which proxies to the real scdaemon.
  home.file.".gnupg/gpg-agent.conf".text = ''
    scdaemon-program ${tapNotifierAgent}
  '';

  home.activation.gpgTapNotifierScdaemon = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run install -D -m 0755 ${scdaemonWrapper} "${config.home.homeDirectory}/.local/libexec/scdaemon"
    # The agent reads this plain path from its app-group defaults; unset, it falls back to MacGPG2.
    run /usr/bin/defaults write "${config.home.homeDirectory}/Library/Group Containers/PXSBYN8444.com.palantir.gpg-tap-notifier/Library/Preferences/PXSBYN8444.com.palantir.gpg-tap-notifier" \
      scdaemonPath -string "${config.home.homeDirectory}/.local/libexec/scdaemon"
  '';
}
