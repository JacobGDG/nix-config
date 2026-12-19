{
  persist = {
    users = {
      directories = [
        ".local/share/zoxide"
      ];
    };
  };

  flake.modules.homeManager.sesh = {
    pkgs,
    inputs,
    ...
  }: {
    programs = {
      zoxide = {
        enable = true;
        enableZshIntegration = true;
      };
      fzf.tmux.enableShellIntegration = true;
      sesh = {
        enable = true;
        tmuxKey = "s";
        enableAlias = false;
        settings = {
          default_session.startup_command = " tmuxifier load-window vimsplit && tmux move-window -k -t 1";
          blacklist = ["quick-access-kitty"];
          session = [
            {
              name = "NixConfig";
              path = "~/worktrees/nix-config/main/";
            }
            {
              name = "Pomodoro";
              path = "~";
              startup_command = "tomato";
            }
          ];
        };
      };
    };
  };
}
