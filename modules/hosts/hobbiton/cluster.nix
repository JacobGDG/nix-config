{
  flake.modules.nixos."nixosConfigurations/hobbiton" = {inputs, ...}: {
    imports = with inputs.self.modules.nixos; [
      k3s
    ];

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
  };
}
