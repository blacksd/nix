{...}: {
  # Host-specific home-manager overrides for maccone
  imports = [
    ../../modules/home-manager/darwin

    # Host-specific HM modules
    ./home-manager/ai.nix
    ./home-manager/core.nix
    ./home-manager/gaming.nix
    ./home-manager/k8s.nix
    ./home-manager/macos.nix
    ./home-manager/ntfy.nix
    ./home-manager/ssh.nix
  ];
}
