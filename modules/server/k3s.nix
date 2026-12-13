{
  flake.modules.nixos.k3s = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.flux;

    operatorVersion = "0.65.0";
    operatorChart =
      pkgs.runCommand "flux-operator-${operatorVersion}.tgz" {
        outputHash = "sha256-Dmlvg8mySgua+NYjBjtDE6JE7dFxe9wzGDkv/LqKydA=";
        outputHashAlgo = "sha256";
        nativeBuildInputs = with pkgs; [kubernetes-helm cacert writableTmpDirAsHomeHook];
      } ''
        helm pull oci://ghcr.io/controlplaneio-fluxcd/charts/flux-operator --version ${operatorVersion}
        mv ./*.tgz $out
      '';

    fluxInstance = (pkgs.formats.json {}).generate "flux-instance.json" {
      apiVersion = "fluxcd.controlplane.io/v1";
      kind = "FluxInstance";
      metadata = {
        name = "flux";
        namespace = "flux-system";
      };
      spec = {
        distribution = {
          version = "2.x";
          registry = "ghcr.io/fluxcd";
        };
        sync = {
          kind = "GitRepository";
          url = cfg.url;
          ref = "refs/heads/${cfg.branch}";
          path = "kubernetes/clusters/${config.networking.hostName}";
        };
      };
    };
  in {
    options.flux = {
      url = lib.mkOption {
        type = lib.types.str;
        default = "https://github.com/JacobGDG/nix-config.git";
      };
      branch = lib.mkOption {
        type = lib.types.str;
        default = "main";
      };
    };

    config = {
      services.k3s = {
        enable = true;
        role = "server";
        # Ingress and load balancing are owned by Flux
        disable = [
          "traefik"
          "servicelb"
        ];
      };

      networking.firewall.trustedInterfaces = [
        "cni0"
        "flannel.1"
      ];

      systemd.services.flux-bootstrap = {
        after = ["k3s.service"];
        requires = ["k3s.service"];
        wantedBy = ["multi-user.target"];
        path = with pkgs; [kubectl kubernetes-helm];
        environment.KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          until kubectl get --raw /readyz >/dev/null 2>&1; do sleep 2; done

          if ! helm status flux-operator --namespace flux-system >/dev/null 2>&1; then
            helm install flux-operator ${operatorChart} \
              --namespace flux-system --create-namespace --wait
          fi

          if ! kubectl --namespace flux-system get fluxinstance flux >/dev/null 2>&1; then
            kubectl apply --server-side --filename ${fluxInstance}
          fi
        '';
      };
    };
  };

  flake.modules.homeManager.k3s-client = {pkgs, ...}: {
    home.packages = with pkgs; [
      fluxcd
      kubectl
      kubernetes-helm
      kustomize
    ];

    programs.k9s.enable = true;
  };
}
