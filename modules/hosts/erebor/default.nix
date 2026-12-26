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
    lib,
    pkgs,
    ...
  }: let
    gpu = pkgs.writeShellApplication {
      name = "waybar-gpu";
      text = ''
        IFS=', ' read -r usage temp used total power < <(
          /run/current-system/sw/bin/nvidia-smi \
            --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total,power.draw \
            --format=csv,noheader,nounits
        )
        printf '{"text":"%s","percentage":%s,"tooltip":"GPU %s%%  %s°C\\nVRAM %s / %s MiB\\n%s W"}\n' \
          "$usage" "$usage" "$usage" "$temp" "$used" "$total" "$power"
      '';
    };
  in {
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

    programs.waybar.settings.mainBar = {
      "group/resources".modules = lib.mkAfter ["custom/gpu"];
      "custom/gpu" = {
        format = "󰢮{text:>3}%";
        return-type = "json";
        exec = lib.getExe gpu;
        interval = 5;
        states = {
          warning = 70;
          critical = 90;
        };
        on-click = "uwsm-app -- kitty --class btop btop";
      };
    };
  };
}
