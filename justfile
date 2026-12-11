host := if os() == "macos" { `scutil --get LocalHostName` + ".local" } else { `hostname` }

update *pins:
  nix run .#write-lock -- {{pins}}

check:
  nix flake check --show-trace

check-stub:
  nix flake check ./ci --show-trace

[linux]
vm-clean host=host:
  rm -f ./{{host}}.qcow2

diff user=`whoami` host=host:
  #!/usr/bin/env bash
  set -euo pipefail
  home=$(nix build --no-link --print-out-paths \
    '.#homeConfigurations."{{user}}@{{host}}".activationPackage')
  dix diff ~/.local/state/nix/profiles/home-manager "$home"
  if [ -e /run/current-system ] && [ "{{os()}}" = linux ]; then
    system=$(nix build --no-link --print-out-paths \
      '.#nixosConfigurations."{{host}}".config.system.build.toplevel')
    dix diff /run/current-system "$system"
  fi

diff-drv config="":
  #!/usr/bin/env bash
  set -euo pipefail
  drvs() {
    nix eval --json "$1#homeConfigurations" \
      --apply 'builtins.mapAttrs (_: c: c.activationPackage.drvPath)'
    nix eval --json "$1#nixosConfigurations" \
      --apply 'builtins.mapAttrs (_: c: c.config.system.build.toplevel.drvPath)'
  }
  old=$(drvs "git+file://$PWD?rev=$(git rev-parse HEAD)" | jq -s add)
  new=$(drvs . | jq -s add)
  if [ -n "{{config}}" ]; then
    nix-diff "$(jq -r --arg c "{{config}}" '.[$c]' <<<"$old")" \
             "$(jq -r --arg c "{{config}}" '.[$c]' <<<"$new")"
    exit
  fi
  jq -rn --argjson old "$old" --argjson new "$new" '
    $new | keys[] as $k
    | if $old[$k] == $new[$k] then "✓ \($k)" else "✗ \($k)" end'

[linux]
os-build host=host:
  nixos-rebuild build --flake .#"{{host}}" --show-trace

[linux]
os host=host:
  nixos-rebuild switch --sudo --ask-sudo-password --flake .#"{{host}}" --show-trace

hm-build user=`whoami` host=host:
  home-manager build --flake .#"{{user}}@{{host}}" --show-trace

hm user=`whoami` host=host:
  home-manager switch --flake .#"{{user}}@{{host}}" --show-trace

[linux]
vm host=host: (vm-clean host)
  nix run .#vm-{{host}}
