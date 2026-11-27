{config, ...}: {
  flake-file = {
    inputs.home-manager.url = "github:nix-community/home-manager/release-${config.nixpkgsStableVersion}";
    tack.allFollow.home-manager = "home-manager";
  };

  flake.modules = {
    homeManager.core = {lib, ...}: {
      home.stateVersion = lib.mkDefault "25.05";
      news.display = "silent";
      programs.home-manager.enable = true;
      programs.zsh.enable = true;
    };

    nixos.core = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        kitty
        git
        just
        home-manager
      ];
    };
  };
}
