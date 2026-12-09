{
  pkgs,
  nixpkgs-unstable,
  ...
}: {
  # Workaround: stable nixpkgs ships mas 2.2.2, which is broken against the current
  # App Store. Pull mas from unstable until the backport (NixOS/nixpkgs#509715) lands.
  nixpkgs.overlays = [
    (_final: _prev: {
      mas = nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mas;
    })
  ];

  ##########################################################################
  #
  #  Install all apps and packages here.
  #
  ##########################################################################

  # Install packages from nix's official package repository.
  #
  # The packages installed here are available to all users, and are reproducible across machines, and are rollbackable.
  # But on macOS, it's less stable than homebrew.
  #
  environment.systemPackages = with pkgs; [
    devbox
    nix-prefetch
    nvd
    alejandra # I prefer this over nixfmt-rfc-style
    rsync
    wget
    htop
  ];

  # NOTE: To make this work, homebrew need to be installed manually, see https://brew.sh
  #
  # The apps installed by homebrew are not managed by nix, and not reproducible!
  # But on macOS, homebrew has a much larger selection of apps than nixpkgs, especially for GUI apps!
  homebrew = {
    enable = true;
    # `brew shellenv` in /etc/zshrc: puts brew and the binaries it links (e.g. `code`) on PATH
    enableZshIntegration = true;

    onActivation = {
      autoUpdate = true; # Fetch the newest stable branch of Homebrew's git repo
      upgrade = true; # Upgrade outdated casks, formulae, and App Store apps
      # 'zap': uninstalls all formulae(and related files) not listed in the generated Brewfile
      cleanup = "zap";
      extraFlags = [
        "--force-cleanup"
      ];
    };

    # Applications to install from Mac App Store using mas.
    # You need to install all these Apps manually first so that your apple account have records for them.
    # otherwise Apple Store will refuse to install them.
    # For details, see https://github.com/mas-cli/mas
    masApps = {
      Irvue = 1039633667;
      HomeAssistant = 1099568401;
      Silicio = 933627574;
    };

    # Third-party taps must be trusted (HOMEBREW_REQUIRE_TAP_TRUST), see hosts/Cydonia/apps.nix
    taps = [
      {
        name = "k8sgpt-ai/k8sgpt";
        trusted = true;
      }
      {
        name = "stablyai/orca";
        trusted = true;
      }
    ];

    # `brew install`
    brews = [
      "colima"
      "k8sgpt"
    ];

    # `brew install --cask`
    casks = [
      # Let's make macOS better
      "iterm2"
      "stats"
      "shottr"
      "tmpdisk"
      "daisydisk"
      "hiddenbar"
      "betterdisplay"

      # Let's work
      "visual-studio-code"
      "logseq"
      "xca"
      "tailscale-app"
      "google-drive"
      "localsend"

      # AI
      "stablyai/orca/orca"

      # Let's try to survive the day
      # "background-music" # TODO: needs Rosetta
      "spotify"
    ];
  };
}
