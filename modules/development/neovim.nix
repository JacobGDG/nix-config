{inputs, ...}: {
  flake-file.inputs.neovim.url = "github:JacobGDG/nvim.nix";

  persist = {
    users = {
      directories = [
        ".local/state/nvim"
      ];
    };
  };

  nixpkgs.overlays = [inputs.neovim.overlays.default];

  flake.modules.homeManager.neovim = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.colorScheme;
  in {
    home = {
      packages = [
        (pkgs.mkNvimPkg {
          colorScheme =
            {inherit (cfg) variant palette;}
            // lib.optionalAttrs (cfg.nvim.colorscheme != null) {inherit (cfg.nvim) colorscheme;};
        })
      ];
      sessionVariables.EDITOR = "nvim";
    };
  };
}
