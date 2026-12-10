{
  nixpkgs.allowedUnfreePackages = ["obsidian"];

  persist = {
    users = {
      directories = [
        ".config/obsidian"
      ];
    };
  };

  flake.modules.homeManager.obsidian = {
    pkgs,
    inputs,
    ...
  }: {
    imports = [(inputs.self.lib.experimentDue "obsidian" "27.05")];

    home.packages = [
      pkgs.obsidian
    ];
  };
}
