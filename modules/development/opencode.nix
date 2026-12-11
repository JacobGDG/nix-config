{
  persist = {
    users = {
      directories = [
        ".local/share/opencode"
        ".local/state/opencode"
      ];
    };
  };

  flake.modules.homeManager.opencode = {pkgs, ...}: {
    programs.opencode = {
      enable = true;
      package = pkgs.unstable.opencode;

      settings.model = "opencode/deepseek-v4.1-flash-free";

      agents.scout = ./agents/scout.md;
    };
  };
}
