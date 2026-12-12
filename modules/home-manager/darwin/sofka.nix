{sofka, ...}: {
  # sofka (Kubernetes TUI), common to all darwin machines.
  # Host-specific settings (node columns, journal, ...) live in the host modules.
  imports = [sofka.homeManagerModules.default];

  programs.sofka = {
    enable = true;
    skin.name = "dracula";
  };
}
