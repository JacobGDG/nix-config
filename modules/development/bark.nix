{
  flake-file.inputs.bark.url = "github:JacobGDG/bark";

  persist = {
    users = {
      directories = [
        "worktrees"
      ];
    };
  };

  flake.modules.homeManager.bark = {
    pkgs,
    inputs,
    ...
  }: {
    imports = [inputs.bark.homeManagerModules.default];

    programs.bark = {
      enable = true;
      settings = {
        tmux.startup_command = " tmuxifier load-window vimsplit && tmux move-window -k -t 1";
      };
    };
  };
}
