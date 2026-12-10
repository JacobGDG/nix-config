{inputs, ...}: let
  inherit (inputs.nixpkgs) lib;
  experimentDue = name: release:
    assert lib.assertMsg (builtins.match "[0-9]{2}\\.(05|11)" release != null)
    "experimentDue: '${release}' for '${name}' is not a NixOS release like 27.05"; {
      warnings = lib.optional (lib.versionAtLeast lib.trivial.release release) "Experiment '${name}' was due for review at NixOS ${release}: keep it, extend it, or remove it.";
    };
in {
  flake.lib.experimentDue = experimentDue;

  flake.modules.homeManager.core.imports = [(experimentDue "experimentDue" "27.05")];
}
