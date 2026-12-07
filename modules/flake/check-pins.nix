{
  inputs,
  config,
  lib,
  ...
}: let
  inherit (config) flake-file;
  cfg = flake-file.tack;

  tackModule = "${inputs.flake-file}/modules/tack";
  serialize = import "${tackModule}/serialize.nix" lib;
  fields = import "${tackModule}/fields.nix" lib;
  inherit (import "${inputs.flake-file}/modules/lib.nix" lib) inputsExpr;

  tackFields =
    builtins.mapAttrs (
      _: inp:
        lib.filterAttrs (_: v: v != null) (builtins.intersectAttrs (fields
          // {
            tackType = null;
            unpack = null;
          })
        inp)
    )
    flake-file.inputs;

  pinsToml = serialize {
    inputs =
      builtins.mapAttrs (name: inp: (tackFields.${name} or {}) // inp)
      (flake-file.preProcess (inputsExpr flake-file.inputs));
    inherit (cfg) shorturls allFollow omitInputs signers groups type fetchMode recomposable;
  };
in {
  # Catches module changes (e.g. nixpkgsStableVersion) committed without `just update`
  perSystem = {pkgs, ...}: {
    checks.check-pins-toml =
      pkgs.runCommand "check-pins-toml" {
        nativeBuildInputs = [pkgs.diffutils];
        preferLocalBuild = true;
      } ''
        diff -u ${../../.tack/pins.toml} ${pkgs.writeText "pins.toml" pinsToml}
        touch $out
      '';
  };
}
