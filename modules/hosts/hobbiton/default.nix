{
  hosts.hobbiton = {
    system = "x86_64-linux";
    configurator = "nixos";
  };

  flake.modules.nixos."nixosConfigurations/hobbiton" = {inputs, ...}: {
    imports = with inputs.self.modules.nixos; [
      battery
      firefox
      greetd
      hyprland
      impermanance
      onePassword
      secrets
      steam
      wireguard
      k3s
    ];

    networking.hostName = "hobbiton";

    flux.branch = "flux-experiment";

    services.k3s.extraFlags = [
      "--write-kubeconfig-group=wheel"
      "--write-kubeconfig-mode=0640"
      "--kube-proxy-arg=nodeport-addresses=127.0.0.0/8"
    ];

    environment.persistence."/persist".directories = [
      "/etc/rancher"
      "/var/lib/rancher/k3s"
    ];

    system = {
      stateVersion = "24.05";
      autoUpgrade.enable = false;
    };
  };

  flake.modules.homeManager.hobbiton = {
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
      systemActions
      terminal
      clipboard
      battery
    ];

    home = {
      stateVersion = "24.05";
      sessionVariables.KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
      packages = with pkgs; [
        btop
      ];
    };
  };
}
