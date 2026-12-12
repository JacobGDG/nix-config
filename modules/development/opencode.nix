{
  persist = {
    users = {
      directories = [
        ".local/share/opencode"
        ".local/state/opencode"
      ];
    };
  };

  flake.modules.homeManager.opencode = {
    config,
    pkgs,
    ...
  }: let
    theme = import ./opencode/_theme.nix {
      palette = config.colorScheme.palette;
      colors = config.lib.colors;
    };
  in {
    programs.opencode = {
      enable = true;
      package = pkgs.unstable.opencode;
      mutableSettings = true;

      extraPackages = [pkgs.tmux-notify];

      settings.model = "opencode/deepseek-v4.1-flash-free";

      themes.base24 = theme;
      cli.theme = {
        name = "base24";
        mode = "dark";
      };

      agents.scout = ./agents/scout.md;
    };

    xdg.configFile."opencode/plugins/tmux-attention".source = ./opencode/plugins/tmux-attention;
  };
}
