{
  hosts.hobbiton = {
    system = "x86_64-linux";
    configurator = "nixos";
  };

  flake.modules.nixos."nixosConfigurations/hobbiton" = {inputs, ...}: {
    imports = with inputs.self.modules.nixos; [
      battery
      bluetooth
      firefox
      greetd
      hyprland
      impermanance
      onePassword
      rollback
      secrets
      steam
      wireguard
    ];

    networking.hostName = "hobbiton";

    system = {
      stateVersion = "24.05";
      autoUpgrade.enable = false;
    };
  };

  flake.modules.homeManager.hobbiton = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: {
    imports = with inputs.self.modules.homeManager; [
      hyprland
      waybar
      dunst
      hypridle
      hyprlock
      hyprpaper
      walker
      network
      systemActions
      terminal
      clipboard
      battery
    ];

    colorScheme.theme = lib.mkDefault config.lib.colors.themes.everforest-dark;

    home = {
      stateVersion = "24.05";
      packages = with pkgs; [
        btop
      ];
    };
  };
}
