{ pkgs, osConfig, ... }:
let
  email = "me@honnip.page";
  publicKeyFile = ../../honnip.pub;
in
{
  programs.git = {
    enable = true;
    package = osConfig.programs.git.package;
    settings = {
      init = {
        defaultBranch = "main";
      };
      user = {
        name = "honnip";
        inherit email;
        signingkey = "${publicKeyFile}";
      };
      core = {
        editor = "hx";
        quotepath = false;
      };
      color = {
        ui = "auto";
      };
      gpg = {
        format = "ssh";
        ssh.allowedSignersFile = "${pkgs.writeText "allowed-signers" "${email} ${builtins.readFile publicKeyFile}"}";
      };
      commit = {
        gpgsign = true;
        verbose = true;
      };
      push = {
        default = "current";
      };
      pull = {
        rebase = true;
      };
      merge = {
        conflictstyle = "zdiff3";
      };
      diff = {
        algorithm = "histogram";
      };
      tag = {
        gpgsign = true;
        sort = "taggerdate";
      };
      branch = {
        sort = "committerdate";
      };

      # autocorrect typo
      help.autocorrect = "immediate";

      # autosolve repetitive conflicts
      rerere.enable = true;

      # fsck
      transfer.fsckobjects = true;
      fetch.fsckobjects = true;
      receive.fsckObjects = true;

      # iso8601 date format
      log.date = "iso";

      "url" = {
        "git@github.com:" = {
          insteadOf = "gh:";
          pushInsteadOf = "https://github.com/";
        };
        "git@gitlab.com:" = {
          insteadOf = "gl:";
          pushInsteadOf = "https://gitlab.com/";
        };
        "git@ssh.gitlab.gnome.org:" = {
          insteadOf = "gnome:";
          pushInsteadOf = "https://gitlab.gnome.org/";
        };
      };
    };
    ignores = [
      ".direnv"
      ".envrc"
      "result"
    ];
  };

  programs.difftastic = {
    enable = true;
    git.enable = true;
  };
}
