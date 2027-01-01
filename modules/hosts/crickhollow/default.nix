{
  hosts.crickhollow = {
    system = "x86_64-linux";
    configurator = "nixos";
  };

  flake.modules.nixos."nixosConfigurations/crickhollow" = {inputs, ...}: {
    imports = with inputs.self.modules.nixos; [
      ./_hardware.nix
      battery
      bluetooth
      fingerprint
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

    networking.hostName = "crickhollow";

    battery.device = "BAT0";

    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    system = {
      stateVersion = "26.11";
      autoUpgrade.enable = false;
    };
  };

  flake.modules.homeManager.crickhollow = {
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
      fingerprint
    ];

    colorScheme.theme = lib.mkDefault config.lib.colors.themes.everforest-dark;

    battery.device = "BAT0";

    wayland.windowManager.hyprland.extraConfig = lib.mkAfter ''
      hl.monitor({ output = "eDP-1", mode = "2560x1440@60", position = "0x0", scale = 1.25 })
    '';

    home = {
      stateVersion = "26.11";
      packages = with pkgs; [
        btop
      ];
    };
  };
}
