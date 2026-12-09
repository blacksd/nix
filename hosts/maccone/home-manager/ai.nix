{
  pkgs,
  llm-agents,
  ...
}: let
  llmPkgs = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in {
  home.packages = [
    llmPkgs.openspec
  ];

  # Codex packaged by llm-agents.nix. `settings` is left empty so Home Manager
  # does not turn CODEX_HOME/config.toml into a read-only store symlink: Codex
  # writes runtime state there (see hosts/Cydonia/home-manager/ai.nix).
  programs.codex = {
    enable = true;
    package = llmPkgs.codex;
    settings = {};
  };
}
