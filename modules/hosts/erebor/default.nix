{
  hosts.erebor = {
    system = "x86_64-linux";
    configurator = "nixos";
  };

  flake.modules.nixos."nixosConfigurations/erebor" = {
    inputs,
    pkgs,
    ...
  }: {
    imports = with inputs.self.modules.nixos; [
      firefox
      hyprland
      nvidia
      onePassword
      sddm
      steam
      steamFrame
    ];

    networking.hostName = "erebor";

    boot.kernelPackages = pkgs.linuxPackages_latest;

    system = {
      stateVersion = "25.05";
      autoUpgrade.enable = false;
    };
  };

  flake.modules.homeManager.erebor = {
    inputs,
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
    ];

    home.packages = with pkgs; [
      btop-cuda
    ];
  };
}
