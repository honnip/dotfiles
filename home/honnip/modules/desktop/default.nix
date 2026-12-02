{ pkgs, ... }:
{
  imports = [
    ./spotify.nix
    ./discord.nix
    ./browser.nix
    ./thunderbird.nix
    ./gnome.nix
  ];

  home.packages = with pkgs; [
    bitwarden-desktop

    obs-studio
    vlc

    fractal

    libreoffice
    obsidian

    vscode

    fragments
  ];

  xdg.mimeApps.defaultApplications = {
    "text/csv" = "calc.desktop";
  };

  systemd.user.sessionVariables = {
    SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
  };
}
